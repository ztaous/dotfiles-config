# dotfiles

Personal dotfiles for macOS and Linux, built around Bash, tmux and Neovim.

Most of the configuration lives here. A change to `~/.bashrc`, for
example, shows up in `git diff` because the file links to this checkout.
Personal Git and SSH configuration, keys and credentials belong outside
the checkout.

## Components

| Component | Features | Default location |
|---|---|---|
| Bash | History shared across terminals, current Git branch in the prompt, fzf search | [`~/.bash_profile`](bash/bash_profile), [`~/.bashrc`](bash/bashrc) |
| [tmux](tmux/README.md) | Vim-style pane controls, system clipboard and a [three-pane workspace](tmux/README.md#development-layout) | [`~/.config/tmux/tmux.conf`](tmux/tmux.conf) |
| [Neovim](nvim/README.md) | Project search, [language support](nvim/README.md#language-support), formatting and [Git review](nvim/README.md#git-review) | [`~/.config/nvim/`](nvim/) |
| [Git](git/README.md) | SSH commit signing, [automatic email selection](git/README.md#commit-identity) and `git logline` | `~/.config/git/config` includes [`git/shared`](git/shared) |
| [SSH](git/README.md#ssh-keys) | Host settings and local overrides | [`~/.ssh/config`](ssh/config) |
| Formatting | Indentation by file type and separate C and C++ styles | [`~/.editorconfig`](.editorconfig), [`~/.clang-format`](.clang-format) |
| [Coding agents](agents/README.md) (optional) | OpenCode, Claude Code and Codex share the same [development workflow](agents/WORKFLOW.md) | [Client settings](agents/README.md#configuration) |

## Setup

Supported systems: Apple Silicon macOS, Debian 13+, Ubuntu 24.04+, Fedora
and Arch Linux. Setup requires Git and, on macOS, Apple's developer tools
(`xcode-select --install`).

From a regular user account:

```sh
git clone https://github.com/ztaous/dotfiles-config.git
cd dotfiles-config
```

Setup lists conflicting paths and asks once. The default is to decline.
**Replacement deletes the listed files and directories without backups.**

| Command | Scope |
|---|---|
| `./run.sh` | Core: [development tools](scripts/install/packages.sh) and all components except coding agents |
| `./run.sh agents` | Coding agents and their configuration |
| `./run.sh workstation` | Core and agents, plus Docker and Compose, Bruno, DBeaver, [Hex](https://anoma.ly/hex/linux) and GitHub and GitLab tools where available |
| `./run.sh packages` | Core packages only |
| `./run.sh tmux nvim` | Only the tmux and Neovim links. `./run.sh --help` lists all targets |

On macOS, core setup changes the login shell to Homebrew Bash. A new
Bash session picks up the settings. [SSH key registration](git/README.md#ssh-keys)
is a separate step for each hosting service.

## Maintenance

Moving the checkout breaks the links. Most edits only need a reload,
such as `Ctrl-b r` after a change to `tmux/tmux.conf`.

To update an existing core installation:

```sh
git pull --ff-only && ./run.sh refresh
```

`refresh` reapplies the full core configuration and any previously linked
agent settings. It skips package installation. For a partial setup or new
packages, rerun the original setup command after pulling.

`./run.sh check` tests [setup and editor behavior](scripts/checks/) in
temporary homes and repositories. It requires Git, OpenSSH, Python 3, jq
and Neovim. Codex rule checks run when Codex is installed.
