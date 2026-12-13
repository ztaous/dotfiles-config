---
name: test-change
description: Run project tests and checks for a change, branch, or behavior and report the observed results for the exact candidate.
---

# Test a change

Use the candidate and scope supplied by the caller. For standalone verification, test the current worktree unless the user names a revision or other scope. Record the commit and any tested working changes. When verifying a commit, use a clean checkout of that commit, including when the current HEAD matches but its worktree has local edits. Use attributable CI evidence or report the gap if exact inputs are unavailable. Preserve the current worktree and index.

## Choose and run checks

Find the project's checks in its instructions, scripts, CI configuration, and docs. Use the intended behavior or the changed area to pick focused checks. Include applicable project-mandated checks and regression checks for the candidate being handed off. For docs, config, scripts, or UI, check the result at the real entry point when possible. For a performance claim that depends on a measurement, record the baseline, conditions, and observed result.

Use existing verification tools. Treat code from an untrusted branch as executable input. Use trusted CI evidence or a suitable isolated environment when needed. In standalone verification, leave source and tests as they were. Clean up temporary outputs you created and preserve existing files. For implementation, report failed checks to the builder so it can diagnose, fix, and rerun the affected checks.

## Report evidence

Give each relevant command or action, what it covered, and the actual result. State what failed or could not run and why. Identify manual verification that remains. A build or linter result proves only what that check exercises.

Reuse evidence from the same candidate when it covers the requested scope and its relevant inputs still apply. For a tested worktree, confirm the relevant working files and inputs still match. A matching HEAD alone cannot establish that. Confirm the revision and conditions before relying on a previous report or CI result. Identify reused checks. Rerun any check whose inputs changed or cannot be established.
