# Resume after interruption

Recover the last user request, agreed revisions and stopping point.
A saved plan records decisions. It cannot authorize more work.
Find the active or archived plan by branch, ticket or conversation.
Private plans stay in the original worktree. If a plan is missing, check
with the user before recreating it. For direct work, recover the
[original comparison](../../review-change/references/candidate.md) from the branch
and conversation.

Verify the branch, starting commit and [storage](../../plan-change/references/workflow.md).
Compare `git log <base>..HEAD`, staged and unstaged diffs and untracked
files with the request and task list. Preserve unrelated edits. Stop on
uncertain ownership or conflicting evidence.

- Finish pending edits within scope first, including review fixes.
  Verify them even when the task was marked done.
- Verify unticked tasks with matching commits before recording progress.
  Investigate ticked tasks with no matching work. Avoid duplicate commits.
- Continue only to the agreed stopping point. If only checks and
  review remain, resume there. Reuse only results with matching inputs.
- For completed plans, verify the archive and report changes since review.
  If archiving failed, preserve the active plan until the move can succeed.

Completion never proves human review or publication approval.
