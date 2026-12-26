#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../lib/files.sh"
. "$(dirname "${BASH_SOURCE[0]}")/../lib/packages.sh"

editor_version_at_least() {
  local output minimum_minor="$2" minimum_patch="$3"
  output=$("$1" --version 2>/dev/null) || return 1
  [[ $output =~ ^[^[:space:]]+[[:space:]]+v?([0-9]+)\.([0-9]+)\.([0-9]+) ]] || return 1
  local major="${BASH_REMATCH[1]}" minor="${BASH_REMATCH[2]}" patch="${BASH_REMATCH[3]}"
  (( major > 0 || minor > minimum_minor || (minor == minimum_minor && patch >= minimum_patch) ))
}

editor_node() {
  local version
  version=$("$1" --version 2>/dev/null) || return 1
  [[ $version =~ ^v([0-9]+)\.([0-9]+)\.([0-9]+)$ ]] || return 1
  local major=${BASH_REMATCH[1]} minor=${BASH_REMATCH[2]} patch=${BASH_REMATCH[3]}
  # The Angular language server requires ^22.22.3, ^24.15.0 or >=26.
  (( major >= 26 || (major == 24 && minor >= 15) ||
     (major == 22 && (minor > 22 || (minor == 22 && patch >= 3))) ))
}

require_editor_versions() {
  editor_version_at_least nvim 12 0 || { echo "setup requires Neovim 0.12 or newer on PATH" >&2; return 1; }
  editor_version_at_least tree-sitter 26 1 || { echo "setup requires Tree-sitter CLI 0.26.1 or newer on PATH" >&2; return 1; }
}

install_editor_node() {
  local dir=$1 stage=$2 arch=$3 version=24.24.0 checksum
  local release="$dir/node-$version" archive="node-v$version-linux-$arch"
  case "$arch" in
    x64)   checksum=dde10a3a9dc4b3a942ecd0aef322dd9ed3ad869eebe7988cfba8101efd6ea937 ;;
    arm64) checksum=b6f6681e3560e4d61ffbcd6686e25640624276f4b6b28015647bbeee0fb9a5a8 ;;
  esac
  if ! editor_node "$release/bin/node" || [ ! -x "$release/bin/npm" ]; then
    echo "  Installing Node.js $version for Neovim"
    download_verified "https://nodejs.org/dist/v$version/$archive.tar.gz" "$checksum" "$stage/node.tar.gz"
    tar -xzf "$stage/node.tar.gz" -C "$stage"
    editor_node "$stage/$archive/bin/node"
    test -x "$stage/$archive/bin/npm"
    rm -rf -- "$release"
    mv -T "$stage/$archive" "$release"
  fi
  ln -sfnT "$release" "$dir/node"
}

install_neovim() {
  local dir=$1 stage=$2 arch=$3 version=0.12.7 checksum
  local release="$dir/neovim-$version" archive="nvim-linux-$arch"
  case "$arch" in
    x86_64) checksum=bb488a65a18b75c4bf35f128ac91b962eab845ba0e89685f33609b70f6090a12 ;;
    arm64)  checksum=30a7b798b35426f6d3197c6b780f6f3860125c14f8cc12d10df1d43e60aee4eb ;;
  esac
  if [ ! -d "$release/share/nvim/runtime" ] || ! editor_version_at_least "$release/bin/nvim" 12 0; then
    echo "  Installing Neovim $version"
    download_verified "https://github.com/neovim/neovim/releases/download/v$version/$archive.tar.gz" \
      "$checksum" "$stage/neovim.tar.gz"
    tar -xzf "$stage/neovim.tar.gz" -C "$stage"
    editor_version_at_least "$stage/$archive/bin/nvim" 12 0
    rm -rf -- "$release"
    mv -T "$stage/$archive" "$release"
  fi
  # Keep the executable with its bundled runtime.
  ln -s "$release/bin/nvim" "$stage/nvim"
  mv -Tf "$stage/nvim" "$dir/bin/nvim"
}

