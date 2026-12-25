---
name: draft-spec
description: Clarify an idea, ticket or proposed system with the user. Use when the desired outcome is unclear. Skip for a well-defined fix or a request to explain existing behavior.
---

# Define the outcome

Keep exploration in chat. A discussion does not authorize implementation.

Start with the problem. What can the user do after this change?
Check existing behavior, tests and constraints. For tickets, read the
[issue and relevant discussion](../ship-change/references/git-host.md).
Flag unavailable or conflicting evidence.

## Resolve uncertainty

- Check if existing functionality or a smaller change solves the problem.
- Use a concrete example to expose a consequential choice. Recommend an
  answer and explain the tradeoff. Investigate technical facts yourself.
- Group related questions. Wait for decisions before asking dependent ones.
  Stop asking once the outcome and its acceptance check are clear.

For a new system, establish its purpose and boundaries first. Separate
independent capabilities. Discuss a private roadmap if dependencies or
milestones matter. Detail only the next reviewable outcome.

## Hand off

Summarize the outcome, exclusions and unresolved decisions. Keep useful
examples and existing issue identifiers. For discussion alone, stop.
Otherwise return the decisions to `build-change` or `plan-change`.
Review requirements and design together unless the user asks to settle
requirements separately.
