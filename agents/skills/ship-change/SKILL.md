---
name: ship-change
description: Check whether a committed branch is ready to publish, draft its pull or merge request, and assess release readiness when requested.
---

# Prepare to ship

## Identify what will ship

Use the committed branch and the target or destination requested by the user. The default action is to prepare a PR or MR. Use the candidate and target rules in `review-change` to resolve the exact commit, target tip, and merge base. Check the current target through the configured integration when available. If intended changes remain uncommitted, identify them and report that publication is blocked. Keep any unrelated worktree changes out of the candidate.

## Check readiness

Check compatibility with the intended target and the applicable project gates. Reuse test and review evidence only when it applies to the exact candidate, scope, and relevant inputs. A change to the target tip can affect compatibility even when the merge base stays the same. Use `test-change` for missing or stale checks and `review-change` for required review that is missing or no longer applies. When required checks cannot run or findings block the requested action, report what needs to change. Leave implementation fixes to an authorized implementation request.

For a PR or MR, prepare or refresh the local [change description](references/change-description.md). An action can be ready to open with host CI pending if the project permits it. State that gap. For a production release, check the project's applicable rollout, migration, monitoring, and rollback steps. Identify how to tell if the release succeeded and when to roll back.

Return **Ready** or **Blocked** for the requested action. Include the exact commit and target, what was verified, what remains, and the draft where relevant. Keep the draft in chat unless a file is requested or the project specifies a path.

## Publish after approval

Resolve the source and target repositories and branches. Show those destinations, the reviewed commit, and the intended remote actions before asking for separate authorization. Recheck the source commit and target immediately before publication. If the candidate changes or new evidence affects readiness, verify the updated candidate and return it for review before publication. When authorized to push, use Git to push the approved commit to the agreed branch without forcing. Confirm that the remote source points to that commit before opening or updating the request.

Use the configured integration or the authenticated CLI for the target host. For GitHub use `gh pr create` or `gh pr edit`. For GitLab use `glab mr create` or `glab mr update`. Specify the resolved target repository and, when opening, the verified source and target branches. For a fork, specify the source repository as well. Use `--head` with `gh pr create` to select the pushed branch. With `glab mr create`, supply the title and description directly, use `--yes` after approval, and leave `--push` unset. If the installed CLI cannot represent the verified source and target, use a configured integration that can or return the draft for browser publication. Check the existing request's source and target before editing it.

If an attempt partially succeeds, check remote state before retrying. Report the result, link, and available CI status. If publication cannot proceed, return the prepared draft and the specific reason. Merging and tagging belong to the user. Deployment requires separate authorization.
