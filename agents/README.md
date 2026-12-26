# Coding agents

OpenCode, Claude Code and Codex share six skills and a common set of
[development guidelines](AGENTS.md). The [workflow guide](WORKFLOW.md)
follows a change from the initial request through review and publication.

## Setup

The [workstation installation](../README.md#setup) includes all three
clients. To add them to the default installation, run:

```sh
./run.sh agents
```

Setup installs missing clients and applies the configuration across
projects. It expects `XDG_CONFIG_HOME` to be unset or point to `~/.config`.
The default installation provides npm, curl and jq and adds `~/.local/bin`
to `PATH`.

When Claude Code has conflicting permissions, setup asks before replacing
the `allow`, `ask` and `deny` lists in `~/.claude/settings.json`. Other
settings stay intact.

In OpenCode, use `/connect` to sign in to a provider and `/models` to
select a model. For work with issues and pull or merge requests, see
[GitHub and GitLab sign-in](../git/README.md#optional-command-line-sign-in).

## Skills

Each client can select a skill from a plain request or run it by name.
For example, the command for a branch review is `/review` in OpenCode,
`/review-change` in Claude Code and `$review-change` in Codex.

| OpenCode | Skill | Purpose |
|---|---|---|
| `/spec` | [draft-spec](skills/draft-spec/SKILL.md) | Clarify requirements |
| `/plan` | [plan-change](skills/plan-change/SKILL.md) | Propose a design and save an approved plan privately |
| `/build` | [build-change](skills/build-change/SKILL.md) | Implement, verify and commit a change locally |
| `/test` | [test-change](skills/test-change/SKILL.md) | Check local edits or a specific commit |
| `/review` | [review-change](skills/review-change/SKILL.md) | Review a branch or a specific diff |
| `/ship` | [ship-change](skills/ship-change/SKILL.md) | Check readiness or preview a publication, issue update or merge |

For an approved plan, `/build task 2` runs just the second task and
`/build auto` completes the remaining tasks. `/ship check` reports
readiness. On a feature branch, `/ship` alone previews a push and a draft
pull or merge request.

## Configuration

The installer links skills into `~/.agents/skills/` and `~/.claude/skills/`.
OpenCode also loads [commands](opencode/commands/) from `~/.config/opencode/commands/`.
The paths below are relative to each client's configuration directory.

| Directory | Instructions | Permissions | Reviewer |
|---|---|---|---|
| `~/.config/opencode/` | `AGENTS.md` | [opencode.jsonc](opencode/opencode.jsonc) | [agents/reviewer.md](opencode/agents/reviewer.md) |
| `~/.claude/` | `CLAUDE.md` | [settings.json](claude/permissions.json) | [agents/reviewer.md](claude/agents/reviewer.md) |
| `~/.codex/` | `AGENTS.md` | [rules/dotfiles.rules](codex/rules/dotfiles.rules) | [agents/reviewer.toml](codex/agents/reviewer.toml) |

### OpenCode models

Local preferences go in `~/.config/opencode/opencode.json`. The shared
`opencode.jsonc` takes precedence where the files overlap.

For changes that need two reviewers, OpenCode runs separate sessions using
the same model by default. To use a different model for the second review,
set `agents.second-reviewer.model` in `opencode.json` to an ID from
`/models`. The selected provider receives the review material.

### Permissions and updates

The clients use [agent-host-read](skills/ship-change/scripts/agent-host-read)
for common GitHub and GitLab queries and [agent-push](skills/ship-change/scripts/agent-push)
to check the destination and commits before a push.

Permission rules control which commands a client can run. Publishing a
change requires explicit approval of the preview.

Codex matches literal prefixes, so a Git option placed before the
subcommand can change which rule applies. `./run.sh test` checks these
rules when Codex is installed. Reviewer instructions alone do not enforce
a read-only sandbox in Codex.

After an [update](../README.md#updates), `./run.sh refresh` reapplies
Claude Code's permission lists and restores the links to both commands
in `~/.local/bin`. Use `opencode reload` to apply the new settings to a
running OpenCode service.
