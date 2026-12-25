#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib/output.sh"
. "$(dirname "${BASH_SOURCE[0]}")/../lib/files.sh"
. "$(dirname "${BASH_SOURCE[0]}")/../lib/packages.sh"

export PATH="$HOME/.local/bin:$PATH"

next_steps=${1:-}
skipped_clis=()
download_dir=

install_mac_app() {
  local cask="$1" app="$2"
  if [ ! -d "/Applications/$app.app" ] && [ ! -d "$HOME/Applications/$app.app" ] &&
    ! brew list --cask --versions "$cask" >/dev/null 2>&1; then
    printf '  Installing %s\n' "$app"
    brew install --cask "$cask"
  fi
}

install_macos() {
  eval "$(/opt/homebrew/bin/brew shellenv)"
  export HOMEBREW_NO_ENV_HINTS=1
  install_mac_app docker-desktop Docker
  install_mac_app anomalyco/tap/hex Hex
  install_mac_app bruno Bruno
  install_mac_app dbeaver-community DBeaver
  install_host_clis macos
}

download_release_asset() {
  local repo="$1" suffix="$2" destination="$3" asset url checksum
  asset=$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest" |
    jq -er --arg prefix "https://github.com/$repo/releases/download/" --arg suffix "$suffix" '
      first(.assets[] | select(.browser_download_url | startswith($prefix) and endswith($suffix))) |
      select(.digest // "" | test("^sha256:[0-9a-f]{64}$")) |
      "\(.browser_download_url) \(.digest | ltrimstr("sha256:"))"
    ') || { echo "no verifiable $repo release for *$suffix" >&2; return 1; }
  read -r url checksum <<< "$asset"
  download_verified "$url" "$checksum" "$destination"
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
  printf '  - %s is unavailable in the configured package sources.\n    %s\n' "$1" "$url"
}

host_cli_next_step() {
  case "$1" in
    gh) next_steps+=$'\n  - Sign in to GitHub. Skip SSH key upload if already registered.\n    gh auth login --hostname github.com --web --git-protocol ssh' ;;
    glab) next_steps+=$'\n  - Sign in to GitLab.\n    glab auth login --git-protocol ssh' ;;
  esac
}

finish_workstation() {
  local result="$1" cli
  if [ -n "$download_dir" ]; then
    rm -rf -- "$download_dir"
  fi
  if [ "${#skipped_clis[@]}" -gt 0 ]; then
    printf '\n%sUnavailable tools%s\n' "$bold" "$reset"
    for cli in "${skipped_clis[@]}"; do
      report_unavailable_host_cli "$cli"
    done
  fi
  setup_finish "$result"
}

install_host_clis() {
  local platform="$1" cli package query candidate available packages=() clis=()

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
        candidate=$(apt_candidate "$cli")
        [[ "$candidate" =~ ^[0-9] ]] || available=false
        ;;
      fedora)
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
    printf '  Installing %s\n' "${clis[*]}"
    if [ "$platform" = macos ]; then
      brew install "${packages[@]}"
    else
      install_linux_packages "${packages[@]}"
    fi
  fi
  if [ "${#clis[@]}" -gt 0 ]; then
    for cli in "${clis[@]}"; do
      verify_host_cli "$cli"
      host_cli_next_step "$cli"
    done
  fi
}

install_linux_docker() {
  local compose_package=docker-compose-plugin candidate

  if ! command -v dockerd >/dev/null 2>&1 && [ ! -x /usr/sbin/dockerd ]; then
    echo "  Installing Docker and Compose"
    curl -fsSL https://get.docker.com -o "$download_dir/docker.sh"
    sh "$download_dir/docker.sh"
  elif ! docker compose version >/dev/null 2>&1; then
    echo "  Installing Docker Compose"
    case "$ID" in
      debian|ubuntu)
        if ! package_installed docker-ce-cli; then
          compose_package=docker-compose
          if [ "$ID" = ubuntu ]; then compose_package=docker-compose-v2; fi
          refresh_apt
          candidate=$(apt_candidate "$compose_package")
          if ! [[ "$candidate" =~ ^[0-9] ]] || ! dpkg --compare-versions "$candidate" ge 2; then
            echo "The existing Docker installation needs the Compose plugin: https://docs.docker.com/compose/install/linux/" >&2
            return 1
          fi
        fi
        ;;
      fedora)
        if package_installed moby-engine; then compose_package=docker-compose; fi
        ;;
    esac
    install_linux_packages "$compose_package"
  fi
  docker compose version >/dev/null
}

