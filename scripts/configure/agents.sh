sync_skills() {
  local destination src

  for destination in .agents/skills .claude/skills; do
    for src in "$DOTFILES"/agents/skills/*/; do
      src=${src%/}
      link "agents/skills/${src##*/}" "$destination/${src##*/}"
    done
  done
}

claude_settings="$HOME/.claude/settings.json"
claude_rules="$DOTFILES/agents/claude/permissions.json"
opencode_dir="$HOME/.config/opencode"
opencode_settings="$opencode_dir/opencode.json"

agent_link() {
  [ "$2" -ef "$DOTFILES/$1" ] || moved_link "$1" "$2"
}

agents_linked() {
  agent_link agents/AGENTS.md "$opencode_dir/AGENTS.md" ||
    agent_link agents/AGENTS.md "$HOME/.claude/CLAUDE.md" ||
    agent_link agents/AGENTS.md "$HOME/.codex/AGENTS.md" ||
    agent_link agents/opencode/opencode.jsonc "$opencode_dir/opencode.jsonc" ||
    moved_link agents/opencode/permissions.json "$opencode_dir/opencode.jsonc" ||
    agent_link agents/codex/rules/dotfiles.rules "$HOME/.codex/rules/dotfiles.rules" ||
    agent_link agents/skills/build-change "$HOME/.agents/skills/build-change"
}

check_agent_settings() {
  local settings suffix
  for settings in "$claude_settings" "$opencode_settings" "$opencode_dir"/dotfiles-{temp,skills}; do
    check_parent "$settings"
    if [ -L "$settings" ] || { [ -e "$settings" ] && [ ! -f "$settings" ]; }; then
      echo "Expected a regular file at $settings. Move it aside before retrying." >&2
      return 1
    fi
    case "${settings##*/}" in
      dotfiles-temp) suffix='/opencode/*' ;;
      dotfiles-skills) suffix='/agents/skills/*' ;;
      *) continue ;;
    esac
    if [[ -s $settings && $(<"$settings") != /*"$suffix" ]]; then
      echo "Unexpected contents in $settings. Move it aside before retrying." >&2
      return 1
    fi
  done
}

opencode_path() (
  local file="$opencode_dir/dotfiles-$1" dir=$2 pattern= staged
  # OpenCode expands a missing file to an empty string. Keep the wildcard inside it.
  if [[ $dir == /* && $dir != *[\*\?\\]* && ! -L $dir ]]; then
    pattern="$dir/*"
  fi
  if [[ -f $file && $(<"$file") == "$pattern" ]]; then return; fi
  staged=$(mktemp "$file.XXXXXX")
  trap 'rm -f -- "$staged"' EXIT
  printf '%s' "$pattern" > "$staged"
  mv -f "$staged" "$file"
)

install_agent_settings() (
  local dst=$claude_settings staged temp=${TMPDIR:-${TMP:-${TEMP:-/tmp}}}
  check_agent_settings
  [[ $temp == /* ]] && temp=$(cd "$temp" 2>/dev/null && pwd -P) || temp=
  opencode_path temp "${temp:+$temp/opencode}"
  opencode_path skills "$DOTFILES/agents/skills"
  # OpenCode otherwise saves personal settings through the shared opencode.jsonc link.
  [ -e "$opencode_settings" ] || (set -C; printf '{}\n' > "$opencode_settings")
  remove_stale_links agents/skills .agents/skills
  remove_stale_links agents/skills .claude/skills
  remove_stale_links agents/opencode/commands .config/opencode/commands
  [ "$(path_id "$dst")" = "$claude_original" ] || { echo "Settings changed: $dst. Retry setup." >&2; exit 1; }
  if [ "$claude_action" = keep ]; then exit 0; fi
  staged=$(mktemp "$dst.XXXXXX")
  trap 'rm -f -- "$staged"' EXIT
  if [ -s "$dst" ]; then
    cp -p "$dst" "$staged"
    jq -es '.[0].permissions as $rules | .[1] | .permissions += $rules' "$claude_rules" "$dst" > "$staged"
  else
    cat "$claude_rules" > "$staged"
  fi
  mv -f "$staged" "$dst"
)

link_agents() {
  local src
  local commands=agents/opencode/commands
  local destination=.config/opencode/commands
  check_agent_settings
  claude_original=$(path_id "$claude_settings")
  claude_action=add
  if [ -s "$claude_settings" ]; then
    command -v jq >/dev/null || { echo 'Run ./run.sh packages first. Reading Claude settings requires jq.' >&2; return 1; }
    claude_action=$(jq -res '
      if length != 2 or (.[1] | type) != "object" then error("Expected one JSON object") end |
      .[0].permissions as $rules | .[1].permissions |
      if .allow == null and .ask == null and .deny == null then "add"
      elif {allow,ask,deny} == $rules then "keep" else "replace" end' "$claude_rules" "$claude_settings") ||
      { echo "Check jq and $claude_settings before retrying." >&2; return 1; }
    if [ "$claude_action" = replace ]; then conflicts+=("$claude_settings (permission lists only)"); fi
  fi
  link agents/AGENTS.md .codex/AGENTS.md
  link agents/AGENTS.md .claude/CLAUDE.md
  link agents/AGENTS.md .config/opencode/AGENTS.md
  link agents/skills/ship-change/scripts/agent-host-read .local/bin/agent-host-read
  link agents/skills/ship-change/scripts/agent-push .local/bin/agent-push
  for src in "$DOTFILES/$commands"/*.md; do
    link "$commands/${src##*/}" "$destination/${src##*/}"
  done
  link agents/opencode/opencode.jsonc .config/opencode/opencode.jsonc agents/opencode/permissions.json
  link agents/opencode/agents/reviewer.md .config/opencode/agents/reviewer.md
  link agents/opencode/agents/reviewer.md .config/opencode/agents/second-reviewer.md
  link agents/claude/agents/reviewer.md .claude/agents/reviewer.md
  link agents/codex/agents/reviewer.toml .codex/agents/reviewer.toml
  link agents/codex/rules/dotfiles.rules .codex/rules/dotfiles.rules
  sync_skills
}
