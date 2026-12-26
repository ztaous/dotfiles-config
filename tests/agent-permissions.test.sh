#!/usr/bin/env bash
set -euo pipefail

. "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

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
  jq -r --arg resource "$1" --arg action "${2:-shell}" --arg home "$HOME" \
    --arg temp "$(<"$HOME/.config/opencode/dotfiles-temp")" \
    --arg skills "$(<"$HOME/.config/opencode/dotfiles-skills")" '
    def pattern:
      if . == "{file:~/.config/opencode/dotfiles-temp}" then $temp
      elif . == "{file:~/.config/opencode/dotfiles-skills}" then $skills else . end
      | gsub("(?<c>[.+^${}()|\\[\\]\\\\])"; "\\" + .c) | gsub("\\*"; ".*") | gsub("\\?"; ".")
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

# Client permissions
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

commit=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
other_clients=claude
if command -v codex >/dev/null; then
  mkdir "$work/codex"
  other_clients+=" codex"
else
  echo 'Skipped Codex rules: codex is not installed'
fi
clients="opencode $other_clients"
check default 'git status'
check allow 'agent-host-read github.com/a/b identity'
check allow 'agent-host-read github.com/a/b issues'
check allow 'agent-host-read github.com/a/b labels'
check allow 'agent-host-read github.com/a/b milestones'
check allow 'agent-host-read github.com/a/b threads 42'
check allow 'agent-host-read gitlab.com/a/group/b labels'
check allow 'gh label list -R github.com/a/b --json name'
check allow 'gh issue list -R github.com/a/b --state all --json number,title'
check allow 'gh pr list -R github.com/a/b --head fix/example --state all'
check allow 'gh pr checks 42 -R github.com/a/b --json name,state'
check allow 'gh run view 123 -R github.com/a/b --log-failed'
check allow 'glab label list -R gitlab.com/a/b'
check allow 'gh pr view 1'
check allow 'glab mr note list 1'
check allow 'gh repo view a/b --json defaultBranchRef'
check allow 'glab repo view a/b -F json'

# GitHub command discovery and repository reads
check allow 'gh help'
check allow 'gh help commands'
check allow 'gh help api'
check allow 'gh help pr merge'
check allow 'gh help release create'
check allow 'gh --version'
check allow 'gh ruleset check --help'
check allow 'gh ruleset check main -R github.com/a/b'
check allow 'gh workflow list -R github.com/a/b --all'
check allow 'gh workflow view --help'
check allow 'gh workflow view ci.yml -R github.com/a/b --yaml'
check allow 'gh release list -R github.com/a/b'
check allow 'gh release view v1 -R github.com/a/b'
for command in 'gh ruleset list' 'gh ruleset view'; do
  check allow "$command --help" 'opencode claude'
  check ask "$command --org example" opencode
  check default "$command --org example" "$other_clients"
  check ask "$command --help --org example" opencode
  check default "$command --help --org example" "$other_clients"
done
check allow 'gh api --help' opencode
check ask 'gh api --help' "$other_clients"
check ask 'gh api --help repos/a/b -X DELETE'
check ask 'gh workflow run ci.yml' opencode
check default 'gh workflow run ci.yml' "$other_clients"
check deny 'gh release create v1'

# General API calls and public actions
check ask 'gh api graphql -f query=read'
check ask 'gh api graphql -f query=mutation'
check ask 'gh api repos/a/b'
check ask "gh api repos/a/b '-XDELETE'"
check ask 'gh api --hostname github.com repos/a/b/issues -f title=test'
check ask 'gh label create maintenance'
check ask 'glab label create maintenance'
check ask 'gh issue edit 1 -F body'
check ask 'glab issue update 1 --description-file body'
check ask 'gh pr create --draft -t x'
check ask 'glab mr new -t x'
check ask 'glab mr comment 1 -m x'
check ask 'gh pr ready 1'
check ask 'ssh host uname'
check ask 'scp a host:b'
check allow "agent-push check $commit $commit"
check allow 'agent-push check origin'
check deny 'git -C . push'
check deny 'git -C . push --force origin main'
check deny 'git -C . tag v1'
check deny 'git push origin feat/x'
check deny 'git push origin main'
check deny 'git push --no-follow-tags --recurse-submodules=no origin HEAD:refs/heads/main'
check deny 'git push origin --delete dev'
check deny 'git push --force origin feat/x'
check deny 'git push --follow-tags'
check deny 'git tag v1'
check deny 'git commit --no-verify -m x'
check deny 'gh pr merge 1'
check deny 'glab mr accept 1'
check deny 'gh pr merge 1 --admin'
check deny 'glab mr merge 1 --skip-ci'
for mode in feature merge advance cleanup; do
  check ask "agent-push $mode origin git@github.com:a/b.git main $commit dev $commit"
