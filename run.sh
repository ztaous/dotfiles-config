#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SSH_KEY="$HOME/.ssh/id_ed25519_github"
BACKUPS="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/backups"
next_steps=

backup_path() {
  local dir="$BACKUPS/$1" snapshot
  mkdir -p "$dir" && snapshot=$(mktemp -d "$dir/backup.XXXXXX") || return 1
  printf '%s/pending\n' "$snapshot"
}

complete_backup() {
  local saved="${1%/*}/config"
  mv "$1" "$saved"
  echo "backed up $2 -> $saved"
}

clear_backups() {
  if [ -d "$BACKUPS" ]; then
    # A replacement in progress still needs its pending backup for rollback.
    find "$BACKUPS" -type d -name 'backup.??????' -prune \
      \( -exec test -e '{}/config' \; -o -exec test -L '{}/config' \; \) \
      -exec rm -rf -- {} +
  fi
}

link() {
  local src="$DOTFILES/$1" dst="$HOME/$2"
  local backup=
  if [ ! -e "$src" ]; then
    echo "missing source: $src" >&2
    return 1
  fi
  mkdir -p "$(dirname "$dst")"
  [ "$(readlink "$dst" 2>/dev/null)" = "$src" ] && return
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    backup=$(backup_path "$2")
    mv "$dst" "$backup"
  fi
  if ! ln -sn "$src" "$dst"; then
    if [ -n "$backup" ] && [ ! -e "$dst" ] && [ ! -L "$dst" ]; then
      mv "$backup" "$dst"
      rmdir "${backup%/*}"
    elif [ -n "$backup" ]; then
      echo "original configuration is at $backup" >&2
    fi
    return 1
  fi
  if [ -n "$backup" ]; then
    complete_backup "$backup" "$dst"
  fi
  echo "linked $2"
}

install_packages() {
  echo "Checking core packages"
  bash "$DOTFILES/scripts/packages.sh"
}

prepare_ssh_dir() {
  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh"
}

has_github_host() {
  grep -Eiq '^[[:space:]]*Host[[:space:]]+([^#]*[[:space:]])?github\.com([[:space:]]|$)' "$1" 2>/dev/null
}

configure_ssh() (
  local config="$HOME/.ssh/config" template="$DOTFILES/ssh/config"
  local existing="$config" legacy staged backup=

  if [ -L "$config" ]; then
    echo "Skipping SSH config update because $config is a symlink." >&2
    return 0
  fi
  if grep -Eiq '^[[:space:]]*Include([[:space:]=]|$)' "$config" 2>/dev/null; then
    echo "Skipping SSH config update because $config uses Include." >&2
    return 0
  fi

  if has_github_host "$config"; then
    # Repair a generated config only when its contents still match the original output.
    legacy="$(cat "$template" && printf '    IgnoreUnknown UseKeychain\n    UseKeychain yes\n')"
    if cmp -s "$config" <(printf '%s\n' "$legacy"); then
      existing=
    elif [ -f "$config.bak" ] && cmp -s "$config" <(printf '%s\n\n' "$legacy" && cat "$config.bak"); then
      existing="$config.bak"
    else
      chmod 600 "$config"
      return
    fi
  fi

  staged=$(mktemp "$config.XXXXXX")
  trap 'rm -f -- "$staged"' EXIT
  cat "$template" > "$staged"
  if [ "$(uname)" = Darwin ] && [ "$(command -v ssh)" = /usr/bin/ssh ]; then
    printf '    UseKeychain yes\n' >> "$staged"
  fi
  if [ -n "$existing" ] && [ -e "$existing" ]; then
    # Give the user's original global options the same scope after the GitHub block.
    printf '\nHost *\n' >> "$staged"
    cat "$existing" >> "$staged"
  fi
  chmod 600 "$staged"

  if [ -e "$config" ] && [ "$existing" != "$config.bak" ]; then
    backup=$(backup_path .ssh/config)
    cp -p "$config" "$backup"
  fi
  mv -f "$staged" "$config"
  if [ -n "$backup" ]; then
    complete_backup "$backup" "$config"
  fi
  echo "configured .ssh/config"
)

setup_macos() {
  local note
  [ "$(uname)" = "Darwin" ] || return 0
  note=$(bash "$DOTFILES/scripts/macos.sh")
  if [ -n "$note" ]; then
    next_steps+=$'\n  - '"$note"
  fi
}

link_format() {
  link .editorconfig      .editorconfig
  link .clang-format      .clang-format
}

link_git() {
  link git/config         .config/git/config
}

link_bash() {
  link bash/bash_profile  .bash_profile
  link bash/bashrc        .bashrc
}

link_tmux() {
  link tmux/tmux.conf     .config/tmux/tmux.conf
}

link_nvim() {
  if [ -d "$DOTFILES/nvim" ]; then
    link nvim .config/nvim
  else
    echo "warning: nvim config not found; skipping link" >&2
  fi
}

