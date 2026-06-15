#!/usr/bin/env bash
# Test runner: sources lib.sh, executes every tests/test_*.sh, prints a summary,
# and exits non-zero if any assertion failed. No external deps beyond bash + jq.
set -u

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$TESTS_DIR/lib.sh"

QA_PASS=0
QA_FAIL=0

shopt -s nullglob
for t in "$TESTS_DIR"/test_*.sh; do
  printf '\n• %s\n' "$(basename "$t")"
  # Run in-process (not a subshell) so counters aggregate; isolate via functions.
  # shellcheck source=/dev/null
  . "$t"
done

printf '\n──────────────\n%d passed, %d failed\n' "$QA_PASS" "$QA_FAIL"
[ "$QA_FAIL" -eq 0 ]
