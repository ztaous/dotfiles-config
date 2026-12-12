#!/usr/bin/env bash
set -euo pipefail

editor_version_at_least() {
  local output minimum_minor="$2" minimum_patch="$3"
  output=$("$1" --version 2>/dev/null) || return 1
  [[ $output =~ ^[^[:space:]]+[[:space:]]+v?([0-9]+)\.([0-9]+)\.([0-9]+) ]] || return 1
  local major="${BASH_REMATCH[1]}" minor="${BASH_REMATCH[2]}" patch="${BASH_REMATCH[3]}"
  (( major > 0 || minor > minimum_minor || (minor == minimum_minor && patch >= minimum_patch) ))
}

require_editor_versions() {
  editor_version_at_least nvim 12 0 || { echo "setup requires Neovim 0.12 or newer on PATH" >&2; return 1; }
  editor_version_at_least tree-sitter 26 1 || { echo "setup requires Tree-sitter CLI 0.26.1 or newer on PATH" >&2; return 1; }
}

download_editor_release() {
  local url="$1" checksum="$2" destination="$3"
  curl -fsSL "$url" -o "$destination"
  printf '%s  %s\n' "$checksum" "$destination" | sha256sum --check --status || {
    echo "checksum verification failed for ${url##*/}" >&2
    return 1
  }
}

install_linux_editor_tools() (
  local editor_dir="$1" neovim_version=0.12.7 tree_sitter_version=0.26.11
  local neovim_arch tree_sitter_arch neovim_checksum tree_sitter_checksum stage release

  if editor_version_at_least nvim 12 0 && editor_version_at_least tree-sitter 26 1; then
    return
  fi

  case "$(uname -m)" in
    x86_64)
      neovim_arch=x86_64; tree_sitter_arch=x64
      neovim_checksum=bb488a65a18b75c4bf35f128ac91b962eab845ba0e89685f33609b70f6090a12
      tree_sitter_checksum=8dac3c89bb632eece700ea7a261ad963b251f2228c4aef3b58458ebea8dbe4eb
      ;;
    aarch64)
      neovim_arch=arm64; tree_sitter_arch=arm64
      neovim_checksum=30a7b798b35426f6d3197c6b780f6f3860125c14f8cc12d10df1d43e60aee4eb
      tree_sitter_checksum=e47dd59bf2f21ad7c15771546a724464ee3c008a60fbb61c6860bd19a44b3060
      ;;
    *) echo "install compatible Neovim and Tree-sitter CLI packages for $(uname -m)" >&2; return 1 ;;
  esac

  mkdir -p "$editor_dir/bin"
  stage=$(mktemp -d "$editor_dir/.install.XXXXXX")
  trap 'rm -rf -- "$stage"' EXIT

  if ! editor_version_at_least nvim 12 0; then
    release="$editor_dir/neovim-$neovim_version"
    if [ ! -x "$release/bin/nvim" ]; then
      download_editor_release "https://github.com/neovim/neovim/releases/download/v$neovim_version/nvim-linux-$neovim_arch.tar.gz" \
        "$neovim_checksum" "$stage/neovim.tar.gz"
      tar -xzf "$stage/neovim.tar.gz" -C "$stage"
      mv -Tn "$stage/nvim-linux-$neovim_arch" "$release"
    fi
    # Keep the executable with its bundled runtime.
    ln -s "$release/bin/nvim" "$stage/nvim"
    mv -Tf "$stage/nvim" "$editor_dir/bin/nvim"
  fi

  if ! editor_version_at_least tree-sitter 26 1; then
    download_editor_release "https://github.com/tree-sitter/tree-sitter/releases/download/v$tree_sitter_version/tree-sitter-linux-$tree_sitter_arch.gz" \
      "$tree_sitter_checksum" "$stage/tree-sitter.gz"
    gzip -dc "$stage/tree-sitter.gz" > "$stage/tree-sitter"
    chmod 755 "$stage/tree-sitter"
    mv -Tf "$stage/tree-sitter" "$editor_dir/bin/tree-sitter"
  fi
)

