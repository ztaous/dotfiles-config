#!/usr/bin/env bash
set -euo pipefail

fail() { echo "$*" >&2; exit 1; }
if [[ $# == 3 && $1 == check ]]; then
  candidate=$2 tip=$3
elif [[ $# == 6 ]]; then
  branch=$1 candidate=$2 target=$3 tip=$4 default=$5 fetched=$6
else
  fail 'Usage: preflight.sh check candidate target-tip | branch candidate target target-tip default fetched-ref'
fi
replacements=$(git replace -l)
[[ -z "$replacements" && ! -s $(git rev-parse --git-path info/grafts) ]] ||
  fail 'Local replacements or grafts change the visible history'
export GIT_NO_REPLACE_OBJECTS=1
[[ $(git rev-parse --verify HEAD) == "$candidate" ]] || fail 'Candidate changed'
[[ $(git rev-parse --verify --end-of-options "$tip^{commit}") == "$tip" ]] || fail 'Missing target commit'
base=$(git merge-base "$tip" "$candidate")
[[ $(git rev-parse "$base^{tree}") != "$(git rev-parse "$candidate^{tree}")" ]] || fail 'Empty change'
history=$(git rev-list --full-history -1 "$tip..$candidate" -- ':(top,icase)design_plans')
[[ -z "$history" ]] || fail 'Outgoing history touches private plans'
git merge-tree --write-tree "$tip" "$candidate" >/dev/null || fail 'Cannot merge cleanly with target'
printf 'Comparison: %s..%s\n' "$base" "$candidate"
[[ $# == 6 ]] || exit 0
for name in "$branch" "$target" "$default"; do
  [[ "$name" != [-+]* && "$name" != HEAD ]] && git check-ref-format "refs/heads/$name" ||
    fail 'Missing or invalid branch name'
done
[[ "$branch" =~ ^[a-zA-Z0-9_./-]+$ ]] || fail 'Unsupported source branch for automated publication'
if git config --get-all push.pushOption >/dev/null; then
  fail 'Configured push options can trigger unapproved host actions'
elif [[ $? != 1 ]]; then
  fail 'Cannot check push options'
fi
[[ "$branch" != "$default" && "$branch" != "$target" ]] || fail 'Protected or identical branch'
[[ $(git symbolic-ref -q HEAD) == "refs/heads/$branch" ]] || fail 'Source branch changed'
[[ -n "$tip" && $(git rev-parse --verify --end-of-options "$fetched^{commit}") == "$tip" ]] ||
  fail 'Target changed or missing'
printf 'Refspec: %s:refs/heads/%s\n' "$candidate" "$branch"
