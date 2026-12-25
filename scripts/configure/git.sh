check_git_config() {
  local file
  for file in "$HOME/.gitconfig" "${XDG_CONFIG_HOME:-$HOME/.config}/git/config" "$HOME/.config/git/gitlab"; do
    case "$file" in "$HOME"/*) check_parent "$file" ;; esac
    if [ -L "$file" ] || { [ -e "$file" ] && [ ! -f "$file" ]; }; then
      echo "Keep your personal Git settings in a regular file at $file before retrying." >&2
      return 1
    fi
  done
}

install_git_defaults() (
  local config=$1 name=$2 email=$3 first=$4 staged value
  if ! $first && [ -z "$name$email" ]; then return; fi
  umask 077
  mkdir -p "${config%/*}"
  staged=$(mktemp "$config.XXXXXX")
  trap 'rm -f -- "$staged" "$staged.rest"' EXIT
  # Git reads includes in place. Put the default identity before the GitLab
  # rules and personal preferences after the shared defaults.
  printf '[user]\n' > "$staged"
  if [ -f "$config" ]; then
    cat "$config" > "$staged.rest"
    if $first && value=$(git config --file "$config" --get user.email); then
      git config --file "$staged" user.email "$value"
      git config --file "$staged.rest" --unset user.email
    fi
  fi
  if [ -n "$name" ]; then git config --file "$staged" user.name "$name"; fi
  if [ -n "$email" ]; then git config --file "$staged" user.email "$email"; fi
  if $first; then git config --file "$staged" include.path "$DOTFILES/git/shared"; fi
  if [ -f "$config" ]; then cat "$staged.rest" >> "$staged"; fi
  git config --file "$staged" --list >/dev/null
  mv -f "$staged" "$config"
)

setup_git() {
  local config="${XDG_CONFIG_HOME:-$HOME/.config}/git/config" lab="$HOME/.config/git/gitlab"
  local keys= name= email= other= first=true
  check_git_config
  if [ "${GIT_CONFIG_GLOBAL+x}" ]; then
    next_steps+=$'\n  - Git defaults skipped: GIT_CONFIG_GLOBAL overrides the global configuration.'
    return
  fi
  if [ -f "$HOME/.gitconfig" ]; then
    if [ -f "$config" ]; then
      next_steps+=$'\n  - Git defaults skipped: both global configuration files exist.'
      return
    fi
    config="$HOME/.gitconfig"
  fi
  if [ "${config%/*}" -ef "$DOTFILES/git" ] || [ "${lab%/*}" -ef "$DOTFILES/git" ] ||
    [[ "$config" == "$DOTFILES/"* || "$lab" == "$DOTFILES/"* ]]; then
    next_steps+=$'\n  - Git defaults skipped: move the checkout outside your personal Git configuration.'
    return
  fi
  if [ -f "$config" ]; then
    keys=$(git config --file "$config" --name-only --list)
    if [ "$(git config --file "$config" --get-all include.path)" = "$DOTFILES/git/shared" ]; then
      first=false
    fi
    if grep -Eq -e '^includeif\.' -e '^user\.signingkey$' \
      -e '^gpg\.(format|([^.]+\.)?program|ssh\.defaultkeycommand)$' \
      -e '^((commit|tag|push)\.gpgsign|tag\.forcesignannotated)$' <<< "$keys" ||
      { $first && grep -Fxq include.path <<< "$keys"; }; then
      next_steps+=$'\n  - Git setup skipped: existing includes or signing settings. Check any active git/shared include. See git/README.md.'
      return
    elif [ "$(grep -Fxc user.email <<< "$keys")" -gt 1 ] || [[ "$keys" == *include.path*user.email* ]]; then
      next_steps+=$'\n  - Git setup skipped: keep one default user.email before the shared include.'
      return
    fi
  fi
  if $first && [ -f "$lab" ] && [ "$(git config --file "$lab" --name-only --list)" != user.email ]; then
    next_steps+=$'\n  - Git defaults skipped: expected only user.email in ~/.config/git/gitlab.'
    return
  fi

  if [ -t 0 ] && [ "$1" != refresh ]; then
    if ! grep -Fxq user.name <<< "$keys"; then read -r -p 'Commit name: ' name; fi
    if ! grep -Fxq user.email <<< "$keys"; then read -r -p 'Default email: ' email; fi
    if [ ! -e "$lab" ] && { $first || [ -n "$name$email" ]; }; then
      read -r -p 'GitLab email (optional): ' other
    fi
  fi
  install_git_defaults "$config" "$name" "$email" "$first"
  if [ -n "$other" ]; then
    (umask 077; mkdir -p "${lab%/*}"; git config --file "$lab" user.email "$other")
  fi
  if ! git config --file "$config" user.name >/dev/null || ! git config --file "$config" user.email >/dev/null; then
    next_steps+=$'\n  - Run ./run.sh git in a terminal to set missing user.name or user.email.'
  fi
}
