#!/usr/bin/env bash
set -euo pipefail

fail() { echo "$*" >&2; exit 1; }

root=$(git rev-parse --show-toplevel)
cd "$root"
case "${1:-}" in
  guard|guard-commit)
    if [[ $1 == guard ]]; then
      [[ $# == 3 ]] || fail 'Usage: workflow.sh guard branch expected-tip'
      git check-ref-format "refs/heads/$2" || fail 'Invalid target branch'
      tip=$(git rev-parse --verify "refs/heads/$2^{commit}")
      [[ "$tip" == "$3" ]] || fail 'Target moved since approval'
    else
      [[ $# == 2 && "$2" =~ ^[0-9a-f]{40}([0-9a-f]{24})?$ ]] || fail 'Expected full incoming commit ID'
      tip=$(git rev-parse --verify "$2^{commit}")
      [[ "$tip" == "$2" ]] || fail 'Expected a commit'
    fi
    # A non-fast-forward merge can overwrite ignored files even with --no-overwrite-ignore.
    private=$(git ls-files --others -- ':(top,icase)design_plans')
    incoming=$(git ls-tree --name-only "$tip" | awk 'tolower($0) == "design_plans"')
    [[ -z "$private" || -z "$incoming" ]] || fail 'Target tracks the private plan directory. Use a separate worktree.'
    ;;
  prepare)
    [[ $# == 1 ]] || fail 'Usage: workflow.sh prepare'
    [[ ! -L design_plans && ! -L design_plans/archive ]] || fail 'Refusing a symlinked plan directory'
    tracked=$(git ls-files -- ':(top,icase)design_plans')
    [[ -z "$tracked" ]] || fail 'Existing tracked plans conflict with local storage'
    exclude=$(git rev-parse --git-path info/exclude)
    [[ ! -L "$exclude" && ! -L "$(dirname "$exclude")" ]] || fail 'Refusing a symlinked Git exclude path'
    mkdir -p "$(dirname "$exclude")"
    grep -qxF '/design_plans/' "$exclude" 2>/dev/null || printf '\n/design_plans/\n' >> "$exclude"
    git check-ignore -q design_plans/ || fail 'Cannot exclude design_plans/ locally'
    ;;
  *) fail 'Usage: workflow.sh prepare | guard branch expected-tip | guard-commit commit' ;;
esac
