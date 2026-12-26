#!/usr/bin/env bash
set -euo pipefail

. "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"
fail() { echo "FAIL: $1" >&2; exit 1; }
if [ -e "$root/.git" ]; then
  files=$(git -C "$root" ls-files -- git ssh)
  [[ "$files" == $'git/README.md\ngit/config\ngit/gitlab\ngit/shared\nssh/config' ]] || fail 'review unexpected Git or SSH files'
  if git -C "$root" grep -IlE 'users\.noreply\.(github|gitlab)\.com|BEGIN ([A-Z0-9]+ )*PRIVATE KEY' -- .; then
    fail 'personal address or private key in tracked files'
  fi
fi
for file in "$root"/git/{config,gitlab,shared}; do
  if git config --file "$file" --get-regexp '^user\.(name|email)$' >/dev/null; then
    fail 'personal Git settings in shared defaults'
  fi
done
awk '
  { sub(/#.*/, ""); gsub(/=/, " "); key = tolower($1) }
  key == "host" { for (i = 2; i <= NF; i++) if ($i != "github.com" && $i != "gitlab.com") exit 1 }
  key == "user" && $2 != "git" { exit 1 }
  key ~ /^(match|hostname|proxyjump|proxycommand)$/ { exit 1 }
' "$root/ssh/config" || fail 'personal connection details belong in config.local'

unset GIT_CONFIG_GLOBAL GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL EMAIL SSH_AUTH_SOCK
repo="$work/test dotfiles"
mkdir -p "$repo/git" "$repo/ssh" "$repo/scripts"
cp "$root/run.sh" "$repo/"
cp -R "$root/scripts/configure" "$root/scripts/lib" "$repo/scripts/"
cp "$root/ssh/config" "$repo/ssh/"
cp "$root"/git/{config,gitlab,shared} "$repo/git/"
root=$repo
cd "$work"

setup() { bash "$repo/run.sh" "$@" </dev/null > "$work/log"; }
new_home() {
  export HOME="$work/$1"
  export XDG_CONFIG_HOME="$HOME/.config"
  mkdir -p "$HOME/.ssh" "$HOME/.config/git"
  ssh-keygen -q -t ed25519 -N '' -C test -f "$HOME/.ssh/id_ed25519_git"
}

# Upgrade existing Git includes
for layout in home xdg; do
  new_home "upgrade-$layout"
  config="$HOME/.gitconfig"
  if [ "$layout" = xdg ]; then config="$XDG_CONFIG_HOME/git/config"; fi
  defaults="$(cd "$repo/git" && pwd -P)"
  git config --file "$config" user.email default@example.invalid
  git config --file "$config" include.path "$defaults/shared"
  git config --file "$config" core.editor personal
  [[ $(git config commit.gpgsign) == true ]] || fail 'lost signing before upgrade'
  setup git
  [[ $(git config --global --get-all include.path) == "$defaults/config" ]] || fail "missed $layout upgrade"
  [[ $(git config --file "$config" --name-only --list) == $'user.email\ninclude.path\ncore.editor' ]] ||
    fail 'reordered personal settings'
  [[ $(git config core.editor) == personal && $(git config commit.gpgsign) == true ]] || fail 'lost settings on upgrade'
done

# Identity and signing
new_home unattended
setup git
grep -q 'user.email' "$work/log" || fail 'no identity guidance'
git init -q -b main project
if git -C project var GIT_AUTHOR_IDENT >/dev/null 2>&1; then fail 'inherited identity'; fi

new_home fresh
rmdir "$XDG_CONFIG_HOME/git"
before=$(git hash-object "$repo"/git/*)
terminal_setup $'Test User\ndefault@example.invalid\nlab@example.invalid' git
config="$HOME/.config/git/config"
[[ ! -e "$HOME/.gitconfig" && -f "$config" && ! -L "$config" ]] || fail 'unexpected global config'
[[ $(git config user.name) == 'Test User' && $(git config user.email) == default@example.invalid ]] || fail 'missing identity'
[[ $(git config user.signingkey) == '~/.ssh/id_ed25519_git.pub' ]] || fail 'signing key path'
if git config --get pull.rebase >/dev/null; then fail 'imposed a pull policy'; fi
git config --global user.email changed@example.invalid
git config --global core.editor custom
cp "$config" "$work/first"
terminal_setup '' git
cmp "$config" "$work/first"
if grep -q 'email:' "$work/log"; then fail 'repeated identity prompt'; fi
[[ $(git hash-object "$repo"/git/*) == "$before" ]] || fail 'tracked settings changed'
[[ $(git -C project config core.editor) == custom ]] || fail 'local override lost'
[[ $(git -C project config merge.conflictStyle) == zdiff3 ]] || fail 'missing defaults'
git -C project remote add origin git@github.com:group/project.git
[[ $(git -C project config user.email) == changed@example.invalid ]] || fail 'default identity'
git -C project remote add mirror https://gitlab.com.example.invalid/group/project.git
[[ $(git -C project config user.email) == changed@example.invalid ]] || fail 'matched an unrelated host'
for url in git@gitlab.com: gitlab.com: ssh://git@gitlab.com/ ssh://git@gitlab.com:22/ \
  ssh://git@altssh.gitlab.com:443/ https://{,user@}gitlab.com{,:443}/; do
  git -C project remote set-url mirror "${url}group/sub/project.git"
  [[ $(git -C project config user.email) == lab@example.invalid ]] || fail "wrong email for $url"
done
git -C project config user.email other@example.invalid
(
  cd project
  ssh-agent -a ./agent sh -ec '
    ssh-add -q "$HOME/.ssh/id_ed25519_git"
    git commit --allow-empty -qm signed
  '
)
[[ $(git -C project log -1 --format=%ae) == other@example.invalid ]] || fail 'wrong commit email'
git -C project cat-file commit HEAD | grep -q '^gpgsig -----BEGIN SSH SIGNATURE' || fail 'unsigned commit'

git -C project config --unset user.email
git -C project remote remove mirror
git -C project remote remove origin
git config --file "$repo/git/config" merge.conflictStyle diff3
[[ $(git config merge.conflictStyle) == diff3 ]] || fail 'shared settings did not update'
git config --file "$repo/git/config" merge.conflictStyle zdiff3
git config --global --unset core.editor
git config --file "$XDG_CONFIG_HOME/git/config" core.editor personal
setup git
setup git
[[ $(git config core.editor) == personal ]] || fail 'shared editor overrides personal settings'
[[ $(git config --get-all merge.conflictStyle) == zdiff3 ]] || fail 'repeated shared defaults'

# Existing global settings
new_home existing
git config --global user.name Existing
git config --global core.editor custom
git config --global gpg.ssh.allowedSignersFile "$HOME/signers"
terminal_setup $'personal@example.invalid\n' git
[[ $(git config user.email) == personal@example.invalid && ! -e "$HOME/.config/git/gitlab" ]] || fail 'optional GitLab email'
[[ $(git config user.name) == Existing && $(git config core.editor) == custom ]] || fail 'settings replaced'
[[ $(git config commit.gpgsign) == true ]] || fail 'verification settings disabled signing'

new_home xdg
xdg="$XDG_CONFIG_HOME/git/config"
git config --file "$xdg" core.editor custom
git config --file "$xdg" pull.rebase true
git config --file "$xdg" user.email default@example.invalid
terminal_setup $'Tester\nlab@example.invalid' git
git -C project remote add origin git@gitlab.com:group/project.git
[[ $(git -C project config user.email) == lab@example.invalid ]] || fail 'existing email masks GitLab'
git -C project remote remove origin
[[ $(git config user.email) == default@example.invalid ]] || fail 'lost existing email'
setup git
[[ $(git config core.editor) == custom && $(git config pull.rebase) == true ]] || fail 'overrode XDG preferences'
[[ $(git config --get-all merge.conflictStyle) == zdiff3 ]] || fail 'missing or repeated shared defaults'

new_home signing
git config --file "$XDG_CONFIG_HOME/git/config" user.signingkey custom.pub
setup git
[[ $(git config user.signingkey) == custom.pub ]] || fail 'overrode signing key'
if git config --get commit.gpgsign >/dev/null; then fail 'enabled signing with custom key'; fi

for key in gpg.openpgp.program tag.forceSignAnnotated push.gpgSign; do
  new_home "$key"
  git config --global "$key" true
  setup git
  grep -q skipped "$work/log" || fail "silent signing conflict with $key"
  if git config --get gpg.format >/dev/null; then fail "overrode signing for $key"; fi
done

new_home partial
git config --global include.path "$(cd "$repo" && pwd -P)/git/config"
git config --global user.name Existing
terminal_setup $'default@example.invalid\nlab@example.invalid' git
git -C project remote add origin git@gitlab.com:group/project.git
[[ $(git -C project config user.email) == lab@example.invalid ]] || fail 'wrong order after partial install'
git -C project remote remove origin
git config --global user.signingkey custom
setup git
grep -q skipped "$work/log" || fail 'existing include hid a signing conflict'

new_home included
git config --file "$HOME/identity" user.signingkey 12345678
git config --file "$HOME/identity" user.useConfigOnly false
git config --global include.path "$HOME/identity"
cp "$HOME/.gitconfig" "$work/custom.config"
setup git
cmp "$HOME/.gitconfig" "$work/custom.config"
[[ $(git config user.useConfigOnly) == false ]] || fail 'changed inherited useConfigOnly'
if git config --get gpg.format >/dev/null; then fail 'overrode default OpenPGP format'; fi

new_home conditional
git config --file "$HOME/work" user.signingkey 12345678
git config --file "$HOME/work" user.email work@example.invalid
git config --global 'includeIf.gitdir:**/project/.git.path' "$HOME/work"
[[ $(git -C project config user.signingkey) == 12345678 ]] || fail 'inactive signing fixture'
setup git
[[ $(git -C project config user.signingkey) == 12345678 ]] || fail 'overrode conditional signing key'
if git -C project config --get gpg.format >/dev/null; then fail 'overrode conditional OpenPGP format'; fi
grep -q 'skipped' "$work/log" || fail 'silent skip of conditional settings'
[[ $(git -C project config user.email) == work@example.invalid ]] || fail 'overrode work email'

new_home unrelated
ln -s "$work/first" "$HOME/.gitconfig"
if setup git 2>/dev/null; then fail 'accepted foreign link'; fi
[[ -L "$HOME/.gitconfig" ]] || fail 'replaced foreign link'

# SSH keys and personal hosts
new_home ssh
printf 'Host test-host\n    HostName example.invalid\n' > "$HOME/.ssh/config.local"
cp "$HOME/.ssh/config.local" "$work/hosts"
key="$HOME/.ssh/id_ed25519_git"
before=$(git hash-object "$key" "$key.pub")
public=$(cut -d' ' -f1,2 "$key.pub")
setup ssh
setup ssh
[[ $(git hash-object "$key" "$key.pub") == "$before" ]] || fail 'changed SSH keys'
cmp "$work/hosts" "$HOME/.ssh/config.local"
rm "$key.pub"
setup ssh
[[ $(cat "$key.pub") == "$public git" ]] || fail 'wrong regenerated key or comment'
rm "$key"
if setup ssh 2>/dev/null; then fail 'replaced orphaned public key'; fi
# OpenSSH resolves ~ from the system account even with a temporary HOME.
sed "s|~/.ssh/config.local|\"$HOME/.ssh/config.local\"|" "$HOME/.ssh/config" > "$work/ssh.conf"
ssh -G -F "$work/ssh.conf" -T test-host > "$work/host"
grep -qx 'hostname example.invalid' "$work/host" || fail 'local SSH host ignored'
for host in github.com gitlab.com; do
  ssh -G -F "$work/ssh.conf" -T "$host" > "$work/host"
  grep -qx 'user git' "$work/host" || fail 'wrong SSH user'
  grep -qx 'identityfile ~/.ssh/id_ed25519_git' "$work/host" || fail 'wrong SSH key'
done

new_home custom
ln -s "$work/old/ssh/config" "$HOME/.ssh/config"
if setup ssh 2>/dev/null; then fail 'replaced dangling SSH link'; fi
[[ -L "$HOME/.ssh/config" ]] || fail 'lost dangling SSH link'
rm "$HOME/.ssh/config"
cp "$work/hosts" "$HOME/.ssh/config"
if setup ssh 2>/dev/null; then fail 'replaced personal SSH configuration'; fi
cmp "$work/hosts" "$HOME/.ssh/config"
echo 'Git and SSH setup OK'
