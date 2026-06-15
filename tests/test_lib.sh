#!/usr/bin/env bash
# Tests for scripts/lib.sh — project-root resolution, config discovery, watch-matching.

# shellcheck source=/dev/null
. "$PLUGIN_DIR/scripts/lib.sh"

# --- qa_project_root: honors $CLAUDE_PROJECT_DIR ---
proj="$(make_project '{"gates":[]}')"
out="$(CLAUDE_PROJECT_DIR="$proj" qa_project_root)"
assert_eq "qa_project_root honors CLAUDE_PROJECT_DIR" "$proj" "$out"

# --- qa_project_root: falls back to git rev-parse when no env var ---
out="$(cd "$proj" && unset CLAUDE_PROJECT_DIR; qa_project_root)"
assert_eq "qa_project_root falls back to git root" "$proj" "$out"

# --- qa_config_file: returns path when present ---
out="$(qa_config_file "$proj")"
assert_eq "qa_config_file finds config" "$proj/qa-harness.json" "$out"

# --- qa_config_file: empty when absent ---
noconf="$(make_project '')"
out="$(qa_config_file "$noconf")"
assert_eq "qa_config_file empty when absent" "" "$out"

# --- qa_watch_match: matches paths x ext ---
cfg='{"watch":{"paths":["app","tests"],"ext":["php"]},"gates":[]}'
if printf 'app/Foo.php\nREADME.md\n' | qa_watch_match "$cfg"; then
  assert_eq "qa_watch_match matches app/*.php" "match" "match"
else
  assert_eq "qa_watch_match matches app/*.php" "match" "no-match"
fi

# --- qa_watch_match: no match when only unwatched files changed ---
if printf 'README.md\ndocs/x.md\n' | qa_watch_match "$cfg"; then
  assert_eq "qa_watch_match ignores unwatched" "no-match" "match"
else
  assert_eq "qa_watch_match ignores unwatched" "no-match" "no-match"
fi

# --- qa_watch_match: empty watch.paths -> match any non-empty change ---
cfg2='{"gates":[]}'
if printf 'anything.txt\n' | qa_watch_match "$cfg2"; then
  assert_eq "qa_watch_match no-watch matches any change" "match" "match"
else
  assert_eq "qa_watch_match no-watch matches any change" "match" "no-match"
fi

# --- qa_watch_match: empty input -> no match even without watch config ---
if printf '' | qa_watch_match "$cfg2"; then
  assert_eq "qa_watch_match empty input no-match" "no-match" "match"
else
  assert_eq "qa_watch_match empty input no-match" "no-match" "no-match"
fi

# --- qa_config_valid: returns 0 for valid JSON, 1 for malformed ---
good="$(make_project '{"gates":[]}')"
if qa_config_valid "$good/qa-harness.json"; then
  assert_eq "qa_config_valid accepts valid JSON" "ok" "ok"
else
  assert_eq "qa_config_valid accepts valid JSON" "ok" "rejected"
fi

bad="$(mktemp -d)"; printf '{ "gates": [ , ] }\n' > "$bad/qa-harness.json"   # malformed
if qa_config_valid "$bad/qa-harness.json"; then
  assert_eq "qa_config_valid rejects malformed JSON" "rejected" "accepted"
else
  assert_eq "qa_config_valid rejects malformed JSON" "rejected" "rejected"
fi
