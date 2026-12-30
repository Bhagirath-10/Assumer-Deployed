#!/usr/bin/env bash
# quiet <command...>: runs it and prints only what may be public: totals, names of failed tests, and after a failure
# the lines that name the error. Test runners, compilers and bundlers print source code around it, so nothing else is shown.
# quiet --show <command...>: also prints what a finished command said, for the release scripts' own short messages.
set -uo pipefail
show=no
if [ "${1:-}" = --show ]; then show=yes; shift; fi
log="$(mktemp)"
trap 'rm -f "$log"' EXIT
"$@" >"$log" 2>&1
code=$?
clean() { sed $'s/\x1b\\[[0-9;]*[A-Za-z]//g' "$log" | tr -d '\r'; }
clean | grep -aE '^ *[0-9]+ (pass|fail|skip|todo)$|^Ran [0-9]+ tests|^== [a-z/-]+$' || true
if [ "$code" -ne 0 ]; then
  clean | grep -aE '^\(fail\)' | cut -c1-200 | head -50 || true
  case "$*" in
    *test-group.sh*) ;;
    # Only the line that names the error: everything else in a build's output can hold source code.
    *) clean | grep -aE '^ *(error|Error|TypeError|fatal|npm error|npm ERR!|⨯|✘|×)[: ]' | grep -avE '[{};`]|=>' | cut -c1-200 | sort -u | head -10 || true ;;
  esac
  echo "::error::A step failed with exit code $code. The full output is not shown, because this log is public."
  exit "$code"
fi
if [ "$show" = yes ]; then clean | tail -60; fi
echo "ok"
