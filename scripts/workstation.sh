#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

download_dir=$(mktemp -d)
trap 'rm -rf -- "$download_dir"' EXIT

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
}

download_release_asset() {
  local repo="$1" suffix="$2" destination="$3" url
  url=$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest" |
    jq -er --arg prefix "https://github.com/$repo/releases/download/" --arg suffix "$suffix" '
      first(.assets[] | .browser_download_url | select(startswith($prefix) and endswith($suffix)))
    ')
  curl -fsSL "$url" -o "$destination"
}

install_linux_packages() {
  case "$ID" in
    debian|ubuntu)
      if [ "$apt_updated" = false ]; then
        sudo apt-get update
        apt_updated=true
      fi
      sudo apt-get install -y "$@"
      ;;
    fedora|rhel|centos) sudo dnf install -y "$@" ;;
  esac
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
    sudo pacman -Syu --needed --noconfirm "${packages[@]}"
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
    return
  fi

  command -v curl >/dev/null 2>&1 || install_linux_packages curl
  install_linux_docker
  case "$ID" in
    debian|ubuntu) install_linux_apps deb "$disk_arch" "$deb_arch" "$hex_arch" ;;
    fedora|rhel|centos) install_linux_apps rpm "$disk_arch" "$disk_arch" "$hex_arch" ;;
  esac
}

install_agents() {
  if ! command -v opencode >/dev/null 2>&1; then
    npm install --global --prefix "$HOME/.local" @opencode/cli
  fi
  if ! command -v claude >/dev/null 2>&1; then
    curl -fsSL https://claude.ai/install.sh -o "$download_dir/claude.sh"
    bash "$download_dir/claude.sh" stable
  fi
  if ! command -v codex >/dev/null 2>&1; then
    curl -fsSL https://chatgpt.com/codex/install.sh -o "$download_dir/codex.sh"
    CODEX_NON_INTERACTIVE=1 CODEX_INSTALL_DIR="$HOME/.local/bin" sh "$download_dir/codex.sh"
  fi
  for agent in opencode claude codex; do
    command -v "$agent" >/dev/null || { echo "workstation setup could not find $agent on PATH" >&2; return 1; }
  done
  opencode --version >/dev/null || { echo "workstation setup found opencode, but it could not run" >&2; return 1; }
}

case "$(uname)" in
  Darwin) install_macos ;;
  Linux) install_linux ;;
  *) echo "unsupported workstation OS: $(uname)" >&2; exit 1 ;;
esac
install_agents

if [ "$(uname)" = Linux ] && ! docker info >/dev/null 2>&1; then
  echo "Docker is installed but this session cannot reach the daemon." >&2
  echo "Check that Docker is running and accessible, then run docker info." >&2
fi
