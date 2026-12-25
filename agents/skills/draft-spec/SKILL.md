---
name: draft-spec
description: Clarify an idea, ticket or proposed system with the user. Use when the desired outcome is unclear. Skip for a well-defined fix or a request to explain existing behavior.
---

# Define the outcome

Keep exploration in chat. A discussion does not authorize implementation.

Start with the problem. What should change for the user or caller?
What must keep working? Check the code, tests and project constraints.
For tickets, read the [issue and relevant discussion](../ship-change/references/git-host.md),
including linked requirements. Flag missing or conflicting evidence.

## Resolve uncertainty

- Check if existing functionality or a smaller change solves the problem.
- Use a concrete example to expose a consequential choice. Recommend an
  answer and explain the tradeoff. Investigate technical facts yourself.
- Carry settled decisions forward. Group and number independent questions.
  Wait for answers before asking dependent ones. Stop once the outcome
  and how to verify it are clear.

For a new system, establish its purpose and boundaries first. Separate
independent capabilities. Discuss a private roadmap if dependencies or
milestones matter. Detail only the next reviewable outcome.

## Hand off

Summarize the outcome, exclusions and open decisions. Keep issue references
and examples that resolve ambiguity. For substantial work, preserve or assign
requirement IDs. Give each requirement an observable result and its source:
a ticket, user decision or existing behavior. Flag any unmet criteria.

For discussion alone, stop here. Otherwise return the agreed scope to the
calling skill. Combine requirements and design in one approval by default.
