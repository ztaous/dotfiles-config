# dotfiles

Configuration for Bash, Git, SSH, tmux, and Neovim.

## Supported systems

- Debian and Ubuntu
- Fedora, RHEL, and CentOS
- Arch Linux
- Apple Silicon macOS

## Setup

### 1. Check the developer tools on macOS

On an Apple Silicon Mac, open Terminal and run:

```sh
xcode-select --print-path && clangd --version
```

If both commands succeed, continue to step 2. On a fresh Mac that needs the
tools, run `xcode-select --install` and wait for the macOS installation dialog
to finish. Then repeat the check. A working Xcode installation also satisfies
this step. Linux users can start at step 2.

### 2. Run the setup

Clone the repository, open its directory, and run this as your regular user:

```sh
./run.sh
```

The script installs command-line packages, links the configuration files, and
creates a GitHub SSH key if one does not already exist.

On macOS, the initial Homebrew install and registering Homebrew Bash in
`/etc/shells` may request administrator approval during setup. Open a new
terminal after setup if the login shell changed.

### 3. Register your GitHub key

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
