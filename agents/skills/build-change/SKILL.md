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
4. **Verify and commit.** Run [test-change](../test-change/SKILL.md) on the
   working changes. Resolve failures and inspect the staged diff. Commit
   the increment with its tests and relevant docs. Follow the
   [correction rules](../plan-change/references/workflow.md#corrections).
   Tick verified tasks privately. Never stage the plan.

Pause affected work for uncertain ownership, new risks or scope changes.
For material revisions, obtain approval, update the agreed plan and reopen
affected checks. Continue independent work.

## Hand back

Run the full relevant checks on the exact commit with `test-change`. Give
[review-change](../review-change/SKILL.md) the combined comparison,
requirements and results. Check shared interfaces earlier if later work
depends on them.

Verify findings against actual use. Fix confirmed blockers. For other
findings, weigh the benefit against added complexity. Explain material
deferrals. Verify the corrected commit, reusing valid results. Request
focused review only for new risks. If major problems recur, revisit the design.

When all tasks, checks and required reviews pass, record the final commit
and results and archive any plan privately without overwriting another.
Report the branch, target, exact comparison, checks, review and gaps.
If work is split across checkouts, identify the build checkout and plan path.
For partial work, state what remains. If publication or integration was
also requested, pass the comparison and results to [ship-change](../ship-change/SKILL.md)
for a preview only. Otherwise stop for human review.
