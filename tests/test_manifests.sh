#!/usr/bin/env bash
# Tests for the plugin's static JSON: validity + required keys + correct wiring.

valid_json() { jq empty "$1" >/dev/null 2>&1 && echo ok || echo bad; }

HOOKS="$PLUGIN_DIR/hooks/hooks.json"
PMAN="$PLUGIN_DIR/.claude-plugin/plugin.json"
MKT="$REPO_DIR/.claude-plugin/marketplace.json"
EXAMPLE="$REPO_DIR/qa-harness.example.json"

# --- all are valid JSON ---
assert_eq "hooks.json is valid JSON"        "ok" "$(valid_json "$HOOKS")"
assert_eq "plugin.json is valid JSON"       "ok" "$(valid_json "$PMAN")"
assert_eq "marketplace.json is valid JSON"  "ok" "$(valid_json "$MKT")"
assert_eq "example config is valid JSON"    "ok" "$(valid_json "$EXAMPLE")"

# --- plugin.json required keys ---
assert_eq "plugin.json has name" "tdd-qa-harness" "$(jq -r '.name // empty' "$PMAN" 2>/dev/null)"
ver="$(jq -r '.version // empty' "$PMAN" 2>/dev/null)"
assert_not_contains "plugin.json has a version" "x${ver}" "x$"   # non-empty

# --- plugin.json publish metadata (for community-marketplace submission) ---
assert_eq "plugin.json declares license" "MIT" "$(jq -r '.license // empty' "$PMAN" 2>/dev/null)"
assert_contains "plugin.json declares repository" "$(jq -r '.repository // empty' "$PMAN" 2>/dev/null)" "jatinpaspaceo/tdd-qa-harness"

# --- hooks.json wires both events to plugin-root-relative scripts ---
ups="$(jq -r '.hooks.UserPromptSubmit[0].hooks[0].command // empty' "$HOOKS" 2>/dev/null)"
stp="$(jq -r '.hooks.Stop[0].hooks[0].command // empty' "$HOOKS" 2>/dev/null)"
assert_contains "UserPromptSubmit -> remind.sh"        "$ups" "remind.sh"
assert_contains "UserPromptSubmit uses CLAUDE_PLUGIN_ROOT" "$ups" "CLAUDE_PLUGIN_ROOT"
assert_contains "Stop -> verify.sh"                    "$stp" "verify.sh"
assert_contains "Stop uses CLAUDE_PLUGIN_ROOT"         "$stp" "CLAUDE_PLUGIN_ROOT"

# --- marketplace lists this plugin ---
pname="$(jq -r '.plugins[0].name // empty' "$MKT" 2>/dev/null)"
assert_eq "marketplace lists the plugin" "tdd-qa-harness" "$pname"

# --- JSON Schema for qa-harness.json ---
SCHEMA="$REPO_DIR/qa-harness.schema.json"
assert_eq "schema is valid JSON" "ok" "$(valid_json "$SCHEMA")"
assert_contains "schema declares a draft" "$(jq -r '."$schema" // empty' "$SCHEMA" 2>/dev/null)" "json-schema.org"
assert_contains "schema defines gates" "$(jq -r '.properties.gates.type // empty' "$SCHEMA" 2>/dev/null)" "array"
assert_contains "schema defines watch" "$(jq -r '.properties.watch.type // empty' "$SCHEMA" 2>/dev/null)" "object"
# example config references the schema for editor autocomplete/validation
assert_contains "example config has \$schema" "$(jq -r '."$schema" // empty' "$EXAMPLE" 2>/dev/null)" "qa-harness.schema.json"
