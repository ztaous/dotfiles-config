#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
. "$root/scripts/lib/checks.sh"
fail() { echo "FAIL $1" >&2; exit 1; }

new_home() {
  local tool
  export HOME="$work/$1"
  export XDG_CONFIG_HOME="$HOME/.config"
  opencode="$HOME/.config/opencode/opencode.jsonc"
  opencode_local="$HOME/.config/opencode/opencode.json"
  claude="$HOME/.claude/settings.json"
  mkdir -p "$HOME/.local/bin" "$HOME/.config/opencode" "$HOME/.claude"
  for tool in opencode claude codex; do
    printf '#!/bin/sh\nexit 0\n' > "$HOME/.local/bin/$tool"
    chmod +x "$HOME/.local/bin/$tool"
  done
}

setup() {
  PATH="$HOME/.local/bin:$PATH" bash "$root/run.sh" "$@" </dev/null > "$work/log" 2>&1 || {
    cat "$work/log" >&2
    return 1
  }
}

expect_conflict() {
  if setup agents 2>/dev/null; then fail "overwrote $1"; fi
  grep -Fq "$1" "$work/log" || fail "missing conflict path $1"
}

# OpenCode uses whole-value wildcards, optional trailing " *" and the last match.
opencode_effect() {
  jq -r --arg resource "$1" --arg action "${2:-shell}" --arg home "$HOME" '
    def pattern: gsub("(?<c>[.+^${}()|\\[\\]\\\\])"; "\\" + .c) | gsub("\\*"; ".*") | gsub("\\?"; ".")
      | if endswith(" .*") then .[:-3] + "( .*)?" else . end | "^" + . + "$";
    [.permissions[] | select(.action == $action) | select(.resource | sub("^~/"; $home + "/") | pattern as $p | $resource | test($p)) | .effect]
    | last // "default"' "$opencode"
}

# Claude Code makes a trailing " *" optional only as the sole wildcard.
claude_effect() {
  jq -r --arg command "$1" '
    def pattern: (split("*") | length) as $parts | gsub("(?<c>[.+^${}()|?\\[\\]\\\\])"; "\\" + .c) | gsub("\\*"; ".*")
      | if $parts == 2 and endswith(" .*") then .[:-3] + "( .*)?" else . end | "^" + . + "$";
    .permissions as $rules
    | [("deny", "ask", "allow") as $effect | $rules[$effect][] | select(startswith("Bash(")) | .[5:-1]
      | select(pattern as $p | $command | test($p)) | $effect]
    | first // "default"' "$claude"
}

codex_effect() {
  local -a words
  read -ra words <<< "$1"
  CODEX_HOME="$work/codex" codex execpolicy check --rules "$HOME/.codex/rules/dotfiles.rules" -- "${words[@]}" \
    </dev/null | jq -r '.decision // "default" | if . == "prompt" then "ask" elif . == "forbidden" then "deny" else . end'
}

check() {
  local client got
  for client in ${3:-$clients}; do
    got=$("${client}_effect" "$2" "${4:-shell}")
    [[ "$got" == "$1" ]] || fail "$client: $2 gave $got, expected $1"
  done
}

