# Agents

Shared agent configuration and a software development workflow for OpenCode.

## Setup

Run `./run.sh agents` from the root of the repository. Setup installs OpenCode, Claude Code, and Codex CLI if they are missing. Installing OpenCode requires `npm`. Installing Claude Code or Codex CLI requires `curl`.

| Configuration | Location |
|---|---|
| Shared instructions | `~/.config/opencode/AGENTS.md`, `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md` |
| OpenCode commands | `~/.config/opencode/commands/` |
| OpenCode reviewer | `~/.config/opencode/agents/reviewer.md` |
| Skills | `~/.agents/skills/`, `~/.claude/skills/` |

These links apply across projects. Setup backs up existing files at the paths it replaces. The reviewer profile uses OpenCode v2 permissions. Rerun `./run.sh agents` after adding or removing a command or skill.

Workstation setup includes agent setup and installs `gh` and `glab` where available.

## OpenCode commands

Run `opencode` from the project repository. This repo adds the following commands.

| Command | Result |
|---|---|
| `/spec` | Refine an idea into agreed requirements in chat. |
| `/plan` | Propose the approach and tasks. Save the plan after approval. |
| `/build` | Implement, verify, and review one planned task or direct change. |
| `/build auto` | Complete an approved plan. If needed, propose a plan and wait for approval. |
| `/test` | Run the applicable checks on the worktree or a named revision. |
| `/review` | Review the current branch against its target and report findings in chat. |
| `/ship` | Check the committed changes and draft a PR or MR. Publish after separate approval. |

For a planned feature, start with `/spec` and continue with `/build auto` once the requirements are clear. Use `/plan` to save the plan separately or `/build` to work through it one task at a time. For a direct change, pass the request to `/build`. After reviewing the finished diff, use `/ship` to prepare publication.

On an existing branch, call `/test`, `/review`, or `/ship` directly. These commands work without a saved plan or a PR or MR URL.

See [WORKFLOW.md](WORKFLOW.md) for the plan format, review procedure, and approval rules.
