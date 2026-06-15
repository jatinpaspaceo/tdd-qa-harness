#!/usr/bin/env bash
# tdd-qa-harness — shared helpers, sourced by hooks/scripts/verify.sh,
# scripts/run-gates.sh, and the test suite. No side effects on source.

# Resolve the consuming project's root:
#   1. $CLAUDE_PROJECT_DIR (set by Claude Code for plugin hooks), else
#   2. the enclosing git work-tree, else
#   3. the current directory.
qa_project_root() {
  if [ -n "${CLAUDE_PROJECT_DIR:-}" ]; then
    printf '%s' "$CLAUDE_PROJECT_DIR"
    return 0
  fi
  local root
  if root="$(git rev-parse --show-toplevel 2>/dev/null)" && [ -n "$root" ]; then
    printf '%s' "$root"
    return 0
  fi
  printf '%s' "$PWD"
}

# Echo the path to qa-harness.json for the given root (default: qa_project_root),
# or nothing if the project hasn't opted in.
qa_config_file() {
  local root="${1:-$(qa_project_root)}"
  if [ -f "$root/qa-harness.json" ]; then
    printf '%s' "$root/qa-harness.json"
  fi
}

# Return 0 if the given file is valid JSON, 1 otherwise (or if missing).
# Lets callers surface a clear error instead of silently no-opping on a typo.
qa_config_valid() {
  local file="$1"
  [ -f "$file" ] || return 1
  jq empty "$file" >/dev/null 2>&1
}

# Read a newline-separated list of changed files on stdin and decide whether any
# of them is "watched" by the given config (JSON string, arg 1).
#   - watch.paths × watch.ext both set -> match ^(<paths>)/.*\.(<ext>)$
#   - watch.paths empty/absent          -> match any non-empty change
# Returns 0 (match) / 1 (no match). Empty input never matches.
qa_watch_match() {
  local config="$1"
  local files; files="$(cat)"
  [ -z "$files" ] && return 1

  local paths ext
  paths="$(printf '%s' "$config" | jq -r '(.watch.paths // []) | join("|")' 2>/dev/null)"
  ext="$(printf '%s' "$config" | jq -r '(.watch.ext // []) | join("|")' 2>/dev/null)"

  # No path filter configured -> any change counts.
  if [ -z "$paths" ]; then
    return 0
  fi

  local regex="^(${paths})/"
  if [ -n "$ext" ]; then
    regex="^(${paths})/.*\\.(${ext})$"
  fi

  printf '%s\n' "$files" | grep -Eq "$regex"
}