install_tree_sitter() {
  local dir=$1 stage=$2 arch=$3 version=0.26.11 checksum
  if [[ $("$dir/bin/tree-sitter" --version 2>/dev/null) == "tree-sitter $version"* ]]; then return; fi
  case "$arch" in
    x64)   checksum=8dac3c89bb632eece700ea7a261ad963b251f2228c4aef3b58458ebea8dbe4eb ;;
    arm64) checksum=e47dd59bf2f21ad7c15771546a724464ee3c008a60fbb61c6860bd19a44b3060 ;;
  esac
  echo "  Installing Tree-sitter CLI $version"
  download_verified "https://github.com/tree-sitter/tree-sitter/releases/download/v$version/tree-sitter-linux-$arch.gz" \
    "$checksum" "$stage/tree-sitter.gz"
  gzip -dc "$stage/tree-sitter.gz" > "$stage/tree-sitter"
  chmod 755 "$stage/tree-sitter"
  editor_version_at_least "$stage/tree-sitter" 26 1
  mv -Tf "$stage/tree-sitter" "$dir/bin/tree-sitter"
}

install_linux_editor_tools() (
  local dir=$1 bin native_path=":$PATH:" arch neovim_arch stage release
  local neovim_needed=false tree_sitter_needed=false node_needed=false

  for bin in "$dir/bin" "$dir/node/bin"; do
    while [[ "$native_path" == *":$bin:"* ]]; do
      native_path=${native_path/":$bin:"/:}
    done
  done
  PATH=${native_path#:}
  export PATH=${PATH%:}
  if editor_version_at_least nvim 12 0; then
    rm -f -- "$dir/bin/nvim"
  else
    neovim_needed=true
  fi
  if editor_version_at_least tree-sitter 26 1; then
    rm -f -- "$dir/bin/tree-sitter"
  else
    tree_sitter_needed=true
  fi

  if editor_node node && command -v npm >/dev/null; then
    if [ -L "$dir/node" ]; then rm "$dir/node"; fi
  else
    node_needed=true
  fi

  if $neovim_needed || $tree_sitter_needed || $node_needed; then
    case "$(uname -m)" in
      x86_64) arch=x64; neovim_arch=x86_64 ;;
      aarch64) arch=arm64; neovim_arch=arm64 ;;
      *) echo "Install compatible Neovim, Tree-sitter CLI and Node.js packages for $(uname -m)" >&2; return 1 ;;
    esac

    mkdir -p "$dir/bin"
    stage=$(mktemp -d "$dir/.install.XXXXXX")
    trap 'rm -rf -- "$stage"' EXIT
    if $node_needed; then install_editor_node "$dir" "$stage" "$arch"; fi
    if $neovim_needed; then install_neovim "$dir" "$stage" "$neovim_arch"; fi
    if $tree_sitter_needed; then install_tree_sitter "$dir" "$stage" "$arch"; fi
  fi

  for release in "$dir"/{neovim,node}-*; do
    if [[ "${release##*/}" =~ ^(neovim|node)-[0-9]+\.[0-9]+\.[0-9]+$ &&
          ! $release/bin/nvim -ef "$dir/bin/nvim" && ! $release -ef "$dir/node" ]]; then
      rm -rf -- "$release"
    fi
  done
)

java_25() {
  local version
  version=$("$1/bin/javac" -version 2>&1) || return 1
  [[ "$version" =~ ^javac[[:space:]]+25(\.|$) ]] && "$1/bin/java" -version >/dev/null 2>&1
}