done
check deny 'gh pr close 1'
check deny 'glab issue close 1'
check deny 'git push --delete origin dev'
check deny 'gh release new v1'
check deny 'glab project delete x'
check deny 'timeout 9 ssh host uname'

clients="opencode claude"
check allow 'gh auth status --hostname github.com'
check allow 'glab auth status --hostname gitlab.com'
check allow 'gh api user --jq .login' opencode
check allow 'gh api --hostname github.com user --jq .login' opencode
check ask 'gh api --hostname github.com user --jq .login -X PATCH' opencode
check ask 'gh api user --jq .login --method POST'
check ask 'gh auth status --hostname github.com --show-token' opencode
check deny 'git push'
check deny "ssh host 'git -C x push origin main'" opencode
check ask '/srv/other/*' opencode external_directory
temp_root=$(cd "${TMPDIR:-${TMP:-${TEMP:-/tmp}}}" && pwd -P)
check allow "$temp_root/opencode/*" opencode external_directory
check allow "$temp_root/opencode/worktree/agents/skills/*" opencode external_directory
check ask "$temp_root/opencode-other/*" opencode external_directory
check ask "$temp_root/*" opencode external_directory
check allow "$HOME/.agents/skills/build-change/*" opencode external_directory
check ask "$HOME/.agents/skills/build-change/SKILL.md" opencode edit
check allow "$root/agents/skills/build-change/references/*" opencode external_directory
check ask "$root/agents/skills/build-change/SKILL.md" opencode edit

# Git host helpers
for tool in agent-host-read agent-push; do
  [[ "$HOME/.local/bin/$tool" -ef "$root/agents/skills/ship-change/scripts/$tool" ]] || fail "missing $tool"
done
(
  export PATH="$HOME/.local/bin:$PATH"
  cat > "$HOME/.local/bin/gh" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$@" > "$HOME/call"
if grep -Fq 'node(id:' "$HOME/call"; then
  echo '{"data":{"node":{"repository":{"nameWithOwner":"a/b"},"comments":{"nodes":[]}}}}'
else
  echo '{"username":"tester"}'
fi
STUB
  chmod +x "$HOME/.local/bin/gh"
  ln -s gh "$HOME/.local/bin/glab"
  expect_read() {
    local expected=$1
    shift
    agent-host-read "$@" >/dev/null
    grep -Fxq -- "$expected" "$HOME/call" || fail "wrong request: $*"
    grep -Fxq -- --hostname "$HOME/call"
    grep -Fxq -- "${1%%/*}" "$HOME/call"
    case "$2" in
      threads|comments)
        grep -Fxq graphql "$HOME/call"
        grep -q '^[[:space:]]*query(' "$HOME/call"
        if grep -q mutation "$HOME/call"; then fail 'unexpected mutation'; fi ;;
      *) grep -Fxq GET "$HOME/call" ;;
    esac
    [[ "$2" == identity ]] || grep -Fxq -- --paginate "$HOME/call"
  }
  reject_read() {
    rm -f "$HOME/call"
    if agent-host-read "$@" >/dev/null 2>&1 || [[ -e "$HOME/call" ]]; then fail "unsafe read: $*"; fi
  }
  repo=github.com/a/b
  expect_read .login "$repo" identity
  expect_read 'repos/a/b/issues?per_page=100&state=all' "$repo" issues
  expect_read 'repos/a/b/labels?per_page=100' "$repo" labels
  expect_read 'repos/a/b/milestones?per_page=100&state=all' "$repo" milestones
  expect_read 'pr=42' "$repo" threads 42
  expect_read 'id=PRRT_a-b' "$repo" comments PRRT_a-b
  expect_read 'repos/a/b/branches/fix%2Fexample' "$repo" branch fix/example
  expect_read 'repos/a/b/rules/branches/main' "$repo" rules main
  expect_read "repos/a/b/commits/$commit/check-runs?per_page=100" "$repo" checks "$commit"
  expect_read "repos/a/b/commits/$commit/statuses?per_page=100" "$repo" statuses "$commit"
  if agent-host-read github.com/a/other comments PRRT_a-b > "$HOME/output" 2>/dev/null ||
     [[ -s "$HOME/output" ]] || grep -q 'comments(' "$HOME/call"; then
    fail 'read another project’s thread'
  fi
  expect_read 'repos/a/.github/labels?per_page=100' github.com/a/.github labels
  expect_read 'projects/a%2Fg%2Fb/milestones?per_page=100' gitlab.com/a/g/b milestones
  [[ $(agent-host-read gitlab.com/a/b identity) == tester ]] || fail 'GitLab identity'
  reject_read "$repo" issues -XDELETE
  reject_read "$repo" rules 'main/../other'
  reject_read "$repo" branch 'main?ref=other'
  reject_read "$repo" checks HEAD
  reject_read "$repo" threads @file
  reject_read "$repo" comments 'id -f'
  reject_read "$repo" graphql mutation
  reject_read "$repo" '../issues'
  reject_read github.com/a/.. labels
  reject_read gitlab.com/a/./b labels
  reject_read github.com.example/a/b labels
  reject_read gitlab.com/a/b threads 42
)

