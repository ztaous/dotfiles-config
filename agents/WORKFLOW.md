# Development workflow

The [agents README](README.md) covers setup and the command list. This guide follows a change from the first discussion through review and publication.

## Plan a change

1. **Set the requirements.** Describe the feature or new system in chat with `/spec`. Work through the open decisions until the expected behavior and scope are clear.
2. **Approve the plan.** `/plan` shows the approach, tasks, checks, and target branch. Approval saves the plan. Review what each task delivers and how to tell whether it works.
3. **Start the build.** Use `/build` to complete and review one task at a time. Use `/build auto` to complete an approved plan in one run. If a plan still needs approval, `/build auto` pauses there before starting.

For a small change with clear requirements, give the request directly to `/build`.

### What the project keeps

| Document | Purpose |
|---|---|
| `design_plans/<change-id>.md` | The approved scope, requirements, design decisions where needed, and tasks with checks. The default branch name is `feat/<change-id>`, using a short lowercase name with hyphens. |
| `docs/system.md` | Optional overview of a new system’s purpose, boundaries, architecture, and current behavior. |
| Project `AGENTS.md` | Recurring project rules or check commands that an agent would otherwise miss. |

Use existing project paths and docs where they fit. Keep current requirements with the code and tests. Completed plans move to `design_plans/archive/`.

Brainstorms and draft discussions stay in chat. Saved docs describe agreed behavior in plain technical language and retain the rationale needed to maintain the project.

### Publish an issue

The plan is saved locally first. Issue publication requires an explicit request. Once published, the issue is linked from the plan.

## Build and review

The build runs the relevant project checks and prepares a diff for review. `/build` can create local commits for the requested work. `/build auto` can commit the tasks in an approved plan. The [shared instructions](AGENTS.md) define commit format and authority.

| Change | Review |
|---|---|
| Trivial, low-risk edit | The build session checks the diff. |
| Typical change | One independent reviewer checks behavior and code quality. |
| Substantive change | Two independent reviewers work in parallel. One checks behavior and tests, and the other checks code quality and project standards. |

A specific risk can warrant a specialist in architecture and compatibility, security and privacy, or UX and accessibility, even for a small change. Review includes unnecessary workarounds, comments, dependencies, and stray files.

The build report identifies the commit or worktree and includes a diff command, check results, and anything still unverified. Review the finished diff and run any manual checks before approving publication. Use `/test` to rerun project checks. To review an existing branch, check it out and run `/review`. If the target branch is unclear, the reviewer asks for it.

## Prepare a pull or merge request

Run `/ship` on the committed branch. It reports readiness for the requested action and drafts the description with the summary, major changes, and test results. It flags anything still pending, such as required checks.

Pushing and opening or updating a PR or MR require separate approval for the exact reviewed commit. If that commit changes, review the updated diff before approving publication. The user handles merging and tagging, and deployment requires separate approval. The draft can also be used in the browser.

## References

The workflow draws on [Addy Osmani’s agent skills](https://github.com/addyosmani/agent-skills), [Matt Pocock’s skills](https://github.com/mattpocock/skills), and [pstack](https://github.com/cursor/plugins/tree/main/pstack).
