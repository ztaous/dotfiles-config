#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
. "$root/scripts/lib/checks.sh"

workflow() { bash "$root/agents/skills/plan-change/scripts/workflow.sh" "$@"; }
preflight() { bash "$root/agents/skills/ship-change/scripts/preflight.sh" "$@"; }
check_push() { preflight fix/example "$approved" dev "$base" main FETCH_HEAD; }
fail() { echo "FAIL $1" >&2; exit 1; }
reject() {
  if "$@" >/dev/null 2>&1; then fail "unexpected success: $*"; fi
}

git init -q -b main "$work/repo"
cd "$work/repo"
git config user.name Test
git config user.email test@example.invalid
git commit -qm base --allow-empty
git branch dev
git switch --no-overwrite-ignore -qc fix/example dev
[[ $(git reflog show --format=%gs fix/example) == 'branch: Created from dev' ]] || fail 'lost parent'
exclude=$(git rev-parse --git-path info/exclude)
printf '\n/other' >> "$exclude"
cp "$exclude" "$work/before"
reject workflow prepare unexpected
cmp "$exclude" "$work/before"
echo /design_plans/ > .gitignore
echo feature > feature
git add .gitignore feature
git commit -qm 'add feature and ignore plans'
workflow prepare
git worktree add -q "$work/linked" dev
git -C "$work/linked" check-ignore -q design_plans/linked.md || fail 'plans visible on parent'
(cd "$work/linked" && workflow prepare)
[[ $(grep -cx '/design_plans/' "$exclude") == 1 ]] || fail 'duplicate exclude'
git check-ignore -q other
git check-ignore -q design_plans/archive/example.md
mkdir design_plans
echo private > design_plans/example.md
base=$(git rev-parse dev)
git fetch -q . refs/heads/dev
approved=$(git rev-parse HEAD)
output=$(check_push)
[[ "$output" == *"Refspec: $approved:refs/heads/fix/example" ]] || fail 'missing pinned refspec'
preflight check "$approved" "$base" >/dev/null
git config push.pushOption merge_request.create
reject check_push
git config --unset push.pushOption
for unsafe in +main 'fix/$USER' 'fix/`date`'; do
  git switch -qc "$unsafe"
  reject preflight "$unsafe" "$approved" dev "$base" main FETCH_HEAD
  git switch -q fix/example
done
reject preflight fix/example "$approved" dev "$base" fix/example FETCH_HEAD
reject preflight fix/example "$approved" fix/example "$base" main FETCH_HEAD
reject preflight fix/other "$approved" dev "$base" main FETCH_HEAD

git -C "$work/linked" commit --allow-empty -qm 'advance parent'
reject workflow guard dev "$base"
base=$(git rev-parse dev)
workflow guard dev "$base"
reject check_push
git fetch -q . refs/heads/dev
check_push >/dev/null

git replace --graft HEAD "$base"
reject check_push
git replace -d HEAD >/dev/null
echo "$approved $base" > .git/info/grafts
reject preflight check "$approved" "$base"
rm .git/info/grafts

git -C "$work/linked" switch -qc conflict
echo other > "$work/linked/feature"
git -C "$work/linked" add feature
git -C "$work/linked" commit -qm conflict
reject preflight check "$approved" "$(git rev-parse conflict)"

git commit -qm 'change after approval' --allow-empty
reject check_push
approved=$(git rev-parse HEAD)
check_push >/dev/null
git add -f design_plans/example.md
reject workflow prepare
git commit -qm 'private plan'
git rm -q design_plans/example.md
git commit -qm 'remove plan'
approved=$(git rev-parse HEAD)
reject check_push
reject preflight check "$approved" "$base"

mkdir -p design_plans
echo private > design_plans/example.md
reject git switch --no-overwrite-ignore -q --detach HEAD^
grep -qx private design_plans/example.md || fail 'lost private plan'
mkdir -p "$work/linked/design_plans"
echo shared > "$work/linked/design_plans/example.md"
git -C "$work/linked" add -f design_plans/example.md
git -C "$work/linked" commit -qm 'tracked plan on divergent parent'
reject workflow guard conflict "$(git rev-parse conflict)"
(
  cd "$work/linked"
  git mv design_plans renamed
  git mv renamed Design_Plans
  git commit -qm 'different case on parent'
  reject workflow prepare
  echo more >> Design_Plans/example.md
  git commit -qam 'edit mixed-case plan'
  reject preflight check "$(git rev-parse HEAD)" "$(git rev-parse HEAD^)"
)
reject workflow guard conflict "$(git rev-parse conflict)"
workflow guard dev "$base"
mv design_plans private
ln -s "$work" design_plans
reject workflow prepare
echo 'Private plans, branch and publication checks OK'
