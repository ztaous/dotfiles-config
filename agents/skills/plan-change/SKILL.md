---
name: plan-change
description: Plan a change on request or settle consequential design, sequencing or scope decisions before implementation. Skip routine work with a clear approach.
---

# Plan one reviewable outcome

Read the affected code, callers and tests. Resolve unclear behavior with
`draft-spec`. For a shared interface or stored data, explain who owns the
state, what callers must change and why the simplest viable design fits.

## Agree in chat

Show the outcome, boundaries and decisions that matter. Prefer increments
that each deliver observable behavior. Order them by real dependencies.
For a new application, sketch its boundaries and detail the first useful
increment. Offer a private roadmap only if it helps sequence later work.

Keep one-session decisions in chat. For an explicit plan request, `auto`,
multi-session work or a handoff, propose one private plan. Show the
[verified target, start and storage](references/workflow.md), including
`design_plans/<change-id>.md` and the local Git exclusion.

```md
# <Outcome and scope>
<branch> → <target> from <commit> · <source issue if any>

<Consequential decisions and why>

1. [ ] <Working increment> — <action and expected result>
```

Omit empty fields. Keep requirement IDs when they help trace an issue or
complex change. Include an agreed stopping point for partial work.

## Approval

Ask once for the combined proposal. State what will be saved and whether
approval starts a requested build. Wait for explicit approval.

For a saved plan, verify storage in the original checkout, write the agreed
decisions and return the path. Preserve verified progress on revisions.
Never overwrite another plan. Planning alone ends on the original branch.
Return requested implementation to `build-change` for branch creation.
Handle [issue requests](references/issue.md) separately.
