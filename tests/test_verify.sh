#!/usr/bin/env bash
# Tests for hooks/scripts/verify.sh — the Stop hook. Feeds synthetic hook JSON on
# stdin and inspects the emitted JSON / exit code.

VERIFY="$PLUGIN_DIR/hooks/scripts/verify.sh"

# Helper: run verify.sh against a project with given stdin JSON.
run_verify() { # run_verify <project> <stdin-json>
  CLAUDE_PROJECT_DIR="$1" bash "$VERIFY" <<EOF
$2
EOF
}

# --- (a) watched change + failing gate -> decision:block ---
cfg='{"watch":{"paths":["app"],"ext":["php"]},"gates":[{"name":"Bad","command":"false"}]}'
proj="$(make_project "$cfg" "app/Touched.php")"
out="$(run_verify "$proj" '{"stop_hook_active":false}')"; rc=$?
decision="$(printf '%s' "$out" | jq -r '.decision // empty' 2>/dev/null)"
assert_eq "verify blocks on red gate" "block" "$decision"
assert_eq "verify exits 0 even when blocking" "0" "$rc"
reason="$(printf '%s' "$out" | jq -r '.reason // empty' 2>/dev/null)"
assert_contains "verify reason names failed gate" "$reason" "Bad"

# --- (b) watched change + passing gates -> no block ---
cfg='{"watch":{"paths":["app"],"ext":["php"]},"gates":[{"name":"Ok","command":"true"}]}'
proj="$(make_project "$cfg" "app/Touched.php")"
out="$(run_verify "$proj" '{"stop_hook_active":false}')"; rc=$?
decision="$(printf '%s' "$out" | jq -r '.decision // empty' 2>/dev/null)"
assert_eq "verify does not block when green" "" "$decision"
assert_eq "verify exits 0 when green" "0" "$rc"

# --- (c) stop_hook_active=true -> immediate no-op (don't even run gates) ---
cfg='{"watch":{"paths":["app"],"ext":["php"]},"gates":[{"name":"Bad","command":"false"}]}'
proj="$(make_project "$cfg" "app/Touched.php")"
out="$(run_verify "$proj" '{"stop_hook_active":true}')"; rc=$?
decision="$(printf '%s' "$out" | jq -r '.decision // empty' 2>/dev/null)"
assert_eq "verify respects stop_hook_active loop guard" "" "$decision"
assert_eq "verify exits 0 under loop guard" "0" "$rc"

# --- (d) no config -> no-op ---
proj="$(make_project '' "app/Touched.php")"
out="$(run_verify "$proj" '{"stop_hook_active":false}')"; rc=$?
assert_eq "verify no-op without config" "0" "$rc"
assert_eq "verify emits nothing without config" "" "$out"

# --- (f) invalid qa-harness.json + watched change -> warn (systemMessage), do NOT block ---
proj="$(make_project 'not valid json {' "app/Touched.php")"
out="$(run_verify "$proj" '{"stop_hook_active":false}')"; rc=$?
decision="$(printf '%s' "$out" | jq -r '.decision // empty' 2>/dev/null)"
sysmsg="$(printf '%s' "$out" | jq -r '.systemMessage // empty' 2>/dev/null)"
assert_eq "verify does not block on invalid config" "" "$decision"
assert_eq "verify exits 0 on invalid config" "0" "$rc"
assert_contains "verify warns about invalid config" "$sysmsg" "invalid"

# --- (e) opted-in but no WATCHED change -> no gates, no block ---
# Only an unwatched file changed (docs/), gate would fail if run.
cfg='{"watch":{"paths":["app"],"ext":["php"]},"gates":[{"name":"Bad","command":"false"}]}'
proj="$(make_project "$cfg" "docs/notes.md")"
out="$(run_verify "$proj" '{"stop_hook_active":false}')"; rc=$?
decision="$(printf '%s' "$out" | jq -r '.decision // empty' 2>/dev/null)"
assert_eq "verify skips gates when no watched change" "" "$decision"
assert_eq "verify exits 0 when nothing watched changed" "0" "$rc"
