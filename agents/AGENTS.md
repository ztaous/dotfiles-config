# Development Guidelines

## Work

- Treat planning, standalone review, explanation, and diagnosis as read-only. Approval in `/plan` or `/build auto` authorizes saving the agreed plan and approved docs. In `/build auto`, it also authorizes starting the build.
- Edit files within the authorized scope. Use `build-change` for implementation, follow project rules, resolve routine decisions, and reuse existing code, tools, and dependencies.
- Add comments only when required or when they explain an essential reason or constraint. Remove temporary files and debug output created for the task.

## Verification and reporting

- Run relevant project checks for implementation, verification, and publication readiness. In a standalone review, use available evidence and report any checks still needed.
- Lead with the outcome and report results and verification gaps. Use concise, neutral language in reports and documentation. Keep conversation history in chat.

## Git and publication

- `/build` authorizes local commits for the requested work. `/build auto` authorizes local commits for the approved plan. Outside those commands, commit only when explicitly asked. When the user will commit, provide scoped `git add` and `git commit` commands.
- Default to one short, plain Conventional Commit title, an empty body, and no optional trailers. The target project’s contribution and disclosure requirements take precedence.
- Obtain separate approval for the exact reviewed commit and the requested actions before pushing or opening or updating a pull or merge request. The user handles merging and tagging. Deployment and remote issue changes require explicit authorization.
