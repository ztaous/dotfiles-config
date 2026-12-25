---
name: review-change
description: Review a committed branch or requested diff for correctness and maintainability. Use for independent review or a build handoff. Report findings without editing.
---

# Review a change

Pin the [candidate, target and base](references/candidate.md). Review commits
unless the user asks to include local edits. Stop on an empty comparison,
unclear target or missing intent. Read the request, project rules and check
results. Keep the review read-only.

## Choose review depth by consequence

- **High risk:** two independent reviewers for sensitive data, permissions,
  concurrency, consequential architecture or interface changes, migrations
  and hard-to-reverse behavior.
- **Light:** self-check trivial corrections, comments, formatting and
  non-executable documentation where consequences are limited.
- **Standard:** one independent reviewer for other changes.

For independent review, use a fresh `reviewer` session. When two are needed,
run `second-reviewer` in parallel or reuse the role in another fresh session.
Respect the user's model choices. Sessions can share a model. Self-check
any gaps and report missing independent review as outstanding.

Give each reviewer the [complete comparison](references/candidate.md#review-evidence),
requirements, commits, project rules, check results, risks and the criteria
below. Omit the author's verdict.

## Check the change in context

Apply both checks even for self-review. With two reviewers, both cover
the whole change. Give each a different priority.

1. **Behavior:** Trace requirements through affected callers. Check for
   regressions, security issues and realistic failures. Do the tests
   exercise the real entry point?
2. **Maintainability:** Check state ownership, duplication, dependencies
   and workarounds. Does a new abstraction simplify its callers? Check
   conventions, commit rules, scope and debug leftovers.

Read affected sections as a whole. Check existing and new comments and
documentation against shared and project rules. Flag stale guidance,
repetition, disproportionate detail and unsupported or exaggerated claims.

## Evaluate findings

- **Blocking:** incorrect behavior, broken requirement, serious regression,
  security issue or rule violation.
- **Should fix:** concrete quality or maintenance cost.
- **Suggestion:** optional improvement or preference.

Merge duplicates. Trace or reproduce serious findings. For a design objection,
show the concrete cost and a simpler viable alternative. Drop unsupported
claims. Identify gaps separately. Review corrections only for new risks.

Lead with actionable findings by severity. Give location, evidence and impact.
State the comparison, review depth, known model diversity, checks and gaps.
Say when no findings remain. Return findings to the caller without editing.