install_linux_java() (
  local data="$HOME/.local/share/dotfiles" jdk arch asset url checksum stage
  mkdir -p "$data"
  for jdk in /usr/lib/jvm/java-25-openjdk*; do
    if java_25 "$jdk"; then
      ln -sfnT "$jdk" "$data/java"
      rm -rf -- "$data/jdk-25"
      return
    fi
  done

  jdk="$data/jdk-25"
  if ! java_25 "$jdk"; then
    echo "  Installing JDK 25 (Temurin)"
    case "$(uname -m)" in
      x86_64) arch=x64 ;;
      aarch64) arch=aarch64 ;;
      *) echo "unsupported Java architecture: $(uname -m)" >&2; return 1 ;;
    esac
    asset=$(curl -fsSL "https://api.adoptium.net/v3/assets/latest/25/hotspot?architecture=$arch&image_type=jdk&os=linux&vendor=eclipse")
    url=$(jq -er '.[0].binary.package.link | select(startswith("https://github.com/adoptium/temurin25-binaries/releases/download/"))' <<< "$asset")
    checksum=$(jq -er '.[0].binary.package.checksum | select(test("^[0-9a-f]{64}$"))' <<< "$asset")
    stage=$(mktemp -d "$data/.java.XXXXXX")
    trap 'rm -rf -- "$stage"' EXIT
    download_verified "$url" "$checksum" "$stage/jdk.tar.gz"
    mkdir "$stage/jdk"
    tar -xzf "$stage/jdk.tar.gz" -C "$stage/jdk" --strip-components=1
    java_25 "$stage/jdk"
    rm -rf -- "$jdk"
    mv -T "$stage/jdk" "$jdk"
  fi
  ln -sfnT "$jdk" "$data/java"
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

  if [ ! -x /opt/homebrew/bin/brew ]; then
    echo "  Installing Homebrew"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  eval "$(/opt/homebrew/bin/brew shellenv)"
  export PATH="/opt/homebrew/opt/openjdk@25/bin:$PATH"
  export HOMEBREW_NO_ENV_HINTS=1

  packages=(bash git tmux fzf ripgrep fd neovim tree-sitter-cli cmake go node python rust sqlite)
  jq --version >/dev/null 2>&1 || packages+=(jq)
  missing=()
  for package in "${packages[@]}"; do
    case "$package" in
      neovim) editor_version_at_least nvim 12 0 || missing+=("$package") ;;
      tree-sitter-cli) editor_version_at_least tree-sitter 26 1 || missing+=("$package") ;;
      node) editor_node node || missing+=("$package") ;;
      *) brew list --versions "$package" >/dev/null 2>&1 || missing+=("$package") ;;
    esac
  done
  if [ "${#missing[@]}" -gt 0 ]; then
    echo "  Installing core packages"
    brew install "${missing[@]}"
  fi
  if ! brew list --versions openjdk@25 >/dev/null 2>&1; then
    echo "  Installing JDK 25"
    brew install --quiet openjdk@25
  fi

  require_editor_versions
  editor_node node || { echo 'Update Node.js for the language servers with brew upgrade node.' >&2; exit 1; }
  java_25 /opt/homebrew/opt/openjdk@25
  exit 0
fi

. /etc/os-release

case "${ID:-}" in
  debian|ubuntu)
    packages=(
      git openssh-client unzip tmux fzf ripgrep fd-find jq build-essential cmake gdb
      golang-go nodejs npm python3 python3-pip python3-venv rustc rust-src cargo rustfmt
      sqlite3 wl-clipboard xclip
    )
    clangd_package=clangd
    ;;
  fedora)
    packages=(
      git unzip tmux fzf ripgrep fd-find jq neovim tree-sitter-cli gcc gcc-c++ make cmake gdb
      golang nodejs npm python3 python3-pip rust rust-src cargo rustfmt sqlite
      java-25-openjdk-devel wl-clipboard xclip
    )
    clangd_package=clang-tools-extra
    ;;
  arch)
    packages=(
      git openssh diffutils unzip tmux fzf ripgrep fd jq neovim tree-sitter-cli gcc make cmake gdb
      go nodejs npm jdk25-openjdk python python-pip rust rust-src sqlite wl-clipboard xclip
    )
    clangd_package=clang
    ;;
  *)
    echo "unsupported distro: ${ID:-unknown}" >&2
    exit 1
    ;;
esac
command -v curl >/dev/null 2>&1 || packages+=(curl)
clangd --version >/dev/null 2>&1 || packages+=("$clangd_package")

find_missing_packages "${packages[@]}"
case "$ID" in
  debian|ubuntu)
    if [ "${#missing[@]}" -gt 0 ]; then refresh_apt; fi
    for entry in neovim:0.12.0 tree-sitter-cli:0.26.1 openjdk-25-jdk:25; do
      package=${entry%%:*}
      if package_installed "$package"; then
        installed=$(dpkg-query -W -f='${Version}' "$package")
        if dpkg --compare-versions "${installed#*:}" ge "${entry#*:}"; then continue; fi
      fi
      candidate=$(apt_candidate "$package")
      if [[ "$candidate" =~ ^[0-9] ]] && dpkg --compare-versions "$candidate" ge "${entry#*:}"; then
        missing+=("$package")
      fi
    done
    ;;
esac
if [ "${#missing[@]}" -gt 0 ]; then
  echo "  Installing core packages"
  install_linux_packages "${missing[@]}"
fi

clangd --version >/dev/null
editor_dir="$HOME/.local/share/dotfiles/editor"
install_linux_editor_tools "$editor_dir"
export PATH="$editor_dir/bin:$PATH"
require_editor_versions
install_linux_java
