# Readiness

Use the local target for readiness, draft text and local integration.
For publication and remote integration, verify the [host](git-host.md)
and use the destination tip fetched for this operation.

1. Pin the [comparison](../../review-change/references/candidate.md).
   Check all outgoing history for missing commits and unintended files.
   Block private instructions, notes and [plans](../../plan-change/references/workflow.md),
   including custom paths and files later removed.
2. From a checkout of the candidate, run
   `agent-push check <candidate> <target-tip>` with full commit IDs.
   Stop on error. If the target moved, reassess compatibility even when
   the merge is clean.
3. For missing or stale evidence, run [test-change](../../test-change/SKILL.md)
   on the exact commit and [review-change](../../review-change/SKILL.md)
   on the pinned comparison. Reuse review for behavior-preserving corrections
   after checking the diff. For releases, check rollout, migrations,
   monitoring and rollback.

Report **Ready** or **Blocked** for the exact comparison, with checks and
gaps. Block unintended history, conflicts, failed or missing required checks,
missing required reviews and unresolved blocking findings.
Pending host checks alone permit a draft.
Return the verdict to the caller. Leave fixes to `build-change`.
