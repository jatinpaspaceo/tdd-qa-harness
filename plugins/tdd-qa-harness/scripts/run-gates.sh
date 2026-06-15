#!/usr/bin/env bash
# Run every gate declared in the project's qa-harness.json, in order, from the
# project root. Prints a per-gate report to stdout. Exit 0 if all gates pass (or
# the project hasn't opted in), 1 if any gate fails.
#
# Shared by the Stop hook (verify.sh) and the /qa-gates command. Generic: each
# gate is just a shell command, so adding a gate is a config edit, no code change.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$HERE/lib.sh"

root="$(qa_project_root)"
config_file="$(qa_config_file "$root")"

# Not opted in -> nothing to do.
[ -z "$config_file" ] && exit 0

# Opted in but the config is broken -> say so loudly instead of silently no-opping.
if ! qa_config_valid "$config_file"; then
  printf '### qa-harness.json: invalid JSON\nFix the syntax in %s (run: jq . %s) — gates were skipped.\n' \
    "$config_file" "$config_file"
  exit 1
fi

config="$(cat "$config_file")"
count="$(printf '%s' "$config" | jq -r '(.gates // []) | length' 2>/dev/null)"
[ -z "$count" ] && count=0
[ "$count" -eq 0 ] && exit 0

cd "$root" || exit 0

failed=0
i=0
while [ "$i" -lt "$count" ]; do
  name="$(printf '%s' "$config" | jq -r ".gates[$i].name // (\"gate $i\")")"
  command="$(printf '%s' "$config" | jq -r ".gates[$i].command // empty")"
  fixhint="$(printf '%s' "$config" | jq -r ".gates[$i].fixHint // empty")"
  i=$((i + 1))

  [ -z "$command" ] && continue

  out="$(sh -c "$command" 2>&1)"; status=$?
  if [ "$status" -ne 0 ]; then
    failed=1
    printf '### %s: FAILED\n' "$name"
    printf '%s\n' "$out" | tail -n 25
    [ -n "$fixhint" ] && printf 'fix: %s\n' "$fixhint"
    printf '\n'
  else
    printf '### %s: passed\n' "$name"
  fi
done

[ "$failed" -eq 0 ]
