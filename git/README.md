# Git and SSH

Git uses Neovim for commit messages and SSH for commit signing.
`git logline` shows the commit graph across branches. During a merge,
`zdiff3` shows the common ancestor alongside the two conflicting versions.

## Git configuration

The global Git file includes the shared defaults from this checkout.
The identity settings stay in local files. Each commit records the
author's and committer's names and email addresses.

| File | Contents |
|---|---|
| `~/.config/git/config` | Commit name, default email and a reference to `git/shared` |
| [`git/shared`](shared) | Editor, merge style, aliases, signing and GitLab URL patterns |
| `~/.config/git/gitlab` | Optional email for GitLab.com |

Git reads settings in order. The default email comes **before** the
`git/shared` include so the GitLab email can override it.

## Commit identity

The optional GitLab email replaces the default when **any remote**
matches a [GitLab.com URL pattern](shared). A GitLab mirror counts
even if `origin` points to GitHub.

A repository's own `user.email` overrides both. This also works for
self-hosted GitLab instances and custom SSH aliases, which the shared
patterns don't match.

| Task | Command |
|---|---|
| Check the next commit's author | `git var GIT_AUTHOR_IDENT` |
| Find where each email is set | `git config --show-origin --get-all user.email` |
| Set this repository's email | `git config --local user.email "other@example.com"` |
| Set the GitLab email | `git config --file ~/.config/git/gitlab user.email "lab@example.com"` |
| Set the default email | `git config --global user.email "new@example.com"` |

The GitLab command assumes `~/.config/git` exists.

## Setup

[Core setup](../README.md#setup) includes Git and SSH. `./run.sh git ssh`
configures just these two tools. The first interactive setup asks for
missing identity details and an optional GitLab email. `refresh` skips
these prompts. The [email commands](#commit-identity) also work later
if you skipped the GitLab email.

### Existing Git settings

With `XDG_CONFIG_HOME` set, the global file is `$XDG_CONFIG_HOME/git/config`.
Setup also recognizes `~/.gitconfig`. If both files exist, or if the
configuration includes other files or custom signing settings, setup
skips the shared defaults.

**An existing `git/shared` include stays active even when setup skips Git.**
If you manage signing separately, remove that include before updating
the checkout.

### Personal SSH hosts

The [shared SSH configuration](../ssh/config) reads `~/.ssh/config.local`
first. Setup stops if `~/.ssh/config` is already a personal file. Rename it
to `~/.ssh/config.local` before retrying. If both files exist, merge the
settings into `config.local` and keep the original `config` elsewhere.

## SSH keys

Setup creates a key if needed. Only the **public key**
(`~/.ssh/id_ed25519_git.pub`) goes to the hosting service.

- [GitHub](https://github.com/settings/keys) has separate entries for authentication and signing.
- [GitLab](https://gitlab.com/-/user_settings/ssh_keys) offers both uses in one entry.

`ssh-add ~/.ssh/id_ed25519_git` loads the key into the SSH agent.
On macOS, `/usr/bin/ssh-add --apple-use-keychain ~/.ssh/id_ed25519_git`
also saves the passphrase in Keychain.

## Optional command-line sign-in

Workstation setup installs `gh` and `glab` where available. Each has its
own sign-in. If the host already has your SSH key, you can skip the upload.

```sh
gh auth login --hostname github.com --web --git-protocol ssh
glab auth login --git-protocol ssh
```
