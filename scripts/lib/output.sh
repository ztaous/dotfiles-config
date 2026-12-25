bold=
green=
reset=
if [ -t 1 ] && [ "${TERM:-dumb}" != dumb ] && [ -z "${NO_COLOR:-}" ]; then
  bold=$'\033[1m'
  green=$'\033[32m'
  reset=$'\033[0m'
fi

setup_heading() {
  printf '%s%s%s\n\n' "$bold" "$1" "$reset"
}

setup_status() {
  printf '  %-22s %s%s%s\n' "$1" "$green" "$2" "$reset"
}

setup_finish() {
  if [ "$1" -eq 0 ]; then
    printf '\n%sSetup complete.%s\n' "$bold" "$reset"
  else
    printf '\nSetup failed.\n' >&2
  fi
  if [ -n "$next_steps" ]; then
    printf '\n%sRemaining setup%s%s\n' "$bold" "$reset" "$next_steps"
  fi
}
