#!/usr/bin/env bash
set -euo pipefail

. "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

workflow() { bash "$root/agents/skills/plan-change/scripts/workflow.sh" "$@"; }
push() { "$root/agents/skills/ship-change/scripts/agent-push" "$@"; }
feature() { push feature test "$host" dev "$base" fix/example "$approved" "$@"; }
reject() {
  if "$@" >/dev/null 2>&1; then fail "unexpected success: $*"; fi
}

# Private plans across worktrees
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

# Publication and integration
base=$(git rev-parse dev)
approved=$(git rev-parse HEAD)
push check "$approved" "$base" >/dev/null
reject push check "$approved" "$base" extra
host="$work/host.git"
git clone -q --bare . "$host"
git --git-dir="$host" symbolic-ref HEAD refs/heads/main
git --git-dir="$host" update-ref -d refs/heads/fix/example
git remote add test "$host"
(
  git clone -q --bare --single-branch -b main . "$work/personal.git"
  git clone -q "$work/personal.git" "$work/personal"
  cd "$work/personal"
  git config user.name Test
  git config user.email test@example.invalid
  git fetch -q "$work/repo" refs/heads/fix/example
  git merge -q --ff-only "$approved"
  direct=(advance origin "$work/personal.git" main "$base" "$approved")
  git switch -qc other
  reject push "${direct[@]}"
  git switch -q main
  echo pending > pending
  reject push "${direct[@]}"
  rm pending
  reject push advance origin "$work/personal.git" dev "$base" "$approved"
  push "${direct[@]}"
  [[ $(git rev-parse origin/main) == "$approved" ]]
  [[ $(git ls-remote --heads origin) == "$approved"$'\trefs/heads/main' ]]
  reject push "${direct[@]}"
  mkdir design_plans
  echo private > design_plans/example.md
  git add -f design_plans/example.md
  git commit -qm 'private plan'
  reject push advance origin "$work/personal.git" main "$approved" "$(git rev-parse HEAD)"
  git switch -qc alternative "$base"
  git merge -q --squash "$approved"
  git commit -qm 'same change'
  reject push check "$(git rev-parse HEAD)" "$approved"
)
git remote add upstream https://user:secret@example.invalid/a/b
if push check upstream >"$work/url" 2>&1 || grep -q secret "$work/url"; then fail 'unsafe remote URL'; fi
git remote set-url upstream git@example.invalid:a/b.git
[[ $(push check upstream) == git@example.invalid:a/b.git ]] || fail 'SSH remote'
git remote set-url upstream https://example.invalid/a/b
git config http.https://example.invalid/.followRedirects true
reject push check upstream
git config --unset http.https://example.invalid/.followRedirects
for unsafe in +main 'fix/$USER' 'fix/`date`' trunk; do
  git switch -qc "$unsafe"
  reject push feature test "$host" dev "$base" "$unsafe" "$approved" absent
  git switch -q fix/example
done
reject push feature test "$host" dev "$base" fix/other "$approved" absent
reject feature "$base"
feature absent
[[ -z $(git rev-list HEAD --not --remotes) ]] || fail 'published commits still appear unpushed'
reject feature absent
reject feature "$approved"
(
  advance=(advance test "$host" main "$base" fix/example "$approved")
  reject push cleanup test "$host" main "$base" fix/example "$approved"
  reject push cleanup test "$host" dev "$base" main "$base"
  reject push cleanup test "$host" main "$base" main "$base"
  reject push advance test wrong main "$base" fix/example "$approved"
  reject push advance test "$host" main "$base" fix/example HEAD
  reject push advance test "$host" main "$base" '+fix/example' "$approved"
  git config remote.test.mirror true
  reject push "${advance[@]}"
  git config --unset remote.test.mirror
  git config push.pushOption ci.skip
  reject push "${advance[@]}"
  git config --unset push.pushOption
  git remote set-url --add --push test "$host"
  git remote set-url --add --push test "$work/other"
  reject push "${advance[@]}"
  git config --unset-all remote.test.pushurl
  echo unfinished > pending
  reject push "${advance[@]}"
  rm pending
  [[ $(git --git-dir="$host" rev-parse main) == "$base" ]] || fail 'unexpected target change'
  git branch "$approved" "$(git commit-tree "$base^{tree}" -m unrelated)"
  push "${advance[@]}" 2>"$work/collision.log" || { cat "$work/collision.log" >&2; fail 'ambiguous push'; }
  git update-ref -d "refs/heads/$approved"
  reject push "${advance[@]}"
  [[ $(git --git-dir="$host" rev-parse main) == "$approved" ]] || fail 'missing fast-forward'
  [[ $(git rev-parse refs/remotes/test/main) == "$approved" ]] || fail 'stale tracking branch'
  reject push advance test "$host" main "$approved" dev "$base"
  cleanup=(cleanup test "$host" main "$approved" fix/example "$approved")
  git --git-dir="$host" update-ref refs/heads/fix/example "$base"
  reject push "${cleanup[@]}"
  git --git-dir="$host" update-ref refs/heads/fix/example "$approved"
  push "${cleanup[@]}"
  reject push "${cleanup[@]}"
  reject git --git-dir="$host" rev-parse --verify refs/heads/fix/example
  reject git rev-parse --verify refs/remotes/test/fix/example
  [[ $(git --git-dir="$host" rev-parse main) == "$approved" ]] || fail 'default changed during cleanup'
  git switch --no-overwrite-ignore -qc side "$base"
  echo side > side
  git add side
  git commit -qm side
  side=$(git rev-parse HEAD)
  git --git-dir="$host" fetch -q "$work/repo" refs/heads/side:refs/heads/side
  git switch --no-overwrite-ignore -q --detach "$approved"
  git merge -q --no-ff --no-overwrite-ignore -m merge "$side"
  merged=$(git rev-parse HEAD)
  wrong=$(git commit-tree "$base^{tree}" -p "$approved" -p "$side" -m wrong)
  merge=(merge test "$host" main "$approved" side "$side")
  reject push "${merge[@]}" "$side"
  reject push "${merge[@]}" "$wrong"
  reject push merge test "$host" main "$base" side "$side" "$merged"
  push "${merge[@]}" "$merged"
  git fetch -q test refs/heads/main
  [[ $(git rev-parse FETCH_HEAD) == "$merged" ]] || fail 'wrong merge target'
  workflow guard main "$base"
  git switch --no-overwrite-ignore -q main
  reject workflow guard-commit FETCH_HEAD
  workflow guard-commit "$merged"
  git merge -q --ff-only --no-overwrite-ignore "$merged"
  [[ $(git rev-parse main) == "$merged" ]] || fail 'local synchronization failed'
  git switch --no-overwrite-ignore -q fix/example
)

