#!/usr/bin/env bash
# quiet <command...>: runs it and prints only what may be public: totals, names of failed tests, and after a failure the
# last lines without source code (test runners and compilers print the code around an error).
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
    *) clean | grep -avE '^ *[0-9]+ \||^ *\^|^ *at |^[-+] |^ *(import|export|const|let|return|function|if|await) ' | tail -30 | cut -c1-240 || true ;;
  esac
  echo "::error::A step failed with exit code $code. The full output is not shown, because this log is public."
  exit "$code"
fi
if [ "$show" = yes ]; then clean | tail -60; fi
echo "ok"
