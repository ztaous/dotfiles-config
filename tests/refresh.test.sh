#!/usr/bin/env bash
set -euo pipefail

. "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"
fail() { echo "FAIL $1" >&2; exit 1; }
refresh() { bash "$root/run.sh" refresh </dev/null > "$work/log" 2>&1; }

unset GIT_CONFIG_GLOBAL
export XDG_CONFIG_HOME="$HOME/.config"
old="$(cd "$work" && pwd -P)/checkout"
mkdir -p "$HOME/.ssh" "$old/git"
cp -R "$root"/{run.sh,.editorconfig,.clang-format,bash,nvim,scripts,ssh,tmux} "$old/"
cp "$root"/git/{config,gitlab} "$old/git/"
ssh-keygen -q -t ed25519 -N '' -C test -f "$HOME/.ssh/id_ed25519_git"
echo 'Host personal' > "$HOME/.ssh/config.local"
key=$(git hash-object "$HOME/.ssh/id_ed25519_git")
root=$old
git init -q "$root"
cd "$root"
git config user.name 'Project Author'
git config core.editor project
git config commit.gpgsign false
terminal_setup $'Unused\nunused@example.invalid\n' refresh
[[ -f "$XDG_CONFIG_HOME/git/config" ]] || fail 'refresh missed Git setup'
if git config --global --get user.email >/dev/null; then fail 'refresh prompted for identity'; fi
git config --global user.name 'Test User'
git config --global core.editor personal
cd "$work"
root="$old moved"
mv "$old" "$root"
cd "$root"

mkdir "$old"
if refresh; then fail 'assumed an existing directory had moved'; fi
[[ $(git config --global include.path) == "$old/git/config" ]] || fail 'changed an existing checkout path'
rmdir "$old"

for target in "$work/elsewhere/ssh/config" "$old/ssh/config"$'\n'; do
  rm "$HOME/.ssh/config"
  ln -s "$target" "$HOME/.ssh/config"
  if refresh; then fail 'accepted unrelated SSH link'; fi
  readlink -n "$HOME/.ssh/config" | cmp -s - <(printf %s "$target") || fail 'changed unrelated SSH link'
done
rm "$HOME/.ssh/config"
ln -s "$old/ssh/config" "$HOME/.ssh/config"
git config --global --add include.path "$HOME/other"
if refresh; then fail 'accepted ambiguous Git includes'; fi
[[ $(readlink "$HOME/.bashrc") == "$old/bash/bashrc" ]] || fail 'changed links before resolving Git conflict'
git config --global --fixed-value --unset include.path "$HOME/other"
rm "$HOME/.config/nvim"
ln -s "$work/elsewhere/nvim" "$HOME/.config/nvim"
if refresh; then fail 'silently replaced unrelated editor link'; fi
[[ $(git config --global include.path) == "$old/git/config" ]] || fail 'updated Git before approval'
rm "$HOME/.config/nvim"

mkdir "$work/bin"
cat > "$work/bin/ln" <<'SH'
#!/bin/sh
case "$*" in *tmux.conf*) echo 'blocked tmux link' >&2; exit 1 ;; esac
command -p ln "$@"
SH
chmod +x "$work/bin/ln"
if PATH="$work/bin:$PATH" refresh; then fail 'ignored failed tmux link'; fi
grep -q 'blocked tmux link' "$work/log" || fail 'did not reach tmux'
[[ $(git config --global include.path) == "$old/git/config" ]] || fail 'changed Git before installing links'
rm "$work/bin/ln"

touch "$XDG_CONFIG_HOME/git/config.lock"
if refresh; then fail 'ignored Git lock'; fi
rm "$XDG_CONFIG_HOME/git/config.lock"
[[ $(readlink "$HOME/.ssh/config") == "$old/ssh/config" ]] || fail 'changed SSH before updating Git'

printf '#!/bin/sh\nexit 1\n' > "$work/bin/mv"
chmod +x "$work/bin/mv"
if PATH="$work/bin:$PATH" refresh; then fail 'ignored failed SSH replacement'; fi
grep -q 'Could not update the SSH link' "$work/log" || fail 'did not reach SSH'
[[ $(git config --global include.path) == "$old/git/config" ]] || fail 'did not restore Git after SSH failure'

refresh || { cat "$work/log"; fail 'could not resume refresh'; }
[[ "$HOME/.bashrc" -ef "$root/bash/bashrc" && "$HOME/.ssh/config" -ef "$root/ssh/config" ]] || fail 'broken links after move'
[[ "$HOME/.config/tmux/tmux.conf" -ef "$root/tmux/tmux.conf" ]] || fail 'did not retry tmux'
[[ "$HOME/.config/nvim" -ef "$root/nvim" ]] || fail 'did not restore editor link'
[[ ! -L "$HOME/.config/opencode/opencode.jsonc" ]] || fail 'move activated optional agents'
[[ $(git config --global --get-all include.path) == "$root/git/config" ]] || fail 'old Git include after move'
[[ $(git config --global user.name) == 'Test User' && $(git config --global core.editor) == personal ]] || fail 'lost Git settings'
[[ $(git config --global --includes commit.gpgsign) == true ]] || fail 'lost shared signing settings'
[[ $(git hash-object "$HOME/.ssh/id_ed25519_git") == "$key" ]] || fail 'replaced SSH key'
grep -qx 'Host personal' "$HOME/.ssh/config.local" || fail 'lost SSH hosts'
echo 'Refresh and relocation OK'