sync_skills() {
  local dst skill src target
  local legacy="$HOME/.config/opencode/skills"
  local destinations=(
    "$HOME/.agents/skills"
    "$HOME/.claude/skills"
  )

  for dst in "${destinations[@]}"; do
    mkdir -p "$dst"

    for target in "$dst"/*; do
      [ -L "$target" ] || continue
      case "$(readlink "$target")" in
        "$DOTFILES/agents/skills/"*)
          [ -e "$target" ] || {
            rm "$target"
            echo "removed stale skill link ${target#$HOME/}"
          }
          ;;
      esac
    done

    for src in "$DOTFILES"/agents/skills/*; do
      [ -d "$src" ] || continue
      skill="${src##*/}"
      link "agents/skills/$skill" "${dst#$HOME/}/$skill"
    done
  done

  for dst in "${destinations[@]}"; do
    [ "$legacy" -ef "$dst" ] && return 0
  done

  for target in "$legacy"/*; do
    if [ -L "$target" ] && [ "$(readlink "$target")" = "$DOTFILES/agents/skills/${target##*/}" ]; then
      rm -- "$target"
      echo "removed redundant skill link ${target#$HOME/}"
    fi
  done
}

link_agents() {
  local src target
  local commands=agents/opencode/commands
  local destination=.config/opencode/commands

  link agents/AGENTS.md .codex/AGENTS.md
  link agents/AGENTS.md .claude/CLAUDE.md
  link agents/AGENTS.md .config/opencode/AGENTS.md
  for src in "$DOTFILES/$commands"/*.md; do
    link "$commands/${src##*/}" "$destination/${src##*/}"
  done
  for target in "$HOME/$destination"/*.md; do
    if [ -L "$target" ] && [ ! -e "$target" ] && [ "$(readlink "$target")" = "$DOTFILES/$commands/${target##*/}" ]; then
      rm -- "$target"
      echo "removed stale command link $destination/${target##*/}"
    fi
  done
  link agents/opencode/agents/reviewer.md .config/opencode/agents/reviewer.md
  sync_skills
}

setup_agents() {
  echo "Setting up agent tools and configuration"
  bash "$DOTFILES/scripts/agents.sh"
  link_agents
}

gen_ssh_key() {
  if [ -f "$SSH_KEY" ]; then
    chmod 600 "$SSH_KEY"
    return
  fi
  ssh-keygen -t ed25519 -f "$SSH_KEY" -C "$(whoami)@$(hostname)"
  echo
  if [ "$(uname)" = "Darwin" ]; then
    pbcopy < "$SSH_KEY.pub"
    echo "public key copied to the clipboard"
  else
    cat "$SSH_KEY.pub"
  fi
  next_steps+=$'\n  - Add the public key at https://github.com/settings/keys as both an authentication key and a signing key.'
}

setup_ssh() {
  prepare_ssh_dir
  configure_ssh
  gen_ssh_key
}

setup_core() {
  install_packages
  echo "Setting up core configuration"
  setup_macos
  link_format
  link_git
  link_bash
  setup_ssh
  link_tmux
  link_nvim
}

setup_workstation() {
  setup_core
  setup_agents
  echo "Setting up workstation tools"
  exec bash "$DOTFILES/scripts/workstation.sh" "$next_steps"
}

usage() {
  local command="./${0##*/}"
  cat <<EOF
Setup
  $command               Install core packages and configure Bash, Git, SSH, tmux, and Neovim.
  $command workstation   Run core and agent setup, then add desktop apps and workstation CLIs.

Selective setup
  $command packages      Install core packages only.
  $command agents        Install OpenCode, Claude Code, and Codex CLI and link their configuration.
  $command <target> ...  Configure one or more of format, git, bash, ssh, tmux, nvim.

  $command --clear-backups  Remove completed backups created by setup.
  $command --help           Show this help. The all target is an alias for core setup.
EOF
}

validate_target() {
  case "$1" in
    all|workstation|packages|format|git|bash|ssh|tmux|nvim|agents) ;;
    *)
      echo "unknown target: $1" >&2
      usage >&2
      return 1
      ;;
  esac
}

run_target() {
  case "$1" in
    all) setup_core ;;
    workstation) setup_workstation ;;
    packages) install_packages ;;
    format) link_format ;;
    git) link_git ;;
    bash) link_bash ;;
    ssh) setup_ssh ;;
    tmux) link_tmux ;;
    nvim) link_nvim ;;
    agents) setup_agents ;;
  esac
}

if [ "$#" -eq 0 ]; then
  set -- all
fi

if [ "$#" -eq 1 ] && { [ "$1" = "-h" ] || [ "$1" = "--help" ]; }; then
  usage
  exit
fi

if [ "$#" -eq 1 ] && [ "$1" = "--clear-backups" ]; then
  clear_backups
  exit
fi

for target in "$@"; do
  validate_target "$target"
done

if [ "$#" -gt 1 ]; then
  for target in "$@"; do
    if [ "$target" = "all" ] || [ "$target" = "workstation" ]; then
      echo "$target cannot be combined with other targets" >&2
      exit 1
    fi
  done
fi

if [ ! -f "$SSH_KEY" ] && [ ! -t 0 ]; then
  for target in "$@"; do
    case "$target" in
      all|workstation|ssh)
        echo "No GitHub SSH key found at $SSH_KEY. Run setup in an interactive terminal to create it." >&2
        exit 1
        ;;
    esac
  done
fi

trap 'if [ -n "$next_steps" ]; then printf "Next steps%s\n" "$next_steps"; fi' EXIT
for target in "$@"; do
  run_target "$target"
done

case "$1" in
  all) echo "Core setup complete." ;;
  *) echo "Setup complete." ;;
esac