# Changed targets and history
git -C "$work/linked" commit --allow-empty -qm 'advance parent'
reject workflow guard dev "$base"
base=$(git rev-parse dev)
workflow guard dev "$base"
reject feature absent
git remote set-url upstream "$work/repo"
reject feature absent upstream "$host"
feature absent upstream "$work/repo"
git --git-dir="$host" fetch -q "$work/repo" refs/heads/dev:refs/heads/dev

git replace --graft HEAD "$base"
reject push check "$approved" "$base"
git replace -d HEAD >/dev/null
echo "$approved $base" > .git/info/grafts
reject push check "$approved" "$base"
rm .git/info/grafts

git -C "$work/linked" switch -qc conflict
echo other > "$work/linked/feature"
git -C "$work/linked" add feature
git -C "$work/linked" commit -qm conflict
reject push check "$approved" "$(git rev-parse conflict)"

git commit -qm 'change after approval' --allow-empty
reject push check "$approved" "$base"
old=$approved
approved=$(git rev-parse HEAD)
# Simulate Git updating the tracking branch during a push by URL.
mkdir -p .git/hooks
cat > .git/hooks/pre-push <<'SH'
#!/bin/sh
git update-ref refs/remotes/test/fix/example HEAD
SH
chmod +x .git/hooks/pre-push
feature "$old"
rm .git/hooks/pre-push
[[ $(git rev-parse refs/remotes/test/fix/example) == "$approved" ]] || fail 'stale feature tip'

# Private files in commits and incoming branches
git add -f design_plans/example.md
reject workflow prepare
git commit -qm 'private plan'
git rm -q design_plans/example.md
git commit -qm 'remove plan'
approved=$(git rev-parse HEAD)
reject push check "$approved" "$base"

mkdir -p design_plans
echo private > design_plans/example.md
reject git switch --no-overwrite-ignore -q --detach HEAD^
grep -qx private design_plans/example.md || fail 'lost private plan'
mkdir -p "$work/linked/design_plans"
echo shared > "$work/linked/design_plans/example.md"
git -C "$work/linked" add -f design_plans/example.md
git -C "$work/linked" commit -qm 'tracked plan on divergent parent'
reject workflow guard conflict "$(git rev-parse conflict)"
reject workflow guard-commit "$(git rev-parse conflict)"
(
  git clone -q -b dev . "$work/update"
  cd "$work/update"
  workflow prepare
  mkdir design_plans
  echo private > design_plans/example.md
  reject git merge --ff-only --no-overwrite-ignore origin/conflict
  grep -qx private design_plans/example.md
)
(
  cd "$work/linked"
  git mv design_plans renamed
  git mv renamed Design_Plans
  git commit -qm 'different case on parent'
  reject workflow prepare
  echo more >> Design_Plans/example.md
  git commit -qam 'edit mixed-case plan'
  reject push check "$(git rev-parse HEAD)" "$(git rev-parse HEAD^)"
)
reject workflow guard conflict "$(git rev-parse conflict)"
workflow guard dev "$base"
mv design_plans private
ln -s "$work" design_plans
reject workflow prepare
echo 'Private plans, branch and publication checks OK'
