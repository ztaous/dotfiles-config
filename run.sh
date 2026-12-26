#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
[[ ${HOME:-} == /* && $HOME != / ]] || { echo 'Set HOME to your home directory.' >&2; exit 1; }
HOME=${HOME%/}
. "$DOTFILES/scripts/lib/output.sh"
. "$DOTFILES/scripts/lib/files.sh"
. "$DOTFILES/scripts/configure/git.sh"
. "$DOTFILES/scripts/configure/ssh.sh"
. "$DOTFILES/scripts/configure/agents.sh"

next_steps=
shell_step=

install_packages() {
  local tool
  bash "$DOTFILES/scripts/install/packages.sh"
  if ! [[ "$(java -version 2>&1)" =~ version[[:space:]]+\"25(\.|\") ]] ||
    ! [[ "$(javac -version 2>&1)" =~ ^javac[[:space:]]+25(\.|$) ]]; then
    shell_step="Open a new Bash terminal to use Java 25."
  else
    for tool in nvim tree-sitter; do
      if [ -x "$HOME/.local/share/dotfiles/editor/bin/$tool" ] &&
        [ "$(command -v "$tool")" != "$HOME/.local/share/dotfiles/editor/bin/$tool" ]; then
        shell_step="Open a new Bash terminal to load the editor tools."
        break
      fi
    done
  fi
  setup_status "Core packages" "Ready"
}

setup_macos() {
  local brew_bash=/opt/homebrew/bin/bash current_shell
  [ "$(uname)" = "Darwin" ] || return 0
  grep -qx "$brew_bash" /etc/shells || echo "$brew_bash" | sudo tee -a /etc/shells >/dev/null
  current_shell="$(dscl . -read "/Users/$USER" UserShell | awk '{print $2}')"
  if [ "$current_shell" != "$brew_bash" ]; then
    chsh -s "$brew_bash" >&2
    echo "  Changed the login shell to Homebrew Bash"
  fi
}

check_shell_path() {
  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) shell_step=${shell_step:-Open a new Bash terminal to load the configuration.} ;;
  esac
}

prepare_next_steps() {
  if [ -n "$shell_step" ]; then
    if [ ! "$HOME/.bashrc" -ef "$DOTFILES/bash/bashrc" ]; then
      shell_step="Run ./run.sh bash, then open a new Bash terminal."
    fi
    next_steps=$'\n  - '"$shell_step$next_steps"
    shell_step=
  fi
}

link_bash() {
  if [ ! "$HOME/.bashrc" -ef "$DOTFILES/bash/bashrc" ]; then
    shell_step=${shell_step:-Open a new Bash terminal to load the configuration.}
  fi
  link bash/bash_profile  .bash_profile
  link bash/bashrc        .bashrc
  check_shell_path
}

setup_agents() {
  local opencode_installed=false
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
  if command -v opencode >/dev/null 2>&1 || [ -x "$HOME/.local/bin/opencode" ]; then
    opencode_installed=true
  fi
  bash "$DOTFILES/scripts/install/agents.sh"
  check_shell_path
  if [ "$opencode_installed" = false ]; then
    next_steps+=$'\n  - Open OpenCode and use /connect to sign in to a model provider.'
  fi
}

selected() {
  [[ " $targets " == *" $1 "* ]]
}

usage() {
  local command="./${0##*/}"
  cat <<EOF
Setup
  $command               Install core packages and configure Bash, Git, SSH, tmux, and Neovim.
  $command workstation   Run core and agent setup, then add desktop apps and workstation CLIs.
  $command refresh       Reapply core and previously linked agent configuration without installing packages.

Selective setup
  $command packages      Install core packages only.
  $command agents        Install OpenCode, Claude Code, and Codex CLI and link their configuration.
  $command <target> ...  Configure one or more of format, git, bash, ssh, tmux, nvim.

  $command test          Run all tests without installing anything.
  $command --help        Show this help. The all target is an alias for core setup.
EOF
}

if [ "$#" -eq 0 ]; then
  set -- all
fi

if [ "$#" -eq 1 ]; then
  case "$1" in
    -h|--help) usage; exit ;;
    test)
      for suite in "$DOTFILES"/tests/*.test.sh; do
        bash "$suite"
      done
      exit ;;
  esac
fi

targets=
for target in "$@"; do
  case "$target" in
    all|workstation|refresh)
      [ "$#" = 1 ] || { echo "$target cannot be combined with other targets" >&2; exit 1; }
      targets="format bash git ssh tmux nvim"
      case "$target" in
        all) targets+=" packages" ;;
        workstation) targets+=" packages agents" ;;
      esac ;;
    packages|format|git|bash|ssh|tmux|nvim|agents) targets+=" $target" ;;
    *) echo "unknown target: $target" >&2; usage >&2; exit 1 ;;
  esac
done

if selected agents || selected tmux || selected nvim; then
  if [[ -n ${XDG_CONFIG_HOME:-} && ${XDG_CONFIG_HOME%/} != "$HOME/.config" && ! $XDG_CONFIG_HOME -ef "$HOME/.config" ]]; then
    echo 'Neovim, tmux and agent setup require XDG_CONFIG_HOME to be unset or ~/.config.' >&2
    exit 1
  fi
fi
setup_heading "Setup"
if selected git || selected ssh; then check_parent "$HOME/.ssh/config"; fi
if selected git; then prepare_git "$1"; fi
if [ "$1" = refresh ] && agents_linked; then targets+=" agents"; fi
if selected format; then
  link .editorconfig .editorconfig
  link .clang-format .clang-format
fi
if selected bash; then link_bash; fi
if selected tmux; then link tmux/tmux.conf .config/tmux/tmux.conf; fi
if selected nvim; then link nvim .config/nvim; fi
if selected ssh; then link_ssh; fi
if selected agents; then link_agents; fi
confirm_replacements

trap 'result=$?; prepare_next_steps; setup_finish "$result"' EXIT
if selected packages; then install_packages; fi
if [ "$1" = all ] || [ "$1" = workstation ]; then setup_macos; fi
if selected agents && [ "$1" != refresh ]; then setup_agents; fi
if selected git || selected ssh; then create_ssh_key; fi
if selected git; then setup_git "$1"; fi
if selected ssh; then
  # SSH rejects configuration files that other users can change.
  chmod go-w "$DOTFILES/ssh/config"
fi
install_links
# A retry needs both the Git include and the SSH link to identify the old checkout.
if [ -n "$previous_root" ]; then finish_move; fi
if selected agents; then install_agent_settings; fi
if [ "$1" = workstation ]; then
  prepare_next_steps
  exec bash "$DOTFILES/scripts/install/workstation.sh" "$next_steps"
fi
