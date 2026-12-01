#!/usr/bin/env bash
# Phase 1 experiments: how the shell reads a line.
#
# Each demo prints the command as written, then what actually happened.
# Run from the repository root:   phase1/experiments.sh
#
# Note: `demo` uses eval so that each command line is shown exactly as typed
# and then expanded for real. That is fine for fixed strings written in this
# file; never eval data that comes from a user or a file.
#
# ShellCheck: the demo strings are single-quoted on purpose (SC2016) so they
# expand only inside eval, which also hides their variable uses (SC2034).
# shellcheck disable=SC2016,SC2034

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="$repo_root/bin:$PATH"

# A scratch directory with known files, so glob results are predictable.
lab="$(mktemp -d)"
trap 'rm -rf -- "$lab"' EXIT
cd "$lab" || exit 1
touch notes.md todo.md "my report.txt"

demo() {
  printf '\n$ %s\n' "$1"
  eval "$1"
}

section() { printf '\n## %s\n' "$1"; }

printf 'bash %s, running in a scratch dir containing: %s\n' \
  "$BASH_VERSION" "$(printf '[%s] ' *)"

section "1. Word splitting"
name="my report.txt"
demo 'args $name'
demo 'args "$name"'
demo "args '\$name'"

section "2. The empty string"
empty=""
demo 'args $empty'
demo 'args "$empty"'

section "3. Globbing"
demo 'args *.md'
demo 'args "*.md"'
demo 'args *.nomatch'
demo 'shopt -s nullglob; args *.nomatch; shopt -u nullglob'

section "4. Brace and tilde expansion"
demo 'args {a,b}{1,2}'
demo 'args file{1..3}.txt'
demo 'args ~ "~"'

section "5. Command substitution"
demo 'args $(ls)'
demo 'args "$(ls)"'

section "6. \"\$@\" versus \$*"
show_at() { args "$@"; }
# shellcheck disable=SC2048,SC2086  # unquoted $* is the point of this demo
show_star() { args $*; }
show_starq() { args "$*"; }
demo 'show_at   "a b" c'
demo 'show_star "a b" c'
demo 'show_starq "a b" c'

section "7. Exit statuses"
demo 'true; echo $?'
demo 'false; echo $?'
demo 'ls /nope 2>/dev/null; echo $?'
demo 'grep -q root /etc/passwd && echo found || echo missing'

section "8. Where commands come from"
demo 'type cd printf [ [[ ls args'

section "9. Shell variables vs. environment variables"
demo 'GREETING=hi; bash -c '\''echo "child sees: [$GREETING]"'\'''
demo 'export GREETING; bash -c '\''echo "child sees: [$GREETING]"'\'''
demo 'COLOR=blue bash -c '\''echo "one-shot: [$COLOR]"'\''; echo "afterwards: [${COLOR:-}]"'

section "10. A script cannot change its parent"
demo 'cd /; bash -c "cd /tmp && echo child is in: \$PWD"; echo parent is in: "$PWD"'
demo 'echo "cd /tmp" > "$lab/go.sh"; bash "$lab/go.sh"; echo ran: "$PWD"; source "$lab/go.sh"; echo sourced: "$PWD"'
