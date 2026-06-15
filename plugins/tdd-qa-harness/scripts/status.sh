#!/usr/bin/env bash
# /qa-status — read-only doctor. Reports whether this repo is opted in, the
# configured gates, config validity, and whether each gate's tool is on PATH.
# Turns the "no config -> silent no-op" design into a clear diagnosis.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$HERE/lib.sh"

root="$(qa_project_root)"
config_file="$(qa_config_file "$root")"

if [ -z "$config_file" ]; then
  printf 'tdd-qa-harness: Not opted in.\n'
  printf 'No qa-harness.json at %s — hooks no-op here. Run /qa-init to set one up.\n' "$root"
  exit 0
fi

if ! qa_config_valid "$config_file"; then
  printf 'tdd-qa-harness: config is invalid JSON.\n'
  printf 'Fix the syntax in %s (run: jq . %s).\n' "$config_file" "$config_file"
  exit 0
fi

config="$(cat "$config_file")"

printf 'tdd-qa-harness: Opted in.\n'
printf 'Config:    %s\n' "$config_file"

framework="$(printf '%s' "$config" | jq -r '.remind.framework // empty')"
[ -n "$framework" ] && printf 'Framework: %s\n' "$framework"

paths="$(printf '%s' "$config" | jq -r '(.watch.paths // []) | join(", ")')"
ext="$(printf '%s' "$config" | jq -r '(.watch.ext // []) | join(", ")')"
if [ -n "$paths" ]; then
  printf 'Watch:     %s  (ext: %s)\n' "$paths" "${ext:-any}"
else
  printf 'Watch:     any change\n'
fi

# Is the first token of a gate command runnable from the project root?
tool_state() { # tool_state <command-string> -> "found" | "MISSING"
  local first; first="$(printf '%s' "$1" | awk '{print $1}')"
  case "$first" in
    */*) [ -x "$root/$first" ] || [ -x "$first" ] && echo found || echo MISSING ;;
    *)   command -v "$first" >/dev/null 2>&1 && echo found || echo MISSING ;;
  esac
}

count="$(printf '%s' "$config" | jq -r '(.gates // []) | length')"
printf 'Gates (%s):\n' "$count"
i=0
while [ "$i" -lt "$count" ]; do
  name="$(printf '%s' "$config" | jq -r ".gates[$i].name // (\"gate $i\")")"
  command="$(printf '%s' "$config" | jq -r ".gates[$i].command // empty")"
  i=$((i + 1))
  state="$(tool_state "$command")"
  if [ "$state" = "found" ]; then
    printf '  ✓ %-10s %s  [tool found]\n' "$name" "$command"
  else
    printf '  ⚠ %-10s %s  [tool MISSING]\n' "$name" "$command"
  fi
done
exit 0
