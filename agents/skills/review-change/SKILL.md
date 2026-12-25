---
name: review-change
description: Review a committed branch or requested diff for correctness and maintainability. Use for independent review or a build handoff. Report findings without editing.
---

# Review a change

Pin the [candidate, target and base](references/candidate.md). Standalone,
review committed changes unless asked otherwise. Stop on an empty comparison,
unclear target or missing intent. Read the request, project rules, checks
and affected callers.

## Choose review depth by consequence

- **High risk:** two independent reviewers for sensitive data, permissions,
  concurrency, consequential architecture or interface changes, migrations
  and hard-to-reverse behavior.
- **Light:** self-check trivial corrections, comments, formatting and
  non-executable documentation where consequences are limited.
- **Standard:** one independent reviewer for other changes.

For independent reviews, start fresh read-only sessions in parallel using
`reviewer` and, when needed, `second-reviewer`. Reuse the role in a fresh
session if necessary.
Respect the user's model choices. Separate sessions can share a model.
Report actual coverage and known model diversity. Self-check any gap and
report missing independent review. It remains outstanding.

Give each reviewer the [complete comparison](references/candidate.md#review-evidence),
requirements, commits, project rules, check results, risks and severity
definitions. Omit the author's verdict. Both assess the whole change.
Give them complementary priorities:

1. **Behavior:** requirements, callers, edge cases, regressions, stale docs
   and whether tests exercise the real entry point.
2. **Maintainability:** architecture, security, conventions, commit rules
   and unrelated changes. What could be deleted while still meeting the
   request? Compare the design with the simplest viable alternative.

## Evaluate findings

- **Blocking:** incorrect behavior, broken requirement, serious regression,
  security issue or rule violation.
- **Should fix:** concrete quality or maintenance cost.
- **Suggestion:** optional improvement or preference.

Merge duplicates. Trace or reproduce serious findings. Drop unsupported
claims or identify them as uncertain. Limit follow-up reviews to substantive
fixes and affected behavior unless the design changed.

Lead with actionable findings by severity. Give location, evidence and impact.
State the exact comparison, review depth, checks and gaps. Say when no
findings remain. Return fixes to `build-change`.
