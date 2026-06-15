#!/usr/bin/env bash
# Stop hook — when Claude finishes a turn, if a watched file changed in the
# consuming project, run the configured QA gates and push back if any are red.
# No qa-harness.json -> no-op. Loop-guarded via stop_hook_active.
#
# Output contract (Claude Code Stop hook):
#   - block:  {"decision":"block","reason":"..."}  (exit 0)
#   - pass:   {"systemMessage":"..."}              (exit 0)
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# scripts/lib.sh lives at <plugin>/scripts/lib.sh; this hook is at <plugin>/hooks/scripts/.
# shellcheck source=/dev/null
. "$HERE/../../scripts/lib.sh"

input="$(cat)"

# Inside a Stop-hook continuation already — never block twice (avoids infinite loop).
active="$(printf '%s' "$input" | jq -r '.stop_hook_active // false' 2>/dev/null)"
[ "$active" = "true" ] && exit 0

root="$(qa_project_root)"
config_file="$(qa_config_file "$root")"
[ -z "$config_file" ] && exit 0          # not opted in

# Broken config: warn (don't trap the user in a block loop over a typo), then bail.
if ! qa_config_valid "$config_file"; then
  printf 'qa-harness.json is invalid JSON — QA gates skipped. Fix it with: jq . %s' "$config_file" \
    | jq -Rs '{systemMessage: .}'
  exit 0
fi
config="$(cat "$config_file")"

# Only verify when a watched file has uncommitted/untracked changes.
changed="$(cd "$root" && { git diff --name-only HEAD 2>/dev/null; git ls-files --others --exclude-standard 2>/dev/null; })"
if ! printf '%s\n' "$changed" | qa_watch_match "$config"; then
  exit 0
fi

report="$(bash "$HERE/../../scripts/run-gates.sh")"; status=$?

if [ "$status" -eq 0 ]; then
  printf '%s' "$report" | jq -Rs '{systemMessage: ("TDD/QA verify: all gates green.\n" + .)}'
  exit 0
fi

printf '%s' "$report" | jq -Rs '{
  decision: "block",
  reason: ("TDD/QA verify FAILED — fix the red gate(s) below before finishing.\n\n" + .)
}'
exit 0
