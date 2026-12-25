---
name: ship-change
description: Check readiness or publish an approved draft request. Invoke explicitly. A request to prepare a draft does not authorize remote changes.
disable-model-invocation: true
---

# Ship a change

Accept `check` for readiness only or no argument for a draft preview.
Explain these forms and stop for any other argument. Invocation grants no
permission to publish.

1. Follow [readiness and preview](references/readiness.md). Stop after
   the verdict for `check` or any blocker.
2. Wait for explicit approval of the exact push and draft creation or
   update shown in the preview. Show revisions and ask again after edits.
   Stop if declined.
3. Repeat [publication checks](references/git-host.md#publication-checks)
   immediately before pushing. If any material input changed, reassess,
   show a fresh preview and obtain fresh approval.
4. Push only the approved commit. Verify the remote commit before opening
   or updating the draft. Report the link and check status. On a partial
   failure, report what succeeded and verify remote state before retrying.

Never merge. Keep [issue updates](../plan-change/references/issue.md),
replies, resolutions and ready transitions separate. Each needs its own
explicit approval.
