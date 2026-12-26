# Git and SSH

The [shared Git configuration](shared) enables SSH commit signing, uses
Neovim for commit messages and adds `git logline` for a graph of all branches.
Merge conflicts use `zdiff3`, which shows the common ancestor alongside
the two versions.

## Setup

The [default installation](../README.md#setup) includes Git and SSH.
For just these two tools, run `./run.sh git ssh` from the repository root.
The installer asks for a name and email address if either is missing,
along with an optional email address for GitLab.com.

The global Git configuration holds the name, default email and an `include`
for `git/shared`. Setup uses `~/.config/git/config` by default and respects
`XDG_CONFIG_HOME`. It also recognizes an existing `~/.gitconfig`.

### Existing configuration

**Git.** Setup skips the shared defaults when both global files exist
or when it finds custom includes or signing settings. An existing
`git/shared` include stays active. To manage signing independently, remove
that include with `git config --global --edit` before updating the repository.

**SSH.** The [shared configuration](../ssh/config) reads `~/.ssh/config.local`
first so personal host settings take precedence. If setup stops because
`~/.ssh/config` is a personal file, rename it to `config.local` in the same
directory. If `config.local` already exists, merge the entries there and
move the original `config` aside before retrying.

### Moving the repository

Run `./run.sh refresh` from the new directory to restore the configuration.

If setup stops, update any [`git/shared`](shared) include that still
points to the old repository. Remove a broken SSH link only if
`readlink ~/.ssh/config` shows the old `ssh/config` path.

## Commit identity

To check which identity Git will use, run these commands in the project:

```sh
git var GIT_AUTHOR_IDENT
git config --show-origin --get-all user.email
```

The default email comes before the `git/shared` include so the optional
address in `~/.config/git/gitlab` can override it. The override applies
when **any remote** matches a [GitLab.com URL](shared), even if the
repository uses GitHub as `origin` and GitLab only as a mirror.

A repository's own address takes precedence over both, which is useful
for self-hosted GitLab instances and custom SSH aliases.

| Address to change | Command |
|---|---|
| Default | `git config --global user.email "name@example.com"` |
| GitLab.com | `mkdir -p ~/.config/git && git config --file ~/.config/git/gitlab user.email "work@example.com"` |
| Current repository | `git config --local user.email "project@example.com"` |

## SSH keys

Setup creates `~/.ssh/id_ed25519_git` if needed. Git uses this key to sign
commits, and SSH uses it to connect to GitHub and GitLab. Register only the
public key, `~/.ssh/id_ed25519_git.pub`:

- [GitHub](https://github.com/settings/keys) requires two entries for the
  same key, one for authentication and one for signing.
- [GitLab](https://gitlab.com/-/user_settings/ssh_keys) supports both uses
  in a single entry.

To load the key into a running SSH agent, use `ssh-add ~/.ssh/id_ed25519_git`.
On macOS, `/usr/bin/ssh-add --apple-use-keychain ~/.ssh/id_ed25519_git`
also saves the passphrase in Keychain.

## Optional command-line sign-in

The workstation installation includes `gh` and `glab` where available.
These tools need their own sign-in to manage issues and pull or merge
requests. Run the command for the relevant service and skip the key upload
if the public key is already registered.

```sh
gh auth login --hostname github.com --web --git-protocol ssh
glab auth login --git-protocol ssh
```
