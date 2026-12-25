---
name: ship-change
description: Check readiness, push commits, open a draft, manage issues, labels, milestones and reviews, or integrate changes and clean up branches. Preview writes for approval.
---

# Ship a change

Ask if the action or target is unclear. Get explicit approval before writing.

- **Readiness or `check`:** check [local readiness](references/readiness.md).
  Return the verdict and stop.
- **Text only:** use the [issue format](../plan-change/references/issue.md)
  for issues. For a pull or merge request, check [local readiness](references/readiness.md)
  and draft the [description](references/change-description.md) from the
  evidence. Return the text and any gaps in chat. Stop here.
- **Tracker or review actions:** follow the [host rules](references/git-host.md#rules)
  and [batch procedure](references/git-host.md#public-action-preview).
  Use the [issue format](../plan-change/references/issue.md) for issues.
  Skip branch publication checks.
- **Push the default branch, merge or clean up:** follow
  [integration](references/integration.md) for separate approval.
- **Feature branch or draft:** preview the requested push or draft below.
  With no arguments, preview both.

## Branch and draft

1. Check [readiness](references/readiness.md) against the remote target.
   Stop on blockers. [Verify the source and request](references/git-host.md#publication-checks).
2. [Preview](references/git-host.md#public-action-preview) the repositories,
   branches, exact comparison, target tip and any [draft](references/change-description.md).
   Wait for human review and approval.
3. [Recheck and publish](references/git-host.md#publish). Report the result
   with the request link and check status where applicable.
