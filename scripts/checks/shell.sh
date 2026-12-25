#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
. "$root/scripts/lib/checks.sh"
export HISTFILE="$HOME/.bash_history"
echo first > "$HISTFILE"
bash "$root/run.sh" bash >/dev/null
bash --noprofile --norc -ic '
  source ~/.bash_profile
  first=$PATH
  source ~/.bash_profile
  [[ $PATH == "$first" ]] || { echo "Login changed PATH twice"; exit 1; }
  history -c
  history -r
  echo other >> "$HISTFILE"
  history -s local
  sync_history
  history
' </dev/null > "$work/history" 2>"$work/log" || { cat "$work/history" "$work/log"; exit 1; }
[[ $(awk '{print $2}' "$work/history") == $'first\nother\nlocal' ]] ||
  { echo 'Shell history missed or duplicated a command'; exit 1; }
echo 'Bash login and shared history OK'