download_app() {
  local command="$1" name="$2" repo="$3" suffix="$4"
  if command -v "$command" >/dev/null 2>&1; then return; fi
  echo "  Installing $name"
  download_release_asset "$repo" "$suffix" "$download_dir/$command.${suffix##*.}"
  downloads+=("$download_dir/$command.${suffix##*.}")
}

install_linux_apps() {
  local format="$1" disk_arch="$2" bruno_arch="$3" hex_arch="$4"
  local downloads=()

  download_app hex Hex anomalyco/hex "-linux-$hex_arch.$format"
  download_app bruno Bruno usebruno/bruno "_${bruno_arch}_linux.$format"
  download_app dbeaver DBeaver dbeaver/dbeaver "-linux-$disk_arch.$format"
  if [ "${#downloads[@]}" -gt 0 ]; then
    install_linux_packages "${downloads[@]}"
  fi
}

install_arch() {
  local bruno_arch="$1" applications="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
  local packages=(docker docker-compose dbeaver)
  command -v hex >/dev/null 2>&1 || packages+=(alsa-lib vulkan-icd-loader)
  command -v bruno >/dev/null 2>&1 || packages+=(fuse2)
  find_missing_packages "${packages[@]}"
  if [ "${#missing[@]}" -gt 0 ]; then
    echo "  Installing workstation packages"
    install_linux_packages "${missing[@]}"
  fi

  if ! command -v hex >/dev/null 2>&1; then
    echo "  Installing Hex"
    curl -fsSL https://anoma.ly/hex/install-linux.sh -o "$download_dir/hex.sh"
    sh "$download_dir/hex.sh"
  fi
  if ! command -v bruno >/dev/null 2>&1; then
    echo "  Installing Bruno"
    download_release_asset usebruno/bruno "_${bruno_arch}_linux.AppImage" "$download_dir/bruno.AppImage"
    mkdir -p "$HOME/.local/bin" "$applications"
    printf '[Desktop Entry]\nType=Application\nName=Bruno\nExec="%s"\nCategories=Development;\n' \
      "$HOME/.local/bin/bruno" > "$applications/bruno-appimage.desktop"
    install -m 755 "$download_dir/bruno.AppImage" "$HOME/.local/bin/bruno"
  fi
  docker compose version >/dev/null
}

install_linux() {
  local disk_arch deb_arch hex_arch
  . /etc/os-release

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

  install_linux_docker
  case "$ID" in
    debian|ubuntu) install_linux_apps deb "$disk_arch" "$deb_arch" "$hex_arch" ;;
    fedora) install_linux_apps rpm "$disk_arch" "$disk_arch" "$hex_arch" ;;
  esac
  install_host_clis "$ID"
}

trap 'finish_workstation "$?"' EXIT
download_dir=$(mktemp -d)
platform=$(uname)
case "$platform" in
  Darwin) install_macos ;;
  Linux) install_linux ;;
  *) echo "unsupported workstation OS: $platform" >&2; exit 1 ;;
esac
if [ "$platform" = Darwin ]; then
  if ! docker compose version >/dev/null 2>&1; then
    next_steps+=$'\n  - Open Docker Desktop to finish CLI and Compose setup.\n    docker compose version'
  elif ! docker info >/dev/null 2>&1; then
    next_steps+=$'\n  - Start Docker Desktop or check its connection.\n    docker info'
  fi
elif ! docker info >/dev/null 2>&1; then
  next_steps+=$'\n  - Check Docker service and access.\n    https://docs.docker.com/engine/install/linux-postinstall/\n    docker info'
fi

if [ "${#skipped_clis[@]}" -gt 0 ]; then
  printf '  %-22s %s\n' "Workstation tools" "Some tools unavailable"
else
  setup_status "Workstation tools" "Installed"
fi
