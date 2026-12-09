# dotfiles

Configuration for Bash, Git, SSH, tmux, and Neovim.

## Supported systems

- Debian and Ubuntu
- Fedora, RHEL, and CentOS
- Arch Linux
- Apple Silicon macOS

## Setup

On macOS, check Apple's developer tools with `xcode-select --print-path && clangd --version`.
If the tools are missing, run `xcode-select --install` and repeat the check when
installation finishes. An existing Xcode installation also works if the check passes.

From the cloned repository, run one command as a regular user.

| Command | Installs |
|---|---|
| `./run.sh` | Command-line packages and dotfiles |
| `./run.sh workstation` | Base setup plus Docker with Compose, Hex, Bruno, DBeaver Community, Syncthing, OpenCode, Claude Code, and Codex CLI |

After workstation setup, open Docker Desktop on macOS to finish its first-run
setup. On Linux, Hex requires [a supported desktop](https://anoma.ly/hex/linux)
and glibc 2.36 or later.

On macOS, a login shell change takes effect in a new terminal.

Add the generated public key at <https://github.com/settings/keys> as both an
authentication key and a signing key. The script copies a newly generated public
key to the clipboard on macOS and prints it on Linux.

## Selective setup

Run individual parts without installing packages:

```sh
./run.sh tmux
./run.sh nvim
./run.sh agents
./run.sh bash git ssh
```

Available targets are `packages`, `format`, `git`, `bash`, `ssh`, `tmux`, `nvim`,
and `agents`. Include `packages` explicitly when package installation is needed.

## Backups

Before replacing an existing configuration, the setup moves it to the same path
with a `.bak` suffix. A later replacement overwrites the previous backup.
Correct links remain unchanged when the setup runs again.

Remove backups created for managed configuration paths with:

```sh
./run.sh --clear-backups
```

This command does not change the active configuration.

## Components

| Source | Configured location |
|---|---|
| `.editorconfig` | `~/.editorconfig` |
| `.clang-format` | `~/.clang-format` |
| `bash/bash_profile` | `~/.bash_profile` |
| `bash/bashrc` | `~/.bashrc` |
| `git/config` | `~/.config/git/config` |
| `ssh/config` | GitHub entry in `~/.ssh/config` |
| `tmux/tmux.conf` | `~/.config/tmux/tmux.conf` |
| `nvim/` | `~/.config/nvim` |
| `agents/AGENTS.md` | Codex, Claude Code, and OpenCode user instructions |

See [Neovim](nvim/README.md) and [tmux](tmux/README.md) for component usage.
