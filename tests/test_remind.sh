#!/usr/bin/env bash
# Tests for hooks/scripts/remind.sh — the UserPromptSubmit hook. Its stdout is
# injected into Claude's context. Generic TDD discipline + project remind.notes;
# no config -> no-op (empty output).

REMIND="$PLUGIN_DIR/hooks/scripts/remind.sh"

# --- opted in with custom notes -> emits TDD discipline + skill nudges + notes ---
cfg='{"gates":[],"remind":{"framework":"laravel","notes":"SCOPE_XYZ_MARKER"}}'
proj="$(make_project "$cfg")"
out="$(CLAUDE_PROJECT_DIR="$proj" bash "$REMIND")"; rc=$?
assert_eq "remind exits 0" "0" "$rc"
assert_contains "remind emits TDD discipline" "$out" "Test-Driven Development"
assert_contains "remind emits RED/GREEN/REFACTOR" "$out" "REFACTOR"
assert_contains "remind emits right-skill nudges" "$out" "brainstorming"
assert_contains "remind injects project notes" "$out" "SCOPE_XYZ_MARKER"

# --- opted in, no remind.notes -> still emits generic discipline, no crash ---
cfg='{"gates":[]}'
proj="$(make_project "$cfg")"
out="$(CLAUDE_PROJECT_DIR="$proj" bash "$REMIND")"; rc=$?
assert_eq "remind exits 0 without notes" "0" "$rc"
assert_contains "remind still emits TDD without notes" "$out" "Test-Driven Development"

# --- not opted in (no config) -> no-op, empty output ---
proj="$(make_project '')"
out="$(CLAUDE_PROJECT_DIR="$proj" bash "$REMIND")"; rc=$?
assert_eq "remind exits 0 without config" "0" "$rc"
assert_eq "remind is silent without config" "" "$out"
