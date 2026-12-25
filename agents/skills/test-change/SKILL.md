---
name: test-change
description: Verify a commit, working changes or specific behavior. Use for standalone testing and checks during development or publication. Report failures to the builder.
---

# Verify the requested result

Record the commit, scope and initial working state.

- **Working changes (default):** test the current checkout, including local
  edits. State which changes the results cover.
- **Exact commit:** if HEAD differs or local files could affect the result,
  use `git worktree add --detach <temp-dir> <commit>`. Never discard edits.

Run untrusted code only in isolation or rely on trusted hosted checks.
A separate worktree alone does not isolate execution.

## Select checks

Use the project's existing checks. Run focused tests during development
and the full relevant suite before handoff.

- Check each expected result through the interface callers use. Exercise
  affected callers and behavior that must stay the same.
- Try interface changes through real user interactions when available.
- Check scripts and configuration through their entry points with disposable
  settings. A temporary check often suffices for routine configuration.
  Verify examples, links and documented commands.
- For performance claims record baseline, conditions and measured change.

Reuse a result only for matching files, working changes, environment and
other relevant inputs. For different commits verify an empty comparison
before reusing results. For hosted checks use [host operations](../ship-change/references/git-host.md).

## Report evidence

Record what ran, what it proves and any failure or missing prerequisite.
Identify reused results and their source. Distinguish a simulated interface
from a live test. Report unavailable checks as unverified.

Clean up temporary outputs and worktrees even on failure. Verify the original
working state is intact. Leave fixes to `build-change`.
