# Development workflow

The [six skills](README.md#skills) can be used independently. Questions,
tests and reviews leave the code unchanged. Implementation normally ends
with a local commit for review.

## Example: search within a package

Consider a repository with two packages, `web` and `api`, each with its
own `package.json`. [Neovim's file search](../nvim/README.md#navigation)
starts at the Git root, so `Space ff` finds files in both packages.

Suppose the goal is to add a second shortcut, `Space fp`, for the current
package. It would search from the nearest directory containing `package.json`
and fall back to the file's directory outside a package. `Space ff` would
keep its existing behavior.

## Planning and resuming work

With the shortcut and fallback defined, implementation can start directly.
For larger changes, a plan records the requirements, design and progress.
Approval saves the plan. Work begins on approval if the request also
includes implementation.

Implementation usually starts on a feature branch. A small dotfile edit
can stay on `main`. For changes that could disrupt a running editor, a
separate checkout keeps the installed configuration intact during testing.

The original checkout holds the plans in `design_plans/`, a directory
excluded from Git locally. When work resumes, the agent checks the plan
against the branch, commits and pending edits. Completed plans move to
`design_plans/archive/`.

## Verification and review

With a file open in `web`, the proposed `Space fp` should find files only
in `web`, while `Space ff` should still find files in both packages. From a
file outside either package, `Space fp` should search just that file's directory.

`/test` includes local edits by default. Before handing over a commit,
the agent checks that the results cover the committed change.

Self-review is enough for a localized, low-risk change with clear effects
and adequate tests. Substantial or uncertain changes call for one independent
reviewer. High-risk changes, such as a data migration, call for two.
Only new risks warrant another independent review after a fix.

To inspect the branch in [Neovim](../nvim/README.md#git-review), use
`Space gP` and select its target. To see the exact change covered by the
tests, use `:Gitsigns diff <base>..<commit>` or `git diff <base> <commit>`.

## Publication

`/ship check` assesses the local commits, tests and reviews. A draft
description can be prepared without opening a pull or merge request.

To publish the package search change, `/ship` previews the feature branch
push and the draft pull request together. The preview includes the
destination, branches, commits and full text. After review, one approval
can cover both steps. If the push succeeds but the draft fails, work stops
and a revised preview covers only the remaining step.

For issues, the preview includes the title and public requirements.
Private plans and notes stay local.

## Integration

Merging a reviewed request needs separate approval. The preview includes
the merge commit, any requested update to local `main` and the branches
selected for cleanup. Protected branches and projects that require merging
through the hosting service need a manual merge.

A [local fast-forward](skills/ship-change/references/integration.md) updates
only the local branch. Where the project permits direct pushes to `main`,
the remote branch can then advance to the reviewed commit. Both operations
require integration approval.

The [remote action policy](AGENTS.md#remote-actions) lists operations that
remain manual, including force pushes, releases and deployments.

## Inspiration

- [Addy Osmani](https://github.com/addyosmani/agent-skills) — incremental implementation and verification.
- [Matt Pocock](https://github.com/mattpocock/skills) — design questions and small, composable skills.
- [pstack](https://github.com/cursor/plugins/tree/main/pstack) — practical evidence and independent review.
