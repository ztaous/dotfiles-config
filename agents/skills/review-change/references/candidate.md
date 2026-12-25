# Candidate and target

How `review-change`, `test-change`, `build-change`, and `ship-change` pin what they work on.

- **Candidate:** the exact commit under review, test, or publication. Include working changes only when the user or caller asks. Stop if `git replace -l` lists replacements or `git rev-parse --git-path info/grafts` names a nonempty file. They can hide the history others receive.
- **Target:** for in-place edits, use the current branch and recorded start.
  Otherwise use the user's explicit target for this comparison or check:
  1. The target of the matching open request via [git-host](../../ship-change/references/git-host.md) when working with a host. Verify the source repository and branch.
  2. The approved branch and target in the active or archived plan, or the branch recorded at creation by `build-change`.
  3. The branch it was created from in the reflog. A creation entry of `HEAD` alone does not identify the parent. `branch.<name>.reviewTarget` is an editor preference only.

  Never infer an existing parent from the branch's own remote copy, a default branch or a preference. Ask when unclear or conflicting.
- **Base:** for in-place work, compare the recorded starting commit to the candidate. For local branches, use `git merge-base <local-target> <candidate>` without contacting a host. For publication, fetch the actual destination branch and compare its fetched tip. Never publish a request into the same branch.
- **Record** the target name and tip, the merge base, and the candidate commit. A new target tip can break compatibility even when the merge base is unchanged.
- **Diff:** use `git diff <base> <candidate>` for commits. For requested working changes, use the working tree procedure below instead. Report an empty comparison only after capturing the entire requested scope.

## Review evidence

Include small diffs in the brief. For large diffs or multiple reviewers,
share the same read-only file. From the repository root, create a private
directory with `mktemp -d .review.XXXXXXXX`. Save the complete output of
`git diff --no-ext-diff --no-textconv --no-color <base> <candidate>` there.
Check the command succeeded. Include the relative path and line count in
each brief. Reviewers can read the file in sections without shell access.

For local edits, capture and label staged (`git diff --cached <base> --`)
and unstaged (`git diff --`) changes separately with the same options.
For each untracked file in scope, append `git diff --no-index -- /dev/null <path>`
(exit 1 means differences). Record HEAD and the patch hash with `git hash-object`.
Repeat the capture after review. Discard stale results if either changed.
Identify this comparison as local; publication requires a committed candidate.

Reviewers must stay within the repository and must not run Git.
Compare source files only at the candidate revision. If the checkout differs,
provide the required versions separately. Never include credentials or private
planning material in a brief or patch. Report any omitted evidence. If the
file cannot be shared, supply the diff directly. Remove the temporary file
and directory after review, including on failure. Never stage them.
