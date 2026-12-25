---
name: build-change
description: Implement a requested outcome, fix a bug, resume authorized work or address review feedback. Deliver locally by default.
---

# Build a change

Read the project rules. Check the branch, working tree and index. Preserve
unrelated edits and staging.

## Scope

- **Direct request:** use [draft-spec](../draft-spec/SKILL.md) for unclear
  behavior and [plan-change](../plan-change/SKILL.md) for consequential
  decisions or multi-session work. Otherwise proceed directly.
- **Named task:** finish and verify only that task. Obtain approval before
  adding any missing prerequisite outside its scope.
- **Auto:** complete all remaining tasks in the approved plan. If none
  exists, propose one with `plan-change` and wait for approval.
- **Continue:** respect the previous stopping point. Ask if scope is unclear.
- **Feedback:** keep the original comparison. For hosted feedback read
  [unresolved threads and failed checks](../ship-change/references/git-host.md).
  Verify claims. Explain disagreements and draft replies in chat.

For existing work, [reconcile progress](references/resume.md). For new work
or a plan without a branch, [verify the target and prepare the branch](../plan-change/references/workflow.md).
Record the starting commit even for in-place work.

## Implement and verify

Work one useful increment at a time. Apply these steps to review fixes too.

1. **Establish behavior.** Reproduce defects and trace the cause. Cover new
   behavior and meaningful regressions with focused tests. When practical,
   see them fail for the expected reason first. Capture existing behavior
   before refactoring.
2. **Implement.** Follow local patterns. Make the simplest correct change
   in the responsible module. Fix defects at their source. Refactor as
   needed, remove obsolete paths and leave unrelated improvements separate.
3. **Read the diff in context.** Clarify names and control flow. Remove debug
   leftovers, redundant checks and workarounds that hide errors. In affected
   sections, check existing and new comments and documentation. Remove
   unnecessary text, correct errors and preserve useful rationale and constraints.
4. **Verify and commit.** [Test the affected behavior](../test-change/SKILL.md),
   resolve failures and inspect the staged diff. Commit the increment with
   its tests and relevant docs. Follow the [correction rules](../plan-change/references/workflow.md#corrections).
   If there is a private plan, tick verified tasks and keep it out of Git.

Pause affected work for uncertain ownership, new risks or scope changes.
For material revisions, obtain approval, update the agreed plan and reopen
affected checks. Continue independent work.

## Hand back

Confirm the checks cover the exact commit. Reuse [matching results](../test-change/SKILL.md#select-checks)
and run any outstanding checks. [Review](../review-change/SKILL.md) the combined
diff against the requirements and results. Check shared interfaces earlier
if later work depends on them.

Verify findings against actual use. Fix confirmed blockers and check the
corrections. Weigh other fixes against their cost and explain material
deferrals. Revisit the design if major problems recur.

If working from a plan, record the commit and results there. Archive it
privately once all tasks, checks and required reviews pass. Preserve existing
archives. For partial work, leave the plan active and state what remains.

Give one summary with the outcome, branch, target, comparison, checks,
review and gaps. Identify separate checkouts and plan paths if used.
If publication or integration was requested, use the same evidence for
a [preview](../ship-change/SKILL.md). Otherwise stop for human review.
