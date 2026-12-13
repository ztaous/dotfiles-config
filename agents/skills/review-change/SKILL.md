---
name: review-change
description: Review a branch or implementation diff against the intended behavior and project standards.
---

# Review a change

## Identify the candidate

For an implementation review, use the supplied diff and check results. For a standalone review, compare the checked-out commit with its target from their merge base. Use an explicit standalone comparison target when supplied. Otherwise look for the actual target of a matching PR or MR through a configured integration, the plan (active or archived), or an explicit project convention. Confirm that any PR or MR matches the branch and repository. Ask when the target is unknown or inferred sources conflict. Resolve the base and candidate before assigning reviews. Report an empty diff directly.

For CLI lookup, use `gh pr view` on GitHub or `glab mr view` with the checked-out branch on GitLab. Check the source repository and branch as well as the target. Specify the repository when multiple remotes could resolve to different requests.

Include worktree changes in standalone review only when requested. State which changes are in scope. Keep standalone review read-only and return findings in chat. Use test results supplied by the caller or advise which checks would close a material gap.

Read the project rules, intended behavior, and available check results. Use the plan, request, or PR or MR description to understand the intent.

## Choose the review

| Change | Review |
| --- | --- |
| Trivial and low-risk, such as a typo | The calling session checks the diff. |
| Ordinary or unclear in scope | One independent reviewer checks behavior and code quality. |
| Substantive, such as a feature with several interacting behaviors | Two independent reviewers work in parallel. One checks behavior and tests. The other checks code quality and standards. |

Read affected callers, configuration, or user flows if the impact is unclear. Add a specialist for a concrete concern. If a trivial change warrants a specialist, also assign one general reviewer.

| Specialist | Scope |
| --- | --- |
| Architecture and compatibility | Shared interfaces, data formats, migrations, and platform contracts. Check affected callers, older data, or supported environments. |
| Security and privacy | Access, sensitive data, privileges, trust boundaries, and software provenance. Check how the changed code affects existing protections. |
| UX and accessibility | Changed user interactions. Check task completion, keyboard use, focus, and error recovery where relevant. |

## Run the assigned checks

Run independent reviews in fresh read-only sessions. Use OpenCode's `reviewer` subagent or the harness's equivalent. Start independent assignments in parallel when available. Give each reviewer the diff, base and candidate, intended behavior, relevant project rules, available check results, and their assignment. If the working files differ from the candidate or the reviewer cannot get relevant evidence, supply it from the calling session. If independent review is unavailable, check what you can and report the gap.

- **Behavior and tests.** Find missing, incorrect, or unrequested behavior. Check affected callers, regressions, and stale docs. Name the requirement or existing behavior behind each finding. Check whether tests exercise the real entry point. Use command results, runtime evidence, or representative data supplied by the calling session when they answer the question.
- **Code quality and standards.** Cite the rule for each standards violation. For a judgment call, show the changed code and its concrete cost. Look for workarounds, needless abstractions or dependencies, unrelated edits, and debug artifacts. Use existing tool results for checks those tools already cover.
- **Comments and prose.** As part of code quality, flag comments that repeat the code, narrate the task, or justify avoidable complexity. Keep required notices, public API documentation, and essential constraints the code or a test cannot express. Check changed docs and the PR or MR draft for invented claims, vague language, filler, and stale or repeated facts. Check commit titles and metadata against project rules.

## Report findings

The calling session combines the results into one report. State the target and its resolved tip, the merge base, the reviewed candidate, and the review scope. Number distinct findings with the file and line, impact, and evidence. Distinguish confirmed failures and rule violations from judgment calls and unverified risks. Report material gaps in checks or review.