# Local settings and conflicts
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
[[ $(readlink "$opencode") == "$root/agents/opencode/opencode.jsonc" ]] || fail 'wrong OpenCode settings'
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
for path in "$opencode_local" "$claude" "$HOME/.config/opencode"/dotfiles-{temp,skills}; do
  ln -s missing "$path"
  expect_conflict "$path"
  [[ -L "$path" && ! -e "$path" ]] || fail "wrote through $path"
  rm "$path"
done
echo personal > "$HOME/.config/opencode/dotfiles-temp"
expect_conflict "$HOME/.config/opencode/dotfiles-temp"
grep -qx personal "$HOME/.config/opencode/dotfiles-temp" || fail 'lost personal file'
echo '/other/*' > "$HOME/.config/opencode/dotfiles-temp"
expect_conflict "$HOME/.config/opencode/dotfiles-temp"
rm "$HOME/.config/opencode/dotfiles-temp"
ln -s "$work" "$HOME/.agents"
expect_conflict "$HOME/.agents"
[[ ! -e "$work/skills" ]] || fail 'installed through a redirected directory'

# Refresh and relocation
new_home refresh
unset GIT_CONFIG_GLOBAL
cd "$work"
XDG_CONFIG_HOME="$HOME/custom" expect_conflict XDG_CONFIG_HOME
[[ ! -e "$opencode_local" ]] || fail 'wrote inactive client settings'
(
  cp -R "$root"/{run.sh,agents,scripts} "$HOME/.config/"
  root="$HOME/.config"
  expect_conflict 'inside the checkout'
  [[ ! -e "$opencode_local" ]] || fail 'personal settings in checkout'
)
mkdir -p "$HOME/.ssh" "$work/checkout/git"
cp -R "$root"/{run.sh,.editorconfig,.clang-format,agents,bash,nvim,scripts,ssh,tmux} "$work/checkout/"
cp "$root"/git/{config,gitlab} "$work/checkout/git/"
root=$(cd "$work/checkout" && pwd -P)
ssh-keygen -q -t ed25519 -N '' -C test -f "$HOME/.ssh/id_ed25519_git"
setup refresh
[[ -L "$HOME/.bashrc" && ! -L "$opencode" ]] || fail 'refresh activated optional agents'

ln -s "$root/agents/opencode/opencode.jsonc" "$opencode"
setup refresh
[[ -L "$HOME/.config/opencode/AGENTS.md" ]] || fail 'missed installation with only the OpenCode link'

setup agents
rm "$HOME"/{.config/opencode/AGENTS.md,.claude/CLAUDE.md,.codex/AGENTS.md,.local/bin/agent-push}
rm "$HOME/.config/opencode/commands/build.md" "$HOME/.bashrc"
mkdir "$work/custom temp"
ln -s "$work/custom temp" "$work/alias"
custom_temp=$(cd "$work/custom temp" && pwd -P)
TMPDIR="$work/alias/" setup refresh
check allow "$custom_temp/opencode/test/*" opencode external_directory
check ask "$temp_root/opencode/*" opencode external_directory
check ask "$root/agents/opencode/*" opencode external_directory
ln -s "$HOME" "$work/custom temp/opencode"
TMPDIR="$work/alias/" setup refresh
check ask "$custom_temp/opencode/test/*" opencode external_directory
[[ -L "$HOME/.config/opencode/commands/build.md" && -L "$HOME/.bashrc" ]] || fail 'refresh missed links'
[[ -x "$HOME/.local/bin/agent-push" && -L "$HOME/.config/opencode/AGENTS.md" ]] || fail 'partial install skipped'

old=$root
root="$old moved"
mv "$old" "$root"
setup refresh
setup refresh
[[ $(readlink "$opencode") == "$root/agents/opencode/opencode.jsonc" ]] || fail 'missed moved permissions'
[[ "$HOME/.local/bin/agent-push" -ef "$root/agents/skills/ship-change/scripts/agent-push" ]] || fail 'missed moved helper'
check allow "$root/agents/skills/build-change/SKILL.md" opencode external_directory
check ask "$old/agents/skills/build-change/SKILL.md" opencode external_directory

echo 'Permissions and setup OK'
