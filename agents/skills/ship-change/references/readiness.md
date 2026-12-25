# Readiness and preview

This procedure is read-only on the host. For a readiness question or
`check`, use the local target. For a publication preview, verify the
[host](git-host.md) and fetch the actual destination branch.

1. Resolve the [comparison](../../review-change/references/candidate.md).
   Record the candidate, target tip and merge base. Check for missing commits
   and unintended files across **all** outgoing history. Block private
   instructions, notes and [plans](../../plan-change/references/workflow.md),
   including custom paths and files later removed.
2. Run `bash "<ship-change>/scripts/preflight.sh" check <candidate> <target-tip>`
   with full commit IDs. Stop on error. A clean merge alone cannot establish
   compatibility. Reassess affected behavior when the target moves.
3. For missing or stale evidence, run `test-change` on the exact candidate
   commit, excluding local edits, and `review-change` on the pinned comparison.
   Reuse review for behavior-preserving corrections after checking the diff.
   For release readiness, check rollout, migrations,
   monitoring and rollback too.

Report **Ready** or **Blocked** for the exact comparison, with checks and
gaps. Block unintended history, conflicts, failed or missing required checks,
missing required reviews and unresolved blocking findings.
Pending host checks alone permit a draft.
Refer implementation fixes to `build-change`. Stop here for readiness only
or any blocker.

## Draft preview

Confirm human review of the exact comparison. Run the [publication checks](git-host.md#publication-checks).
Use the [description guide](change-description.md). Show both repositories,
branches, commit, target tip, proposed actions and full draft.
Stop before writes. Only an explicit `ship-change` invocation can request
publication approval. Verify the client's command binding before quoting it.
