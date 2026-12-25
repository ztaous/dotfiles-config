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

`/test` includes local edits by default. Before handoff, the agent checks
that the results cover the committed change. For the search shortcut,
that means trying both shortcuts from a nested package.

The agent can review its own fix when the impact is limited and well
covered. A substantial change or uncertainty about the effects calls for
an independent reviewer. High-risk changes, such as a data migration,
get two reviewers with different priorities.

In [Neovim](../nvim/README.md#git-review), use `Space gP` to review the
current branch against its target. Use `Space gR` for unpushed work,
`Space gD` for local edits or `Space gd` for the current file. All include
local edits. For another checkout or an exact snapshot, use the reported
commits with `:Gitsigns diff <base>..<commit>` or `git diff <base> <commit>`.

Review covers the whole change. After a correction, the agent reruns
affected checks. Only new risks need another independent review.

## Publication

“Is this ready?” and `/ship check` give a local assessment. A request for
draft text stays in chat. Publication waits for the required reviews.

“Push this branch” previews the destination and commits. “Open a draft
pull request” adds the full draft to the preview. After review, you can
approve both together. With no arguments, `/ship` in OpenCode,
`/ship-change` in Claude Code and `$ship-change` in Codex preview both.

You can also approve related changes together, such as a milestone and
its issues. If anything changes or fails, the agent reports what went
through and asks before proceeding. A tool prompt only grants access.

## Integration

“Fast-forward local main to this branch” leaves the remote untouched.
“Push main” previews a direct fast-forward to the reviewed local commit.

[Integration](skills/ship-change/references/integration.md) needs separate
approval. The preview shows the branches, commits, checks and any cleanup
you asked for. For example, “Merge this request and clean up” can cover
the merge, updating local `main` and deleting the merged branches.

Protected branches, host-only merges, force pushes, credential management,
releases and deployments remain [manual](AGENTS.md#remote-actions).

## Inspiration

- [Addy Osmani](https://github.com/addyosmani/agent-skills) — incremental implementation and verification.
- [Matt Pocock](https://github.com/mattpocock/skills) — design questions and small, composable skills.
- [pstack](https://github.com/cursor/plugins/tree/main/pstack) — practical evidence and independent review.
