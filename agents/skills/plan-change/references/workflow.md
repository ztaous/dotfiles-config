# Branches and private plans

For new work, verify the user's target or the project's established
development branch locally. Record its full commit ID. For existing work
recover the [original parent](../../review-change/references/candidate.md).
Ask if unclear.

## Storage

Git's private `info/exclude` excludes `/design_plans/` across this clone's
worktrees. Files stay in the checkout that holds them. After storage
approval, run the [helper](../scripts/workflow.sh) from that checkout:

```sh
bash "<plan-change>/scripts/workflow.sh" prepare
```

Replace `<plan-change>` with this skill's directory. Verify the active and
archive paths with `git check-ignore` and `git ls-files`. Both must be ignored,
untracked and safe to write. Stop on a conflict or helper failure. Keep the
original checkout and update the plan there even when building elsewhere.

## Branch changes

Routine personal dotfile edits on `main` and explicitly requested in-place
edits stay on the current branch. Isolate risky changes to installed settings.

Run `bash "<plan-change>/scripts/workflow.sh" guard <incoming-branch> <expected-tip>`
with full commit IDs:

- Before creating a branch, check the parent against the approved start
  or its verified current tip for unplanned work. If the approved start
  moved, stop and show the revised proposal for approval.
- Before switching or merging, check the incoming local branch against
  its verified current tip, including when resuming planned work.
- For a fetched commit without an incoming local branch, verify its full
  ID against the expected remote tip and run
  `bash "<plan-change>/scripts/workflow.sh" guard-commit <id>`.
  Merge only that exact commit.

The helper checks `design_plans/`. Check other private paths directly
against the incoming tree, including case differences. Stop on a collision
or failed check.

At implementation, create one branch per reviewable outcome, usually
`<type>/<change-id>`. Name the parent so Git records it in the reflog:
`git switch --no-overwrite-ignore -c <branch> <target>`. For isolation,
use `git worktree add -b <branch> <path> <target>` and enter that checkout.
Verify the path, branch and starting commit before editing. Protect local edits.

Use `--no-overwrite-ignore` for switches and merges. Recheck private paths
after switching. For updates merge the verified parent tip only after the
guard passes. The flag alone cannot protect a divergent merge. Resolve
conflicts, report each resolution and run checks. Leave contradictory
changes unresolved and ask.

## Corrections

Use ordinary follow-up commits on pushed branches. Only fold a fix into
its original commit when the entire range is verified unpublished, linear
and in scope. With a clean tree after `git commit --fixup <commit>`, run
`GIT_SEQUENCE_EDITOR=: git -c rebase.updateRefs=false rebase -i --autosquash <base>`.
Preserve signing and verify the resulting tree and signatures. If unsure,
commit normally.
