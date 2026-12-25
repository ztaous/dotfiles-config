# Readiness

Use the local target for a local assessment, draft text or local merge.
For remote actions, use the [verified target tip](git-host.md#rules)
fetched for this preview.

1. Pin the [comparison](../../review-change/references/candidate.md).
   From the candidate checkout, run `agent-push check <candidate> <target-tip>`
   with full commit IDs. Stop on error or a different comparison.
2. Check that the outgoing history contains exactly the intended work.
   Look for private instructions, notes and [plans](../../plan-change/references/workflow.md)
   even at custom paths or in files later removed. If the target moved,
   reassess compatibility even when the merge is clean.
3. Reuse valid evidence. For missing or stale results, [test](../../test-change/SKILL.md)
   the candidate and [review](../../review-change/SKILL.md) the comparison
   as needed. For releases, check rollout, migrations, monitoring and rollback.

Return **Ready** or **Blocked** with the comparison, checks and gaps.
Stop publication or integration for unintended history, conflicts, missing
or failed required checks, missing required reviews or unresolved blockers.
Pending host checks alone permit a draft. Leave fixes to `build-change`.
