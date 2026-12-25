# Coding agents

OpenCode, Claude Code and Codex share [one set of guidelines](AGENTS.md)
and six skills. The [development workflow](WORKFLOW.md) stays the same
across clients, from discussing a change to reviewing the local commit.

## Skills

Most work starts with a plain request. Each skill also has a shortcut.
For example, [OpenCode](opencode/commands/) uses `/review`, Claude Code
uses `/review-change` and Codex uses `$review-change`.

| Skill | OpenCode | Result |
|---|---|---|
| [draft-spec](skills/draft-spec/SKILL.md) | `/spec` | Requirements agreed in chat |
| [plan-change](skills/plan-change/SKILL.md) | `/plan` | A plan saved privately on approval |
| [build-change](skills/build-change/SKILL.md) | `/build` | A local commit with tests and review results |
| [test-change](skills/test-change/SKILL.md) | `/test` | Check results for local edits or a specific commit |
| [review-change](skills/review-change/SKILL.md) | `/review` | Findings against the target branch |
| [ship-change](skills/ship-change/SKILL.md) | `/ship` | A preview of requested tracker, publication or integration actions |

For an approved plan, `/build task 2` covers just the second task and
`/build auto` covers all remaining tasks. `/ship check` reports readiness
without [publishing](WORKFLOW.md#publication).
Plain requests such as “open a draft pull request” and “create these
issues” start the same preview process.

## Configuration

| Client | Instructions | Permissions | Reviewers |
|---|---|---|---|
| OpenCode | `~/.config/opencode/AGENTS.md` | [`opencode.jsonc`](opencode/permissions.json) | [reviewer.md](opencode/agents/reviewer.md), `second-reviewer.md` |
| Claude Code | `~/.claude/CLAUDE.md` | [`settings.json`](claude/permissions.json) | [reviewer.md](claude/agents/reviewer.md) |
| Codex | `~/.codex/AGENTS.md` | [`rules/dotfiles.rules`](codex/rules/dotfiles.rules) | [reviewer.toml](codex/agents/reviewer.toml) |

Permission paths are relative to the directory containing each client's
instructions. Reviewer files live in its `agents/` subdirectory.
The skill directories are `~/.agents/skills/` and `~/.claude/skills/`.
OpenCode also has commands in `~/.config/opencode/commands/`.

### OpenCode settings

Personal settings live in `~/.config/opencode/opencode.json`. The linked
`opencode.jsonc` takes precedence where the two files overlap.

Both reviewers use the same model in separate sessions by default.
`agents.second-reviewer.model` in `opencode.json` accepts a model ID
from `/models`. The selected provider receives the review material.

## Setup

`./run.sh agents` installs the three clients and configures them across
projects. [Core setup](../README.md#setup) supplies npm, curl, jq and
`~/.local/bin` on `PATH`.

The replacement prompt includes any conflicting Claude Code permissions.
Approval **replaces the `allow`, `ask` and `deny` lists** in
`~/.claude/settings.json`. Other settings stay intact.

In `opencode`, `/connect` signs in to a provider and `/models` opens the
model picker. [GitHub and GitLab sign-in](../git/README.md#optional-command-line-sign-in)
is separate.

After updating an existing installation, `./run.sh refresh` links two
commands in `~/.local/bin` and updates the permission lists.
[agent-host-read](skills/ship-change/scripts/agent-host-read) runs fixed GitHub
and GitLab queries. [agent-push](skills/ship-change/scripts/agent-push) checks
the destination and commits before an approved push. Agents use these
commands internally. Your own Git commands stay the same.

Client rules cover common command forms. Codex matches literal prefixes,
so options before a Git command can fall outside its rules.