new_home fresh
setup agents
for skill in "$root"/agents/skills/*; do
  for dir in .agents/skills .claude/skills; do
    [ "$HOME/$dir/${skill##*/}" -ef "$skill" ] || fail "missing $dir/${skill##*/}"
  done
done
for file in "$root"/agents/opencode/commands/*.md; do
  [ "$HOME/.config/opencode/commands/${file##*/}" -ef "$file" ] || fail "missing ${file##*/}"
done
for reviewer in reviewer second-reviewer; do
  [ "$HOME/.config/opencode/agents/$reviewer.md" -ef "$root/agents/opencode/agents/reviewer.md" ] ||
    fail "missing $reviewer"
done
[[ -f "$opencode_local" && ! -L "$opencode_local" ]] || fail 'missing local OpenCode settings'
[[ "$HOME/.codex/rules/dotfiles.rules" -ef "$root/agents/codex/rules/dotfiles.rules" ]] || fail 'missing Codex rules'

push='git push --no-follow-tags --recurse-submodules=no origin'
commit=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
clients="opencode claude"
if command -v codex >/dev/null; then
  mkdir "$work/codex"
  clients+=" codex"
  check ask "$push $commit:refs/heads/main" codex
else
  echo 'Skipped Codex rules: codex is not installed'
fi
check default 'git status'
check allow 'gh pr view 1'
check allow 'glab mr note list 1'
check allow 'gh repo view a/b --json defaultBranchRef'
check allow 'glab repo view a/b -F json'
check ask 'gh api graphql -f query=read'
check ask 'gh issue edit 1 -F body'
check ask 'glab issue update 1 --description-file body'
check ask 'gh pr create --draft -t x'
check ask 'glab mr new -t x'
check ask 'glab mr comment 1 -m x'
check ask 'gh pr ready 1'
check ask 'ssh host uname'
check ask 'scp a host:b'
check ask 'git push origin feat/x'
check ask "$push $commit:refs/heads/fix/example"
check deny 'git push origin main'
check deny "$push trunk"
check deny 'git push --force origin feat/x'
check deny 'git push --follow-tags'
check deny 'git tag v1'
check deny 'git commit --no-verify -m x'
check deny 'gh pr merge 1'
check deny 'glab mr accept 1'
check deny 'gh release new v1'
check deny 'glab project delete x'
check deny 'timeout 9 ssh host uname'

clients="opencode claude"
check ask 'git push'
check ask 'git push -u origin fix/x --dry-run'
check ask "$push \"$commit:refs/heads/fix/example\""
check deny "$push $commit:refs/heads/main"
check deny "$push \"$commit:refs/heads/main\""
check deny "$push '$commit:refs/heads/master'"
check deny "$push \"$commit:refs/heads/trunk\""
check deny 'git push origin HEAD:trunk'
check deny 'git push origin HEAD:refs/tags/v1'
check deny 'git push origin fix/x --force'
check deny 'git push origin +fix/x'
check deny 'git push origin :fix/x'
check deny 'git -C . tag v1'
check ask 'git -C . push --force origin main' opencode
check deny "ssh host 'git -C x push origin main'" opencode
check allow 'gh api repos/a/b' opencode
check ask "gh api repos/a/b '-XDELETE'" opencode
check ask '/srv/other/*' opencode external_directory
check allow '/tmp/opencode/x/*' opencode external_directory
check allow "$HOME/.agents/skills/build-change/*" opencode external_directory

new_home existing
echo '{"model":"kept"}' > "$opencode_local"
cp "$opencode_local" "$work/opencode.json"
echo '{"model":"kept","permissions":{"defaultMode":"plan","allow":["Bash(old *)"]}}' > "$claude"
cp "$claude" "$work/claude.json"
ln "$claude" "$work/original"
skill="$HOME/.claude/skills/build-change"
mkdir -p "$HOME/.config/nvim" "$skill"
echo personal > "$skill/SKILL.md"
echo custom > "$HOME/.config/nvim/personal"
ln -s missing "$HOME/.bashrc"
echo '{}' > "$opencode"
expect_conflict "$claude"
cmp "$claude" "$work/claude.json"
if PATH="$HOME/.local/bin:$PATH" terminal_setup n bash nvim agents; then fail 'ignored refusal'; fi
[[ ! -e "$HOME/.bash_profile" && ! -L "$opencode" ]] || fail 'changed files on refusal'
grep -qx personal "$skill/SKILL.md" || fail 'lost custom skill'
grep -qx custom "$HOME/.config/nvim/personal" || fail 'lost Neovim config'
[[ $(readlink "$HOME/.bashrc") == missing ]] || fail 'lost unrelated symlink'
cmp "$claude" "$work/claude.json"
PATH="$HOME/.local/bin:$PATH" terminal_setup y bash nvim agents
[[ $(grep -c 'y/N' "$work/log") == 1 ]] || fail 'expected a single prompt'
for path in "$HOME/.bashrc" "$HOME/.config/nvim" "$skill" "$opencode" "$claude"; do
  grep -Fq "$path" "$work/log" || fail "not listed: $path"
done
[[ "$HOME/.bashrc" -ef "$root/bash/bashrc" && "$HOME/.config/nvim" -ef "$root/nvim" ]] || fail 'wrong replacement'
[[ "$skill" -ef "$root/agents/skills/build-change" ]] || fail 'wrong skill'
[[ "$opencode" -ef "$root/agents/opencode/permissions.json" ]] || fail 'wrong OpenCode settings'
cmp "$work/opencode.json" "$opencode_local"
cmp "$work/claude.json" "$work/original"
jq -e --slurpfile source "$root/agents/claude/permissions.json" '
  .model == "kept" and .permissions == $source[0].permissions + {defaultMode: "plan"}' "$claude" >/dev/null
cp "$claude" "$work/claude.json"
ln -s "$root/agents/skills/removed" "$HOME/.agents/skills/removed"
ln -s missing "$HOME/.agents/skills/other"
setup agents
cmp "$claude" "$work/claude.json"
[[ ! -L "$HOME/.agents/skills/removed" && -L "$HOME/.agents/skills/other" ]] || fail 'stale link ownership'

new_home links
for path in "$opencode_local" "$claude"; do
  ln -s missing "$path"
  expect_conflict "$path"
  [[ -L "$path" && ! -e "$path" ]] || fail "wrote through $path"
  rm "$path"
done
ln -s "$work" "$HOME/.agents"
expect_conflict "$HOME/.agents"
[[ ! -e "$work/skills" ]] || fail 'installed through a redirected directory'

new_home refresh
unset GIT_CONFIG_GLOBAL
cp -R "$root"/{run.sh,.editorconfig,.clang-format,agents,bash,nvim,scripts,ssh,tmux} "$HOME/.config/"
mkdir "$HOME/.config/git" "$HOME/.ssh"
cp "$root/git/shared" "$HOME/.config/git/"
root="$HOME/.config"
ssh-keygen -q -t ed25519 -N '' -C test -f "$HOME/.ssh/id_ed25519_git"
setup refresh
[[ ! -e "$root/git/config" && ! -e "$root/git/gitlab" ]] || fail 'personal Git settings in checkout'
grep -q 'Git defaults skipped' "$work/log" || fail 'silent Git checkout overlap'
[[ -L "$HOME/.bashrc" && ! -e "$opencode" ]] || fail 'refresh activated optional agents'
[[ -f "$root/nvim/init.lua" && ! -L "$root/nvim" ]] || fail 'refresh replaced its own source'
setup agents
rm "$HOME/.config/opencode/commands/build.md" "$HOME/.bashrc"
setup refresh
[[ -L "$HOME/.config/opencode/commands/build.md" && -L "$HOME/.bashrc" ]] || fail 'refresh missed links'
new_home incomplete
mkdir "$HOME/.ssh"
ssh-keygen -q -t ed25519 -N '' -C test -f "$HOME/.ssh/id_ed25519_git"
terminal_setup $'Unused\nunused@example.invalid\n' refresh
[[ -f "$HOME/.config/git/config" ]] || fail 'refresh missed Git setup'
if git config --global --get user.email >/dev/null; then fail 'refresh prompted for identity'; fi
echo 'Permissions and setup OK'
