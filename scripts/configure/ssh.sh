create_ssh_key() {
  local key="$HOME/.ssh/id_ed25519_git" public
  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh"
  if [ -f "$key" ]; then
    [ -s "$key.pub" ] && return 0
    if [ -L "$key.pub" ]; then
      echo "Refusing to write through an SSH public key link." >&2
      return 1
    fi
    public=$(ssh-keygen -y -f "$key" | awk 'NR == 1 {print $1, $2, "git"}')
    printf '%s\n' "$public" > "$key.pub"
    return
  fi
  if [ -L "$key" ] || [ -e "$key.pub" ] || [ -L "$key.pub" ]; then
    echo "Check the existing SSH key files before setup." >&2
    return 1
  fi
  if [ ! -t 0 ]; then
    echo "Run setup in an interactive terminal to create the SSH key." >&2
    return 1
  fi
  echo "  Creating SSH key"
  ssh-keygen -q -t ed25519 -f "$key" -C git
  next_steps+=$'\n  - Add ~/.ssh/id_ed25519_git.pub to GitHub, for authentication and for signing, and to GitLab.\n    https://github.com/settings/keys\n    https://gitlab.com/-/user_settings/ssh_keys'
}

link_ssh() {
  local config="$HOME/.ssh/config"
  if moved_link ssh/config "$config"; then return 0; fi
  if [ -L "$config" ] && [ ! -e "$config" ]; then
    echo "Broken SSH link: $config. Check its destination before removing it. See git/README.md, Moving the repository." >&2
    return 1
  fi
  if [ -e "$config" ] && [ ! "$config" -ef "$DOTFILES/ssh/config" ]; then
    echo "Existing SSH config left intact. Move personal hosts to ~/.ssh/config.local before retrying." >&2
    return 1
  fi
  link ssh/config .ssh/config
}
