# dotfiles-config

A terminal-based development environment for macOS and Linux, built around
Bash, [tmux](tmux/README.md) and [Neovim](nvim/README.md).

The default setup includes shared shell history, project-wide search,
[code formatting](nvim/README.md#language-support), [Git review](nvim/README.md#git-review)
and SSH commit signing.

## Setup

The installer supports macOS on Apple Silicon, Debian 13+, Ubuntu 24.04+,
Fedora and Arch Linux. It requires Git and, on macOS, the Command Line Tools
for Xcode (`xcode-select --install`).

Setup creates symbolic links to the repository, so choose a permanent
location for the clone. Keep it outside `~/.config`, the directory used
for the tmux and Neovim links.

```sh
git clone https://github.com/ztaous/dotfiles-config.git
cd dotfiles-config
```

Run setup from a regular user account. The installer lists any existing
files and directories it would replace. **Replacement deletes them without
a backup.** Press Enter at the prompt to cancel.

| Command | Installation |
|---|---|
| `./run.sh` | [Development tools](scripts/install/packages.sh), Bash, tmux, Neovim, Git, SSH and formatting defaults |
| `./run.sh workstation` | Default setup plus Docker with Compose, Bruno, DBeaver, [Hex](https://anoma.ly/hex/linux), [coding agents](agents/README.md#setup), `gh` and `glab` where available |

On macOS, the default and workstation installations set Homebrew Bash as
the login shell. On Arch, installing missing packages also upgrades the system.

Open a new Bash session after setup. For GitHub and GitLab,
[register the SSH key](git/README.md#ssh-keys) for authentication and signing.

### Selective installation

`./run.sh packages` installs just the development tools. To use existing
tools, choose the configurations to link. For example, `./run.sh tmux nvim`
sets up only tmux and Neovim. `./run.sh --help` lists all targets.

## Customization

- **Bash:** [`.bashrc`](bash/bashrc) sets the prompt, synchronizes history
  and loads fzf key bindings. [`.bash_profile`](bash/bash_profile) loads it at login.
- **tmux:** [`tmux.conf`](tmux/tmux.conf) defines pane controls and clipboard
  bindings. Press `Ctrl-b r` to reload changes.
- **Neovim:** Edit [general settings](nvim/lua/config/) or the individual
  [plugin configurations](nvim/lua/plugins/).
- **Formatting:** [`.editorconfig`](.editorconfig) sets indentation by file type.
  [`.clang-format`](.clang-format) uses tabs for C and spaces for C++.
- **Git and SSH:** See [commit identity](git/README.md#commit-identity) for
  per-project email addresses and [personal host settings](git/README.md#existing-configuration)
  for SSH overrides.

## Updates

For a default or workstation installation, run the following from a clean
`main` branch:

```sh
git fetch origin main &&
git merge --ff-only --no-overwrite-ignore FETCH_HEAD &&
./run.sh refresh
```

The merge stops if it would overwrite an ignored file. `refresh` restores
the configuration links and reapplies settings without installing packages.
For a selective installation or new packages, replace `./run.sh refresh`
with the original setup command.

## Testing

Run `./run.sh test` to check setup and recovery, Bash history, Git and SSH
settings, Neovim review shortcuts and development workflows.

The [tests](tests/) use temporary home directories and repositories to
leave your configuration untouched. They require Git, OpenSSH, Python 3,
jq and Neovim.

## Recovery

Moving the repository breaks the configuration links. The simplest fix is
to move it back. To keep the new location, update the references to the old
directory before running setup again:

1. Run `git config --global --edit` and look for an `[include]` entry
   pointing to the old [`git/shared`](git/shared) file. Change that path
   to the new one.
2. Setup stops at a broken SSH link. Check its destination with
   `readlink ~/.ssh/config`. Remove the broken link only if it points
   to `ssh/config` in the old directory.

Rerun the original setup command from the new directory to recreate the links.
