---
name: test-change
description: Verify a commit, working changes or specific behavior. Use for standalone testing and checks during development or publication. Report failures to the builder.
---

# Verify the requested result

Record the commit, scope and initial working state.

- **Working changes (default):** test the current checkout, including local
  edits. State which changes the results cover.
- **Exact commit:** use the current checkout if HEAD matches and local files
  cannot affect the result. Otherwise use `git worktree add --detach <temp-dir> <commit>`.
  Preserve local edits.

Run untrusted code only in isolation or rely on trusted hosted checks.
A separate worktree alone does not isolate execution.

## Select checks

Use the project's existing checks. A focused regression test can cover
a local fix. Widen coverage for shared behavior, uncertain effects or
costly failures. Run the full suite when required.

- Check each expected result through the interface callers use. Exercise
  affected callers and behavior that must stay the same.
- Try interface changes through real user interactions when available.
- Check scripts and configuration through their entry points with disposable
  settings. A temporary check often suffices for routine configuration.
- Check changed prose for accuracy. Verify affected links, examples and
  commands. Walk through any procedure that changed.
- For performance claims record baseline, conditions and measured change.

Reuse a result only if the environment matches and the diff is empty for
all inputs to that check, including tests, dependencies and configuration.
Run commit-specific checks on the exact commit. Rerun affected checks on
request, when inputs change or when unsure. For hosted checks use
[host operations](../ship-change/references/git-host.md).

## Report evidence

Report what the checks proved, failures and gaps. Identify reused results
and their source. Distinguish simulations from live tests.

Clean up temporary outputs and worktrees even on failure. Verify the original
working state is intact. Leave fixes to `build-change`.
