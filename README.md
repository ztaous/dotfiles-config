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
The command-line packages include `jq` for working with JSON.

On macOS, the initial Homebrew install and registering Homebrew Bash in
`/etc/shells` may request administrator approval during setup. Open a new
terminal after setup if the login shell changed.

### 3. Register your GitHub key

Add the generated public key at <https://github.com/settings/keys> as both an
authentication key and a signing key. The script copies a newly generated public
key to the clipboard on macOS and prints it on Linux.

## Workstation setup

On a personal Mac or Linux desktop, use this command in step 2 to install the
base setup and the workstation tools together:

```sh
./run.sh workstation
```

This installs Docker with Compose, Hex, Bruno, DBeaver Community, Syncthing,
OpenCode, Claude Code, and Codex CLI. macOS uses Docker Desktop and the Syncthing
menu-bar app. Linux uses Docker Engine and requires a desktop supported by
[Hex](https://anoma.ly/hex/linux), including glibc 2.36 or newer. Arch installs
Bruno as an AppImage and adds it to the application launcher.

Open Docker Desktop on Mac, or start the Docker service on Linux when needed.
Launch Hex for microphone permissions and its speech model, and sign in to the
coding agents you use. Syncthing is installed for you to pair and configure
when you want to sync files. Projects that use PostgreSQL can start it through
their own Compose file and connect to it from DBeaver.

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
