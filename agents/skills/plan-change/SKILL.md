---
name: plan-change
description: Plan a change on request or settle consequential design, sequencing or scope decisions before implementation. Skip routine work with a clear approach.
---

# Plan one reviewable outcome

Start from the agreed requirements. Use [draft-spec](../draft-spec/SKILL.md)
only for unresolved behavior. Read the affected code, callers, docs and tests.

## Choose a design

Identify which module owns the behavior and state. For a shared interface
or stored data, show what callers must change and what must stay compatible.
Keep implementation details behind a small, testable interface. Compare
alternatives only when the tradeoff matters. Explain your recommendation.

## Agree in chat

Show what changes and what stays the same. Order useful, testable increments
by dependency. For a new application, sketch the main responsibilities and
detail the first useful increment. Offer a private roadmap if needed.

Keep one-session decisions in chat. For an explicit plan request, `auto`,
multi-session work or a handoff, propose one private plan. Show the
[verified target, start and storage](references/workflow.md), including
`design_plans/<change-id>.md` and the local Git exclusion.

```md
# <Outcome and scope>
<branch> → <target> from <commit> · <source issue if any>

<Expected behavior and constraints>
<Consequential decisions and why>

1. [ ] <Working increment> — <action and expected result>
```

Omit empty fields. Carry requirement IDs and sources into the plan when
present. Connect each requirement to a task and check. Record the agreed
stopping point for partial work.

## Approval

Ask once for the combined proposal. State what will be saved and whether
approval starts a requested build. Wait for explicit approval.

For a saved plan, verify storage in the original checkout, write the agreed
decisions and return the path. Preserve verified progress on revisions.
Never overwrite another plan. Planning alone ends on the original branch.
Return requested implementation to [build-change](../build-change/SKILL.md).
Handle [issue requests](references/issue.md) separately.
