root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
git_vars=$(git rev-parse --local-env-vars)
while read -r name; do unset "$name"; done <<< "$git_vars"
unset GIT_TEMPLATE_DIR

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
export HOME="$work" GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null

fail() { echo "FAIL $1" >&2; exit 1; }

terminal_setup() {
  python3 - "$root/run.sh" "$@" > "$work/log" <<'PY'
import os, pty, subprocess, sys

master, slave = pty.openpty()
os.write(master, (sys.argv[2] + "\n").encode())
sys.exit(subprocess.run(["bash", sys.argv[1], *sys.argv[3:]], stdin=slave, stderr=subprocess.STDOUT, timeout=10).returncode)
PY
}
