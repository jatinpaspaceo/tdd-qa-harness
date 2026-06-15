#!/usr/bin/env bash
# Shared test helpers for the tdd-qa-harness shell test suite.
# Sourced by tests/run.sh before each test_*.sh file runs.

# Resolve repo paths relative to this file so tests are CWD-independent.
TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$TESTS_DIR/.." && pwd)"
PLUGIN_DIR="$REPO_DIR/plugins/tdd-qa-harness"
export TESTS_DIR REPO_DIR PLUGIN_DIR

# Counters are kept in the environment so run.sh can aggregate across files.
: "${QA_PASS:=0}"
: "${QA_FAIL:=0}"

_qa_ok()   { QA_PASS=$((QA_PASS + 1)); printf '  \033[32mok\033[0m   %s\n' "$1"; }
_qa_bad()  { QA_FAIL=$((QA_FAIL + 1)); printf '  \033[31mFAIL\033[0m %s\n' "$1"; }

assert_eq() {        # assert_eq "<label>" "<expected>" "<actual>"
  if [ "$2" = "$3" ]; then _qa_ok "$1"
  else _qa_bad "$1"; printf '       expected: %s\n       actual:   %s\n' "$2" "$3"; fi
}

assert_contains() {  # assert_contains "<label>" "<haystack>" "<needle>"
  case "$2" in
    *"$3"*) _qa_ok "$1" ;;
    *) _qa_bad "$1"; printf '       missing substring: %s\n' "$3" ;;
  esac
}

assert_not_contains() {  # assert_not_contains "<label>" "<haystack>" "<needle>"
  case "$2" in
    *"$3"*) _qa_bad "$1"; printf '       unexpected substring present: %s\n' "$3" ;;
    *) _qa_ok "$1" ;;
  esac
}

# make_project '<qa-harness.json contents or empty>' [changed_file]
# Builds a throwaway git repo (a fake consuming project) and echoes its path.
# - If config is non-empty, writes it to qa-harness.json at the project root.
# - changed_file defaults to app/Example.php; it is created+left untracked so
#   watch-matching has something to detect.
make_project() {
  local config="$1"
  local changed="${2:-app/Example.php}"
  local dir
  dir="$(mktemp -d)"
  ( cd "$dir" \
      && git init -q \
      && git config user.email t@t.test \
      && git config user.name t \
      && git commit -q --allow-empty -m init )
  if [ -n "$config" ]; then
    printf '%s' "$config" > "$dir/qa-harness.json"
  fi
  mkdir -p "$dir/$(dirname "$changed")"
  printf '<?php\n' > "$dir/$changed"
  printf '%s' "$dir"
}
