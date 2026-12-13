---
name: build-change
description: Implement one authorized change or complete an approved plan, verify the result, and return a reviewed branch or worktree.
---

# Build a change

## Resolve the scope

Use the direct request or match the current branch to its approved plan. The default `feat/<change-id>` maps to `design_plans/<change-id>.md`. Use the named issue, recorded branch, or approved plan from the conversation when a project follows different conventions. Use the agreed target for planned work. For a direct change with no agreed target, use the current branch and its starting commit as the review baseline. Ask only when the chosen scope or target remains ambiguous. Isolate the work from unrelated staged or unstaged changes. Keep dependent tasks on the same branch.

- **One task.** Implement the authorized task, the next eligible task when clear, or the direct request. Return it for review before continuing to another task.
- **Auto.** Use this mode only when requested. Execute the remaining tasks in the approved plan in dependency order. A saved active plan that clearly matches the request and branch can be used in a fresh session. If the active plan is missing, check for the same change in the archive and reconcile any archive move with the current diff and history. Resume unfinished final checks or review, or report the completed plan. If there is no matching plan or its scope has not been approved, use `plan-change` to propose it and wait for approval before saving or building. If the requirements are unsettled, resolve them first. Treat material changes to the agreed scope as new decisions.

## Implement and verify

For a reproducible bug or clearly specified behavior, prefer a focused test at an existing interface. Set the expected result from the requirement, see it fail for the expected reason, then make the smallest correct change and see it pass. Test behavior through the interface and mock external boundaries where useful. Use `test-change` for focused checks and direct evidence from config, docs, scripts, or UI. Update affected current requirements with the code and tests.

Resolve routine failures and clear conflicts within scope. Escalate when a decision changes agreed behavior, requires permission, or depends on information still unavailable after investigation. Record a blocker only while it prevents progress. State what is blocked and recommend a resolution. Continue independent work only when it can still land in a coherent candidate within the approved scope.

## Save progress

Mark tasks complete after their checks pass. Include each task's progress update with its verified changes when committing. In auto mode, commit coherent passing changes as you go when authorized. Resume from the plan, commits, and current diff. Reconcile incomplete local changes before moving on. A plan with all tasks checked can still need final verification or review.

Follow the commit rules in the agent instructions. Scope commits to the task, preserve unrelated changes and the existing index, and respect Git identity, hooks, and signing. Verify the resulting commit title and metadata against those rules and the target project's requirements. For user-made commits, review the worktree first and return exact scoped `git add` and `git commit` commands.

## Review and return the candidate

Check the candidate against the intended target using the project's integration policy. When all tasks are complete, include the archive move to `design_plans/archive/<change-id>.md` in the final candidate. Keep the active plan available if finalization stalls before the archive can land. Run applicable final checks with `test-change`. Prepare a PR or MR draft when useful, using the [change description format](../ship-change/references/change-description.md).

Give `review-change` the pinned base and candidate, intended behavior, project rules, test results, and any draft. Review each handoff. Auto mode reviews the combined branch and can request an earlier review when the task introduces a concrete risk that should be checked before dependent work. Address confirmed findings, rerun affected checks, and review material fixes. Refresh the draft against the resulting diff. Confirm the final commit matches the reviewed candidate, including any user-made commit you are asked to assess.

Return the branch, target, base, commit or reviewed worktree, test results, review results, and unresolved gaps. Include a diff command for the exact candidate, such as `git diff <base> <commit>` or `:Gitsigns diff <base>..<commit>`. Include manual test steps and the draft where relevant. Publication is a separate decision.