if [ "$(uname)" = "Darwin" ]; then
  if [ "$(uname -m)" != "arm64" ]; then
    echo "this macOS setup targets Apple Silicon" >&2
    exit 1
  fi

  if ! xcode-select --print-path >/dev/null 2>&1 || ! clangd --version >/dev/null 2>&1; then
    echo "macOS setup requires Apple's developer tools with clangd." >&2
    echo "Run xcode-select --install, or select an existing Xcode installation." >&2
    exit 1
  fi

  if ! command -v brew >/dev/null 2>&1; then
    echo "installing Homebrew"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  eval "$(/opt/homebrew/bin/brew shellenv)"

  packages=(bash git tmux fzf ripgrep fd neovim tree-sitter-cli go node openjdk@21 python rust sqlite)
  jq --version >/dev/null 2>&1 || packages+=(jq)
  missing=()
  for package in "${packages[@]}"; do
    brew list --versions "$package" >/dev/null 2>&1 || missing+=("$package")
  done
  if [ "${#missing[@]}" -gt 0 ]; then
    brew install "${missing[@]}"
  fi

  require_editor_versions
  exit 0
fi

. /etc/os-release

case "${ID:-}" in
  debian|ubuntu)
    packages=(git tmux fzf ripgrep fd-find jq build-essential golang-go nodejs npm python3 python3-pip python3-venv rustc cargo rustfmt sqlite3 wl-clipboard xclip openjdk-21-jdk)
    command -v curl >/dev/null 2>&1 || packages+=(curl)
    clangd --version >/dev/null 2>&1 || packages+=(clangd)
    missing=()
    for package in "${packages[@]}"; do
      dpkg-query -W -f='${Status}' "$package" 2>/dev/null | grep -qx "install ok installed" ||
        missing+=("$package")
    done
    if [ "${#missing[@]}" -gt 0 ]; then
      sudo apt update
      packages=()
      for package in "${missing[@]}"; do
        if [ "$package" = openjdk-21-jdk ] &&
          ! LC_ALL=C apt-cache policy "$package" | grep -Eq '^[[:space:]]*Candidate: [^ (]'; then
          echo "APT setup skipped Java 21 because the configured repositories do not offer it." >&2
        else
          packages+=("$package")
        fi
      done
      if [ "${#packages[@]}" -gt 0 ]; then
        sudo apt install -y "${packages[@]}"
      fi
    fi
    ;;
  fedora|rhel|centos)
    packages=(git tmux fzf ripgrep fd-find jq neovim tree-sitter-cli gcc golang nodejs npm java-21-openjdk-devel python3 python3-pip rust cargo rustfmt sqlite)
    command -v curl >/dev/null 2>&1 || packages+=(curl)
    clangd --version >/dev/null 2>&1 || packages+=(clang-tools-extra)
    if [ "$ID" = "fedora" ]; then
      packages+=(wl-clipboard xclip)
    fi
    missing=()
    for package in "${packages[@]}"; do
      rpm -q --whatprovides "$package" >/dev/null 2>&1 || missing+=("$package")
    done
    if [ "${#missing[@]}" -gt 0 ]; then
      sudo dnf install -y "${missing[@]}"
    fi
    ;;
  arch)
    packages=(git tmux fzf ripgrep fd jq neovim tree-sitter-cli gcc go nodejs npm jdk21-openjdk python python-pip rust sqlite wl-clipboard xclip)
    clangd --version >/dev/null 2>&1 || packages+=(clang)
    missing=()
    for package in "${packages[@]}"; do
      pacman -Q "$package" >/dev/null 2>&1 || missing+=("$package")
    done
    if [ "${#missing[@]}" -gt 0 ]; then
      sudo pacman -Syu --needed --noconfirm "${missing[@]}"
    fi
    ;;
  *)
    echo "unsupported distro: ${ID:-unknown}" >&2
    exit 1
    ;;
esac

clangd --version >/dev/null
editor_dir="$HOME/.local/share/dotfiles/editor"
export PATH="$editor_dir/bin:$PATH"
install_linux_editor_tools "$editor_dir"
require_editor_versions
