#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

if ! command -v opencode >/dev/null 2>&1 && ! command -v npm >/dev/null 2>&1; then
  echo "Agent setup requires npm to install OpenCode. Run ./run.sh packages or install Node.js and npm." >&2
  exit 1
fi
if ! command -v claude >/dev/null 2>&1 || ! command -v codex >/dev/null 2>&1; then
  if ! command -v curl >/dev/null 2>&1; then
    echo "Agent setup requires curl to install Claude Code or Codex CLI. Install curl and rerun ./run.sh agents." >&2
    exit 1
  fi
  download_dir=$(mktemp -d)
  trap 'rm -rf -- "$download_dir"' EXIT
fi

if ! command -v opencode >/dev/null 2>&1; then
  echo "  Installing OpenCode"
  npm install --global --prefix "$HOME/.local" --allow-scripts=@opencode/cli @opencode/cli
fi
if ! command -v claude >/dev/null 2>&1; then
  echo "  Installing Claude Code"
  curl -fsSL https://claude.ai/install.sh -o "$download_dir/claude.sh"
  bash "$download_dir/claude.sh" stable
fi
if ! command -v codex >/dev/null 2>&1; then
  echo "  Installing Codex CLI"
  curl -fsSL https://chatgpt.com/codex/install.sh -o "$download_dir/codex.sh"
  CODEX_NON_INTERACTIVE=1 CODEX_INSTALL_DIR="$HOME/.local/bin" sh "$download_dir/codex.sh"
fi

for agent in opencode claude codex; do
  command -v "$agent" >/dev/null || { echo "Agent setup could not find $agent on PATH." >&2; exit 1; }
done
opencode --version >/dev/null || { echo "Agent setup found OpenCode, but it could not run." >&2; exit 1; }
