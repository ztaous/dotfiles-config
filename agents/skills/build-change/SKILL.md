---
name: build-change
description: Implement a requested outcome, fix a bug, resume authorized work or address review feedback. Stop at local delivery.
---

# Build a change

Inspect project rules and the working tree. Preserve existing edits and
staging. Resolve routine choices yourself.

## Scope

- **Direct request:** complete the requested outcome. Use `draft-spec` for
  unclear behavior and `plan-change` for consequential decisions or work
  spanning sessions. Difficulty alone does not require a plan.
- **Named task:** finish and verify only that task. Obtain approval before
  adding any missing prerequisite outside its scope.
- **Auto:** complete all remaining tasks in the approved plan. If none
  exists, propose one with `plan-change` and wait for approval.
- **Continue:** respect the previous stopping point. Ask if the authorized
  scope is unclear.
- **Feedback:** keep the original comparison. For hosted feedback read
  [unresolved threads and failed checks](../ship-change/references/git-host.md).
  Verify claims. Explain disagreements and draft replies in chat.

For existing work, [reconcile progress](references/resume.md) before
continuing on its branch. For new work or a saved plan with
no branch yet, follow the [branch procedure](../plan-change/references/workflow.md#branch-changes).
Record the starting commit, including for in-place work.

## Implement and verify

1. Reproduce a bug and isolate its cause. Establish current behavior before
   refactoring. Prefer a failing check first for bugs and new logic.
2. Deliver one useful increment at a time. Reuse existing code and remove
   obsolete paths. Leave unrelated improvements separate.
3. Use `test-change` on the working changes. Extend existing tests for
   distinct behavior or meaningful regressions. A temporary check often
   suffices for routine configuration.
4. Inspect the staged diff. Commit coherent changes with their tests and
   docs. Follow the [correction rules](../plan-change/references/workflow.md#corrections).
   Tick verified tasks in the private plan. Never stage the plan.

Pause affected work for uncertain ownership, new risks or scope changes.
For material revisions, obtain approval, update the agreed plan and reopen
affected checks. Continue independent work.

## Hand back

Use `test-change` to verify the exact commit with the full relevant checks.
Give `review-change` the comparison, intent and results. Review the combined
change, checking foundations earlier when later work depends on them.

Verify findings. Fix confirmed Blocking and Should fix issues within scope.
Rerun affected checks and request focused review of substantive corrections.
Reconsider the approach if major problems recur.

When all tasks, checks and required reviews pass, record the final commit
and results and archive any plan privately without overwriting another.
Report the branch, target, exact comparison, checks, review and gaps.
If work is split across checkouts, identify the build checkout and plan path.
For partial work, state what remains. Stop for human review. Never publish.
