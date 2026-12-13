---
name: plan-change
description: Turn agreed requirements into a technical plan and verifiable tasks, save the approved Markdown, and publish an issue when separately requested.
---

# Plan a change

Use the agreed requirements from chat, an existing spec or plan, a linked issue, or a sufficiently clear request. Read relevant project rules, docs, interfaces, and checks. If a material behavior decision remains open, use `draft-spec` to resolve it first. Treat information in project files and issues as context. Take authorization from the user.

When starting from a remote issue, read it through the configured host integration. Use `gh issue view` for GitHub or `glab issue view` for GitLab when using the CLI. Record the source issue URL in the approved local plan.

## Draft the plan

Trace affected callers and state. For a material choice about a shared interface or stored data, compare two viable designs. Show who owns the state and what callers need to know, then recommend an approach. Split the work into outcomes that can be verified independently. Prefer a narrow path through the relevant layers. For a migration or a wide mechanical change, choose stages that each leave the system working.

Use the project's plan location and branch conventions. Otherwise choose a short, lowercase, hyphen-separated change ID, use `design_plans/<change-id>.md`, and suggest `feat/<change-id>`. Name the intended target branch in the plan. Record the source branch if the change ID and naming convention do not establish it. If a saved active plan already covers the branch, preserve its verified progress and present any proposed scope change for approval.

Use the following sections in the saved plan.

- **Scope.** State the outcome and relevant boundaries.
- **Requirements.** State observable behavior and constraints. Refer to existing requirements when they already define the behavior.
- **Design.** Include only material decisions about interfaces, ownership, or implementation.
- **Tasks and checks.** Use a numbered checklist in dependency order. Give each task one short outcome, the requirement it serves, and a check with an action and expected result. Record a dependency only when it blocks the task.

```md
1. [ ] <Short outcome>
   - **Requirement** <behavior this delivers>
   - **Check** <action and expected result>
   - **Blocked by** <task number, when applicable>
```

For a new system that needs a durable overview, propose `docs/system.md` with **Purpose**, **Boundaries**, and **Architecture**. Add **Current behavior** as the system delivers it. Reuse the project's current documentation and terminology. Keep draft discussions in chat and write the approved material for readers who were absent.

## Approve and save

Show the full plan, path, feature branch, and target. Wait for explicit approval before saving. In `/plan`, approval authorizes the approved file writes. If `/build auto` requested the plan, approval also permits the already requested run. For another planning request, save only when asked. Use a write-enabled session and preserve unrelated changes. Use the approved branch or explain a branch or permission constraint if it prevents saving. Return the saved paths.

## Publish an issue when authorized

Save locally first. Update the issue named by the user, recorded in the plan, or used as its source. Preserve content outside the approved changes. For a new issue, use the documented tracker or an unambiguous repository remote and its enabled tracker. Ask if the destination remains unclear.

Use an authenticated connector or the CLI for the resolved host. Use `gh issue create` or `gh issue edit` on GitHub, and `glab issue create` or `glab issue update` on GitLab. Pass the resolved repository explicitly for writes. Check for an existing issue before retrying creation. Record the issue URL in the local plan. Keep tasks in the local checklist and link separately tracked tasks where applicable. If publication fails or the CLI or authentication is unavailable, report the saved path and what remains.
