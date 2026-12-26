sources=()
destinations=()
originals=()
conflicts=()
previous_root=

links_to() {
  # Command substitution strips trailing newlines, which can be part of a link target.
  [[ -L $1 && $(readlink -n "$1" && printf .) == "$2." ]]
}

broken_link_to() {
  [ ! -e "$1" ] && links_to "$1" "$2"
}

moved_link() {
  [ -n "$previous_root" ] && broken_link_to "$2" "$previous_root/$1"
}

check_parent() {
  local parent=${1%/*}
  while [ -n "$parent" ]; do
    if [ "$parent" -ef "$DOTFILES" ]; then
      echo "Refusing to install $1 inside the checkout. Clone into a separate directory." >&2
      return 1
    fi
    if [ "$parent" = "$HOME" ]; then break; fi
    if [ -L "$parent" ] || { [ -e "$parent" ] && [ ! -d "$parent" ]; }; then
      echo "Expected a directory at $parent. Check it before retrying." >&2
      return 1
    fi
    parent=${parent%/*}
  done
}

path_id() {
  if [ -e "$1" ] || [ -L "$1" ]; then
    case "$OSTYPE" in
      darwin*) stat -f '%d:%i:%c' "$1" ;;
      *) stat -c '%d:%i:%Z' "$1" ;;
    esac
  fi
}

link() {
  local src="$DOTFILES/$1" dst="$HOME/$2" original renamed=false
  if [ ! -e "$src" ]; then
    echo "missing source: $src" >&2
    return 1
  fi
  check_parent "$dst"
  original=$(path_id "$dst")
  if [ -n "${3:-}" ] && { links_to "$dst" "$DOTFILES/$3" || moved_link "$3" "$dst"; }; then
    renamed=true
  elif [ "$dst" -ef "$src" ]; then
    return 0
  fi
  if [ -n "$original" ] && ! $renamed && ! moved_link "$1" "$dst"; then
    if [ -d "$dst" ] && [ ! -L "$dst" ]; then
      case "$DOTFILES/" in
        "$(cd "$dst" && pwd -P)"/*) echo "Checkout is inside $dst. Move it before setup." >&2; return 1 ;;
      esac
    fi
    conflicts+=("$dst")
  fi
  sources+=("$src")
  destinations+=("$dst")
  originals+=("$original")
}

confirm_replacements() {
  local reply
  [ "${#conflicts[@]}" -gt 0 ] || return 0
  printf 'Replace these configurations? Directories include ALL contents. No backups.\n' >&2
  printf '  %s\n' "${conflicts[@]}" >&2
  printf 'Continue? [y/N] ' >&2
  if [ -t 0 ] && IFS= read -r reply; then
    case "$reply" in y|Y|yes|YES) return 0 ;; esac
  fi
  echo "Cancelled. Run setup in a terminal to confirm replacement." >&2
  return 1
}

install_links() {
  local i dst
  for ((i=0; i<${#sources[@]}; i++)); do
    dst=${destinations[i]}
    check_parent "$dst"
    if [ "$(path_id "$dst")" != "${originals[i]}" ]; then
      echo "Path changed during setup: $dst. Run setup again." >&2
      return 1
    fi
    mkdir -p "${dst%/*}"
    if [ -n "${originals[i]}" ]; then
      if [ -L "$dst" ]; then rm -- "$dst"; else rm -rf -- "$dst"; fi
    fi
    ln -s "${sources[i]}" "$dst"
  done
}

remove_stale_links() {
  local source_dir="$DOTFILES/$1" target
  for target in "$HOME/$2"/*; do
    if [ -L "$target" ] && [ ! -e "$target" ] && [ "$(readlink "$target")" = "$source_dir/${target##*/}" ]; then
      rm -- "$target"
      echo "  Removed stale link ${target#"$HOME"/}"
    fi
  done
}

download_verified() {
  local url="$1" checksum="$2" destination="$3"
  curl -fsSL "$url" -o "$destination"
  printf '%s  %s\n' "$checksum" "$destination" | sha256sum --check --status || {
    echo "checksum verification failed for ${url##*/}" >&2
    return 1
  }
}
