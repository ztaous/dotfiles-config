# Integrate a reviewed change

## Local fast-forward only

For a local merge, use the verified local target and source. Check
[readiness](readiness.md) and require a clean checkout and a fast-forward.
Show both branches, full commits and requested cleanup. Wait for explicit
integration approval. Recheck the checkout and both tips. Apply the
[branch guard](../../plan-change/references/workflow.md#branch-changes)
before switching to the target and again before merging the source.
Use `git switch --no-overwrite-ignore <target>` and
`git merge --ff-only --no-overwrite-ignore <source-tip>`. Verify the result.
Apply the [local cleanup rules](#local-synchronization-and-cleanup) if requested.
Stop here without contacting a host.

## Remote approval

1. Verify the [host](git-host.md), account, default branch and single push
   destination. Require a clean checkout and the [branch guard](../../plan-change/references/workflow.md#branch-changes)
   before local switches and merges. Fetch the exact branches and check
   [readiness](readiness.md) for the source commit against the current target.
   Use a temporary detached checkout of that commit if needed.
   For cleanup alone, verify integration by ancestry instead of reviewing an
   empty diff. Preserve private files and other worktrees.
2. Check protections, required CI, review decisions, unresolved objections,
   pending requests and automatic deletion or issue closure. Stop on unknown
   state, pending or failed requirements, drafts, queues or bypasses. Never
   substitute a direct push for a required pull or merge request.
3. Show the repository, method, request if applicable, branches, both full
   commits, checks, effects and each requested local or remote cleanup.
   Ask for explicit integration approval after human review. Approval of a
   publication batch never covers integration.
4. Recheck immediately before each operation. Accept only the verified result
   of the preceding step. On drift or failure follow the
   [partial failure procedure](git-host.md#public-action-preview).

## Merge a request

Require an open, ready, mergeable request in the same repository targeting
the default branch. The hosting CLIs pin only the source. Keep host-only
merges, protected targets, forks, squash and rebase manual. Never bypass
required checks, queues or host rules.

Where the repository permits a direct merge commit and the host recognizes
it as integration, prepare the exact result before the approval preview.
Use a disposable detached worktree at the verified default tip. Guard
the incoming source commit and run `git merge --no-ff --no-overwrite-ignore
-m "<title>" <tip>` there with signing and hooks intact. Stop on conflicts.
Verify the parents, review the result and run the required checks. Include
the full merge commit in the preview. Preserve it until verification.

After approval, recheck the request and use
`agent-push merge <remote> <url> <default> <base> <source> <tip> <merge-commit>`.
This advances the exact target to the approved two-parent merge. Verify
the target, source and host's merged state before cleanup. On any discrepancy
report the actual result and stop. Never close a request to simulate a merge.

## Advance or clean up branches

For a same-repository fast-forward from an existing remote branch, use
`agent-push advance <remote> <url> <default> <base> <source> <tip>`.
Use the approved credential-free remote URL and full commit IDs. Only
advance to a descendant. Verify both refs afterward.

For requested cleanup, require an unprotected, non-default source with
no open requests using it as source or target. Require its unchanged tip
to be an ancestor of the verified default tip. Leave divergent, squashed
or rebased branches in place if ancestry cannot be established. If the
host already removed the branch as previewed, verify absence and skip it.
Otherwise use `agent-push cleanup <remote> <url> <default> <integrated-tip> <source> <tip>`.
The helper checks ancestry and uses an explicit Git lease to reject a
concurrent change to the ref being updated. Never force a divergent update.
Verify the result before touching local branches.

## Local synchronization and cleanup

If local synchronization was approved, fetch the integrated commit and
check the expected local tips. Guard and switch to the default branch
with `--no-overwrite-ignore`. Run
`bash "<plan-change>/scripts/workflow.sh" guard-commit <integrated-tip>`
from the [plan skill](../../plan-change/SKILL.md) and fast-forward with
`git merge --ff-only --no-overwrite-ignore <integrated-tip>`.
Only delete the approved local source with `git branch -d` after checking
its exact tip and ancestry locally. Stop if it is in use in another
worktree. Report final tips and any skipped actions.
