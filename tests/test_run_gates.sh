#!/usr/bin/env bash
# Tests for scripts/run-gates.sh — generic gate iteration, aggregation, exit codes.

RUN="$PLUGIN_DIR/scripts/run-gates.sh"

# --- one passing, one failing gate -> exit 1, report names both ---
cfg='{"gates":[{"name":"Ok","command":"true"},{"name":"Bad","command":"false"}]}'
proj="$(make_project "$cfg")"
out="$(CLAUDE_PROJECT_DIR="$proj" bash "$RUN" 2>&1)"; rc=$?
assert_eq "run-gates exit 1 when a gate fails" "1" "$rc"
assert_contains "run-gates reports passing gate" "$out" "Ok"
assert_contains "run-gates reports FAILED gate" "$out" "Bad"
assert_contains "run-gates marks failure" "$out" "FAILED"

# --- all gates pass -> exit 0 ---
cfg='{"gates":[{"name":"A","command":"true"},{"name":"B","command":"true"}]}'
proj="$(make_project "$cfg")"
out="$(CLAUDE_PROJECT_DIR="$proj" bash "$RUN" 2>&1)"; rc=$?
assert_eq "run-gates exit 0 when all pass" "0" "$rc"

# --- gate command runs in the PROJECT root (not the plugin dir) ---
cfg='{"gates":[{"name":"Pwd","command":"test -f qa-harness.json"}]}'
proj="$(make_project "$cfg")"
out="$(CLAUDE_PROJECT_DIR="$proj" bash "$RUN" 2>&1)"; rc=$?
assert_eq "run-gates runs gates in project root" "0" "$rc"

# --- no config -> no-op, exit 0 ---
proj="$(make_project '')"
out="$(CLAUDE_PROJECT_DIR="$proj" bash "$RUN" 2>&1)"; rc=$?
assert_eq "run-gates no-op without config" "0" "$rc"

# --- invalid JSON config -> clear error, exit 1 (not a silent no-op) ---
proj="$(make_project 'totally { not json')"
out="$(CLAUDE_PROJECT_DIR="$proj" bash "$RUN" 2>&1)"; rc=$?
assert_eq "run-gates exit 1 on invalid config" "1" "$rc"
assert_contains "run-gates reports invalid config" "$out" "invalid"

# --- failing gate output is captured into the report ---
cfg='{"gates":[{"name":"Noise","command":"echo BOOM_MARKER; exit 3"}]}'
proj="$(make_project "$cfg")"
out="$(CLAUDE_PROJECT_DIR="$proj" bash "$RUN" 2>&1)"; rc=$?
assert_eq "run-gates exit 1 on non-zero gate" "1" "$rc"
assert_contains "run-gates captures gate output" "$out" "BOOM_MARKER"
