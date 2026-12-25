---
name: ship-change
description: Check readiness, publish a draft pull or merge request, manage issues, labels, milestones and reviews, or integrate a reviewed change and clean up branches. Preview writes for approval.
---

# Ship a change

Choose the requested action. Ask only if the action or target is unclear.
Never write before approval.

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
- **Integration and cleanup:** follow [integration](references/integration.md).
  This requires its own approval, even after a draft was approved.
- **Publication or no arguments:** preview a branch and draft as follows.

## Branch and draft

1. Check [readiness](references/readiness.md) against the remote target.
   Stop on blockers. [Record the source and request](references/git-host.md#publication-checks).
2. [Preview one batch](references/git-host.md#public-action-preview) with
   both repositories and branches, the exact comparison, target tip,
   [full draft](references/change-description.md) and related actions.
   Wait for human review and approval.
3. [Recheck and publish](references/git-host.md#publish-the-draft).
   Report the link and check status.
