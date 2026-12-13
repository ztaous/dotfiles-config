#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

next_steps=${1:-}
skipped_clis=()
download_dir=

install_mac_app() {
  local cask="$1" app="$2"
  if [ ! -d "/Applications/$app.app" ] && [ ! -d "$HOME/Applications/$app.app" ] &&
    ! brew list --cask --versions "$cask" >/dev/null 2>&1; then
    brew install --cask "$cask"
  fi
}

install_macos() {
  eval "$(/opt/homebrew/bin/brew shellenv)"
  install_mac_app docker-desktop Docker
  install_mac_app anomalyco/tap/hex Hex
  install_mac_app bruno Bruno
  install_mac_app dbeaver-community DBeaver
  install_host_clis macos
}

download_release_asset() {
  local repo="$1" suffix="$2" destination="$3" url
  url=$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest" |
    jq -er --arg prefix "https://github.com/$repo/releases/download/" --arg suffix "$suffix" '
      first(.assets[] | .browser_download_url | select(startswith($prefix) and endswith($suffix)))
    ')
  curl -fsSL "$url" -o "$destination"
}

refresh_apt() {
  if [ "$apt_updated" = false ]; then
    sudo apt-get update
    apt_updated=true
  fi
}

install_linux_packages() {
  case "$ID" in
    debian|ubuntu)
      refresh_apt
      sudo apt-get install -y "$@"
      ;;
    fedora|rhel|centos) sudo dnf install -y "$@" ;;
    arch) sudo pacman -Syu --needed --noconfirm "$@" ;;
  esac
}

verify_host_cli() {
  "$1" --version >/dev/null || { echo "workstation setup could not run $1" >&2; return 1; }
}

report_unavailable_host_cli() {
  local url
  case "$1" in
    gh) url=https://cli.github.com/ ;;
    glab) url=https://gitlab.com/gitlab-org/cli/-/releases ;;
  esac
  printf '  - %s is unavailable in the configured package sources. See %s\n' "$1" "$url"
}

finish_workstation() {
  local cli
  if [ -n "$download_dir" ]; then
    rm -rf -- "$download_dir"
  fi
  if [ "${#skipped_clis[@]}" -gt 0 ]; then
    echo "Skipped"
    for cli in "${skipped_clis[@]}"; do
      report_unavailable_host_cli "$cli"
    done
  fi
  if [ -n "$next_steps" ]; then
    printf 'Next steps%s\n' "$next_steps"
  fi
}

install_host_clis() {
  local platform="$1" cli package query available packages=() clis=()

  for cli in gh glab; do
    if command -v "$cli" >/dev/null 2>&1; then
      verify_host_cli "$cli"
      continue
    fi
    package="$cli"
    available=true
    case "$platform" in
      macos)
        brew info --formula "$package" >/dev/null || available=false
        ;;
      arch)
        if [ "$cli" = gh ]; then package=github-cli; fi
        pacman -Si "$package" >/dev/null || available=false
        ;;
      debian|ubuntu)
        refresh_apt
        query=$(LC_ALL=C apt-cache policy "$cli")
        grep -Eq '^[[:space:]]*Candidate: [^ (]' <<<"$query" || available=false
        ;;
      fedora|rhel|centos)
        query=$(sudo dnf -q repoquery --available --queryformat '%{name}\n' "$cli")
        grep -Fxq "$cli" <<<"$query" || available=false
        ;;
    esac
    if [ "$available" = true ]; then
      packages+=("$package")
      clis+=("$cli")
    else
      skipped_clis+=("$cli")
    fi
  done
  if [ "${#packages[@]}" -gt 0 ]; then
    if [ "$platform" = macos ]; then
      brew install "${packages[@]}"
    else
      install_linux_packages "${packages[@]}"
    fi
    for cli in "${clis[@]}"; do
      verify_host_cli "$cli"
      case "$cli" in
        gh)
          next_steps+=$'\n  - Sign in to GitHub after registering the SSH key.\n    gh auth login --web --git-protocol ssh --skip-ssh-key'
          ;;
        glab)
          next_steps+=$'\n  - Sign in to GitLab. For a self-hosted instance, add --hostname <host>.\n    glab auth login --git-protocol ssh'
          ;;
      esac
    done
  fi
}

