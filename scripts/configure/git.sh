git_defaults="$DOTFILES/git/config"
git_xdg="${XDG_CONFIG_HOME:-$HOME/.config}/git/config"
gitlab_config="$HOME/.config/git/gitlab"
git_config=
git_include=

check_git_config() {
  local file
  for file in "$HOME/.gitconfig" "$git_xdg" "$gitlab_config"; do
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
  if $first; then git config --file "$staged" include.path "$git_defaults"; fi
  if [ -f "$config" ]; then cat "$staged.rest" >> "$staged"; fi
  git config --file "$staged" --list >/dev/null
  mv -f "$staged" "$config"
)

matches_move() {
  local old=$1
  [[ $old == /* && $old != *$'\n'* && ! -e $old && ! -L $old ]] &&
    broken_link_to "$HOME/.ssh/config" "$old/ssh/config"
}

has_custom_git_settings() {
  grep -Eq -e '^includeif\.' -e '^user\.signingkey$' \
    -e '^gpg\.(format|([^.]+\.)?program|ssh\.defaultkeycommand)$' \
    -e '^((commit|tag|push)\.gpgsign|tag\.forcesignannotated)$' <<< "$1"
}

prepare_git() {
  local config=$git_xdg lab=$gitlab_config keys= include= old=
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
    if [ "$(grep -Fxc include.path <<< "$keys")" -eq 1 ]; then
      IFS= read -r -d '' include < <(git config --file "$config" --null --get include.path)
      if [[ $include != */git/config && $include != */git/shared ]]; then
        include=
      elif [ "${include%/git/*}" != "$DOTFILES" ]; then
        if [ "$1" = refresh ] && matches_move "${include%/git/*}"; then
          old=${include%/git/*}
        else
          include=
        fi
      fi
    fi
    if has_custom_git_settings "$keys" || { [ -z "$include" ] && grep -Fxq include.path <<< "$keys"; }; then
      next_steps+=$'\n  - Git setup skipped: existing includes or signing settings. Check the active include. See git/README.md.'
      return
    elif [ "$(grep -Fxc user.email <<< "$keys")" -gt 1 ] || [[ "$keys" == *include.path*user.email* ]]; then
      next_steps+=$'\n  - Git setup skipped: keep one default user.email before the shared include.'
      return
    fi
  fi
  if [ -z "$include" ] && [ -f "$lab" ] && [ "$(git config --file "$lab" --name-only --list)" != user.email ]; then
    next_steps+=$'\n  - Git defaults skipped: expected only user.email in ~/.config/git/gitlab.'
    return
  fi
  git_config=$config
  git_include=$include
  git_original=$(path_id "$config")
  previous_root=$old
}

check_git_unchanged() {
  check_git_config
  if [ "$(path_id "$git_config")" != "$git_original" ]; then
    echo "Git settings changed during setup. Retry setup." >&2
    return 1
  fi
}

finish_move() (
  local ssh="$HOME/.ssh/config" old=$git_include new=$git_defaults stage
  check_parent "$ssh"
  stage=$(mktemp -d "$HOME/.ssh/.setup.XXXXXX")
  trap 'rm -rf -- "$stage"' EXIT
  ln -s "$DOTFILES/ssh/config" "$stage/config"
  check_git_unchanged
  if ! matches_move "$previous_root" ||
     ! git config --file "$git_config" --fixed-value --get include.path "$old" >/dev/null; then
    echo "Previous installation changed during setup. Retry setup." >&2
    return 1
  fi
  git config --file "$git_config" --fixed-value include.path "$new" "$old"
  if ! matches_move "$previous_root" || ! mv -f "$stage/config" "$ssh"; then
    check_git_config
    git config --file "$git_config" --fixed-value --get include.path "$new" >/dev/null
    git config --file "$git_config" --fixed-value include.path "$old" "$new"
    echo "Could not update the SSH link. Retry setup." >&2
    return 1
  fi
)

setup_git() {
  local config=$git_config lab=$gitlab_config name= email= other= first=true
  [ -n "$config" ] || return 0
  check_git_unchanged
  if [ -n "$git_include" ]; then first=false; fi
  if [ -t 0 ] && [ "$1" != refresh ]; then
    git config --file "$config" --get user.name >/dev/null || read -r -p 'Name: ' name
    git config --file "$config" --get user.email >/dev/null || read -r -p 'Default email: ' email
    if [ ! -e "$lab" ] && { $first || [ -n "$name$email" ]; }; then
      read -r -p 'GitLab email (optional): ' other
    fi
  fi
  if [ "$git_include" = "$DOTFILES/git/shared" ]; then
    check_git_unchanged
    git config --file "$config" --fixed-value include.path "$git_defaults" "$git_include"
  fi
  install_git_defaults "$config" "$name" "$email" "$first"
  if [ -n "$other" ]; then
    (umask 077; mkdir -p "${lab%/*}"; git config --file "$lab" user.email "$other")
  fi
  if ! git config --file "$config" user.name >/dev/null || ! git config --file "$config" user.email >/dev/null; then
    next_steps+=$'\n  - Run ./run.sh git in a terminal to set missing user.name or user.email.'
  fi
}
