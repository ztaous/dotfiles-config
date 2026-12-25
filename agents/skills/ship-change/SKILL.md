---
name: ship-change
description: Check readiness, push commits, open a draft, manage issues, labels, milestones and reviews, or integrate changes and clean up branches. Preview writes for approval.
---

# Ship a change

Ask if the action or target is unclear. Write only what the user explicitly
approved in the preview.

- **Readiness or `check`:** report [local readiness](references/readiness.md) and stop.
- **Text only:** return the [issue](../plan-change/references/issue.md) or
  [request description](references/change-description.md) in chat. For a pull
  or merge request, check [local readiness](references/readiness.md) and note any gaps.
- **Tracker or review actions:** [preview the requested changes](references/git-host.md#public-action-preview)
  under the [host rules](references/git-host.md#rules). Use the issue format
  for issues. Skip branch publication checks.
- **Feature branch or draft:** [verify the host and fetch the target](references/git-host.md#rules).
  Check [readiness](references/readiness.md) against that tip. If ready,
  [preview and publish](references/git-host.md#publish) the requested steps.
  With no arguments, preview both.
- **Push the default branch, merge or clean up:** follow
  [integration](references/integration.md) for separate approval.