install_linux_docker() {
  local compose_package=docker-compose-plugin

  if ! command -v dockerd >/dev/null 2>&1 && [ ! -x /usr/sbin/dockerd ]; then
    curl -fsSL https://get.docker.com -o "$download_dir/docker.sh"
    sh "$download_dir/docker.sh"
  elif ! docker compose version >/dev/null 2>&1; then
    case "$ID" in
      debian|ubuntu)
        if ! dpkg-query -W -f='${Status}' docker-ce-cli 2>/dev/null | grep -qx 'install ok installed'; then
          compose_package=docker-compose
          if [ "$ID" = ubuntu ]; then compose_package=docker-compose-v2; fi
        fi
        ;;
      fedora)
        if rpm -q moby-engine >/dev/null 2>&1; then compose_package=docker-compose; fi
        ;;
    esac
    install_linux_packages "$compose_package"
  fi
  docker compose version >/dev/null
}

install_linux_apps() {
  local format="$1" disk_arch="$2" bruno_arch="$3" hex_arch="$4"
  local downloads=()

  if ! command -v hex >/dev/null 2>&1; then
    curl -fsSL "https://anoma.ly/hex/download/linux-$hex_arch-$format" -o "$download_dir/hex.$format"
    downloads+=("$download_dir/hex.$format")
  fi
  if ! command -v bruno >/dev/null 2>&1; then
    download_release_asset usebruno/bruno "_${bruno_arch}_linux.$format" "$download_dir/bruno.$format"
    downloads+=("$download_dir/bruno.$format")
  fi
  if ! command -v dbeaver >/dev/null 2>&1; then
    download_release_asset dbeaver/dbeaver "-linux-$disk_arch.$format" "$download_dir/dbeaver.$format"
    downloads+=("$download_dir/dbeaver.$format")
  fi
  if [ "${#downloads[@]}" -gt 0 ]; then
    install_linux_packages "${downloads[@]}"
  fi
}

install_arch() {
  local bruno_arch="$1" applications="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
  local packages=(curl docker docker-compose dbeaver)
  command -v bruno >/dev/null 2>&1 || packages+=(fuse2)
  if ! pacman -Q "${packages[@]}" >/dev/null 2>&1; then
    install_linux_packages "${packages[@]}"
  fi

  if ! command -v hex >/dev/null 2>&1; then
    curl -fsSL https://anoma.ly/hex/install-linux.sh -o "$download_dir/hex.sh"
    sh "$download_dir/hex.sh"
  fi
  if ! command -v bruno >/dev/null 2>&1; then
    download_release_asset usebruno/bruno "_${bruno_arch}_linux.AppImage" "$download_dir/bruno.AppImage"
    mkdir -p "$HOME/.local/bin" "$applications"
    printf '[Desktop Entry]\nType=Application\nName=Bruno\nExec="%s"\nCategories=Development;\n' \
      "$HOME/.local/bin/bruno" > "$applications/bruno-appimage.desktop"
    install -m 755 "$download_dir/bruno.AppImage" "$HOME/.local/bin/bruno"
  fi
  docker compose version >/dev/null
}

install_linux() {
  local disk_arch deb_arch hex_arch apt_updated=false
  . /etc/os-release

  case "$ID" in
    debian|ubuntu|fedora|rhel|centos|arch) ;;
    *) echo "unsupported Linux workstation distro: $ID" >&2; return 1 ;;
  esac

  case "$(uname -m)" in
    x86_64) disk_arch=x86_64; deb_arch=amd64; hex_arch=x64 ;;
    aarch64) disk_arch=aarch64; deb_arch=arm64; hex_arch=arm64 ;;
    *) echo "unsupported Linux workstation architecture: $(uname -m)" >&2; return 1 ;;
  esac

  if [ "$ID" = arch ]; then
    install_arch "${disk_arch/aarch64/arm64}"
    install_host_clis "$ID"
    return
  fi

  command -v curl >/dev/null 2>&1 || install_linux_packages curl
  install_linux_docker
  case "$ID" in
    debian|ubuntu) install_linux_apps deb "$disk_arch" "$deb_arch" "$hex_arch" ;;
    fedora|rhel|centos) install_linux_apps rpm "$disk_arch" "$disk_arch" "$hex_arch" ;;
  esac
  install_host_clis "$ID"
}

trap finish_workstation EXIT
download_dir=$(mktemp -d)
platform=$(uname)
case "$platform" in
  Darwin) install_macos ;;
  Linux) install_linux ;;
  *) echo "unsupported workstation OS: $platform" >&2; exit 1 ;;
esac
if ! docker info >/dev/null 2>&1; then
  case "$platform" in
    Darwin) next_steps+=$'\n  - Open Docker Desktop and finish any first-run prompts, then run docker compose version.' ;;
    Linux) next_steps+=$'\n  - This terminal cannot reach Docker. Check that Docker is running and accessible, then run docker info.' ;;
  esac
fi

echo "Workstation setup complete."
