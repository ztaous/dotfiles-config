#!/usr/bin/env bash
set -euo pipefail

root=${1:-"$(cd "$(dirname "$0")/../.." && pwd)/agents"}
fail() {
  echo "FAIL ${1#"$root"/}: $2"
  exit 1
}

frontmatter() {
  awk 'NR == 1 && $0 != "---" { exit } NR > 1 && $0 == "---" { exit } NR > 1 { print }' "$1"
}

check_commands() {
  if grep -nE '(^|[^[:alnum:]_./-])(/(spec|plan|build|test|review|ship)|[/$](draft-spec|plan-change|build-change|test-change|review-change|ship-change))([^[:alnum:]_-]|$)' "$1" >/dev/null; then
    fail "$1" "names a harness command; name the skill instead"
  fi
}

check_links() {
  local file=$1 dir link
  dir=$(dirname "$file")
  while IFS= read -r link; do
    link=${link%%#*}
    [ -n "$link" ] || continue
    [ -e "$dir/$link" ] || fail "$file" "broken link $link"
  done < <(grep -oE '\]\([^)]+\)' "$file" | sed -E 's/^\]\((.*)\)$/\1/' | grep -vE '^(https?:|mailto:|#)' || true)
}

check_command() {
  local skill=$2 agent=$3 command="$root/opencode/commands/$1.md"
  [ -f "$command" ] || fail "$command" "missing command"
  grep -qx "agent: $agent" "$command" || fail "$command" "expected agent $agent"
  grep -qx 'subagent: false' "$command" || fail "$command" "must stay in the current session"
  grep -Fq "\`$skill\`" "$command" || fail "$command" "expected $skill"
  grep -Fxq '$ARGUMENTS' "$command" || fail "$command" "missing arguments"
  [ -f "$root/skills/$skill/SKILL.md" ] || fail "$command" "missing skill $skill"
}

check_command spec draft-spec plan
check_command plan plan-change build
check_command build build-change build
check_command test test-change build
check_command review review-change plan
check_command ship ship-change build
frontmatter "$root/skills/ship-change/SKILL.md" | grep -qx 'disable-model-invocation: true' ||
  fail "$root/skills/ship-change/SKILL.md" "publication must be explicit"
grep -qx '  allow_implicit_invocation: false' "$root/skills/ship-change/agents/openai.yaml" ||
  fail "$root/skills/ship-change/agents/openai.yaml" "publication must be explicit"
check_links "$root/README.md"
check_links "$root/WORKFLOW.md"

skills=("$root"/skills/*/SKILL.md)
[ "${#skills[@]}" -eq 6 ] || fail "$root" "expected six workflow skills"
for file in "${skills[@]}"; do
  dir=$(dirname "$file")
  name=${dir##*/}
  meta=$(frontmatter "$file")
  description=$(sed -n 's/^description: *//p' <<< "$meta")
  [[ "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ && ${#name} -le 64 ]] || fail "$file" "invalid skill ID"
  [ "$(grep -c '^---$' "$file")" -ge 2 ] || fail "$file" "unclosed metadata"
  [ "$(sed -n 's/^name: *//p' <<< "$meta")" = "$name" ] || fail "$file" "name must match directory $name"
  (( ${#description} > 0 && ${#description} <= 1024 )) || fail "$file" "invalid description length"
done

[ -f "$root/AGENTS.md" ] || fail "$root/AGENTS.md" "missing"
while IFS= read -r doc; do
  check_commands "$doc"
  check_links "$doc"
done < <(find "$root/skills" "$root/AGENTS.md" -name '*.md')
echo "Skills and command bindings OK"
