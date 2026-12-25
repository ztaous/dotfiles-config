# Development workflow

The [six skills](README.md#skills) support anything from a quick fix to
a change that spans several sessions. Work normally stops at a local
commit for human review.

## From a question to a change

“Why does `Space ff` show files from other packages while I'm editing
this one?” has an answer in [Neovim's search settings](../nvim/README.md#navigation):
the Git root takes priority over a nested `package.json`. The explanation
stays in chat.

“Add a shortcut to search just the current package” asks for a change.
Once the key and behavior are clear, work can go straight to implementation.
In a nested package, the new shortcut should find only package files.
`Space ff` should still search the whole repository.

## Plans and branches

For a larger change, the proposal covers requirements and design together.
When the request is just for a plan, approval saves it without switching
branches. When the request includes implementation, approval also starts
the build.

Most decisions stay in chat. Requested plans, `/build auto` and work
across sessions use `design_plans/` in the original checkout. Git ignores
that directory locally, including `design_plans/archive/` for completed
plans. Project instructions and notes also stay private.

Implementation usually starts on a new branch. A small dotfile edit
can stay on `main`. Changes to linked settings can affect a running
session, so riskier edits get a separate checkout. Resuming work starts
with a check of the branch, commits and pending edits.

## Verification and review

`/test` includes local edits by default. The final checks run against the
exact commit, so an uncommitted fix can't hide a failure.

| Change | Review |
|---|---|
| Trivial correction | Self-review |
| Standard change | One independent reviewer |
| High risk, such as a data migration | Two independent reviewers with different priorities |

In [Neovim](../nvim/README.md#git-review), use `Space gP` to review the
current branch against its target. Use `Space gR` for unpushed work,
`Space gD` for local edits or `Space gd` for the current file. All include
local edits. For another checkout or an exact snapshot, use the reported
commits with `:Gitsigns diff <base>..<commit>` or `git diff <base> <commit>`.

Review covers the combined change. After a fix, run the affected checks.
Only new risks need another independent review.

## Publication

“Is this ready?” and `/ship check` give a local assessment. A request for
draft text stays in chat. Missing required reviews block publication.

“Open a draft pull request” prepares the same preview as `/ship` in OpenCode,
`/ship-change` in Claude Code or `$ship-change` in Codex. It shows the
destination, commits and full draft. A single approval can cover the
feature branch push and draft creation after review.

“Create this milestone and its issues” gives one preview of the milestone,
issue text and assignments. Approving the whole batch covers exactly those
actions. If something changes or a write fails, work stops with a report
of what succeeded and what remains. Changes to the proposal need approval.

Routine reads use dedicated CLI commands and fixed queries. The clients
can still prompt for general API calls, writes or sandbox access. A tool
prompt controls execution and cannot grant publication approval.

## Integration

“Fast-forward local main to this branch” leaves the remote untouched.
The agent shows both commits and any requested cleanup before approval.

“Merge this request and clean up” starts a [separate check](skills/ship-change/references/integration.md)
of the reviewed commits, required checks and branches. One integration
approval can cover the merge, local synchronization and removal of the
listed integrated branches. A changed branch stops the operation. Automated
merges require permission to advance the default branch to an exact reviewed
merge commit. Protected branches and host-only merges remain manual.

Fast-forwarding the default branch from another remote branch follows the
same approval process where repository policy permits it. Force pushes,
credential management, releases and deployments remain [manual](AGENTS.md#remote-actions).

## Inspiration

- [Addy Osmani](https://github.com/addyosmani/agent-skills) — incremental implementation and verification.
- [Matt Pocock](https://github.com/mattpocock/skills) — design questions and small, composable skills.
- [pstack](https://github.com/cursor/plugins/tree/main/pstack) — practical evidence and independent review.
