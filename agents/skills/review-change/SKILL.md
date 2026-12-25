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

Judge the combined change by what could go wrong for callers and users.
Honor stricter requirements and explicit requests for independent review.

- **Two independent reviewers** for high-risk changes to sensitive data,
  permissions, concurrency, architecture or shared interfaces, as well as
  migrations and other changes that are hard to reverse.
- **Self-review** a low-risk, localized change when the effects are clear
  and the checks cover them. Inspect the diff directly.
- **One independent reviewer** for other changes, including substantial
  features, complex logic or uncertainty about the impact.

For independent review, use a fresh `reviewer` session. If two are needed,
run `second-reviewer` in parallel or reuse the role in another fresh session.
Respect the user's model choices. Sessions can share a model. Self-check
any gaps and report missing required reviews as outstanding.

Give each reviewer the [complete comparison](references/candidate.md#independent-review),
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
claims. Identify gaps separately.

After corrections, check the diff against the reviewed version and verify
the findings were addressed. Keep valid review results. Seek further
independent review only for new risks.

Return findings by severity with location, evidence and impact. State the
comparison, review depth, checks and gaps. For independent reviews, include
known model diversity. Say when no findings remain.
