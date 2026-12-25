# Issue format

An issue describes the outcome people need to track. Several changes can
contribute to one issue. Use the project's template when it has one.

- Reuse a matching issue. Summarize the agreed public requirements, keeping stable IDs. Leave private context, design, tasks and status in the plan.
- Write it as an ordinary issue for its readers. Do not mention agents, skills, or the plan file.
- Use unticked checkboxes for new requirements. Preserve existing text, IDs, checked items and requirements outside this change.
- For draft-only requests return text in chat. Before each creation or edit, including ticking verified items, show the repository, issue or proposed title and exact change. Wait for separate approval. Recheck the issue before applying edits.

## Feature

Split **Overview** into **Why** and **Summary** only when each adds distinct
information. Include **Scope** only when the boundaries need clarification.

```md
## Overview
<who needs the change, why, and the intended outcome>

## Scope
- Included: <what this covers>
- Not included: <what it leaves out>

## Requirements
- [ ] R1: <observable behavior or constraint>
```

## Bug

Include **Environment** only when the platform or version affects reproduction.

```md
## Problem
<what goes wrong, in one sentence>

## Environment
<relevant operating system, application or dependency versions>

## Steps to reproduce
1. <step>

## Expected
<what should happen>

## Actual
<what happens instead>

## Requirements
- [ ] R1: <the behavior once fixed>
```
