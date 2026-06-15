#!/usr/bin/env bash
# Tests for scripts/status.sh — the /qa-status doctor command. Reports opt-in
# state, gates, config validity, and per-gate tool availability. Read-only.

STATUS="$PLUGIN_DIR/scripts/status.sh"

# --- not opted in -> says so, exit 0 ---
proj="$(make_project '')"
out="$(CLAUDE_PROJECT_DIR="$proj" bash "$STATUS" 2>&1)"; rc=$?
assert_eq "status exits 0 without config" "0" "$rc"
assert_contains "status reports not opted in" "$out" "Not opted in"

# --- invalid config -> flags it ---
proj="$(make_project 'broken { json')"
out="$(CLAUDE_PROJECT_DIR="$proj" bash "$STATUS" 2>&1)"; rc=$?
assert_contains "status flags invalid config" "$out" "invalid"

# --- opted in: lists gates + opted-in marker ---
cfg='{"watch":{"paths":["app"],"ext":["php"]},"gates":[{"name":"Style","command":"true"}],"remind":{"framework":"laravel"}}'
proj="$(make_project "$cfg")"
out="$(CLAUDE_PROJECT_DIR="$proj" bash "$STATUS" 2>&1)"; rc=$?
assert_eq "status exits 0 when opted in" "0" "$rc"
assert_contains "status says opted in" "$out" "Opted in"
assert_contains "status lists gate name" "$out" "Style"
assert_contains "status shows framework" "$out" "laravel"

# --- tool availability: present binary marked found ---
cfg='{"gates":[{"name":"Git","command":"git status"}]}'
proj="$(make_project "$cfg")"
out="$(CLAUDE_PROJECT_DIR="$proj" bash "$STATUS" 2>&1)"
assert_contains "status marks present tool found" "$out" "found"

# --- tool availability: missing binary marked MISSING ---
cfg='{"gates":[{"name":"Ghost","command":"definitely-not-a-real-binary-xyz --run"}]}'
proj="$(make_project "$cfg")"
out="$(CLAUDE_PROJECT_DIR="$proj" bash "$STATUS" 2>&1)"
assert_contains "status marks missing tool MISSING" "$out" "MISSING"
