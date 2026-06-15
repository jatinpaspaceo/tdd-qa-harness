#!/usr/bin/env bash
# UserPromptSubmit hook — injects framework-agnostic TDD discipline + the
# right-skill-at-the-right-moment nudges at the start of every task, plus any
# project-specific guidance from qa-harness.json -> remind.notes.
# No qa-harness.json -> no-op (silent), so the hook is harmless in repos that
# haven't opted in. stdout from a UserPromptSubmit hook is added to context.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$HERE/../../scripts/lib.sh"

root="$(qa_project_root)"
config_file="$(qa_config_file "$root")"
[ -z "$config_file" ] && exit 0          # not opted in -> stay silent

cat <<'EOF'
[TDD discipline — automatic per-task reminder]
Before writing or changing any production code for this task, follow Test-Driven Development:
1. RED  — write ONE minimal failing test that describes the desired behavior, then run it
          and confirm it fails for the RIGHT reason.
2. GREEN — write the minimal code to make that test pass; re-run until green.
3. REFACTOR — clean up while keeping the suite green.
Iron law: NO production code without a failing test first. For bug fixes, first write a test
that reproduces the bug. If this task is purely conversational/config/docs, TDD does not apply.

[Pre-commit QA ritual]
Before committing code changes, ensure the configured gates are green (the pre-commit git hook
will hard-block otherwise). Also do a "second pair of eyes" review pass for correctness,
authorization, and injection issues that static gates cannot catch.

[Right-skill-at-the-right-moment — invoke when the trigger fits this task]
- New feature / behavior change → run the brainstorming skill FIRST (clarify requirements/edge
  cases before any code; the cheapest bug is the one never written).
- Bug / test failure / unexpected behavior → run the systematic-debugging skill before fixing.
- Change touches UI / runtime wiring → after green, actually run the app (verify/run skill);
  unit tests don't catch broken props, routes, or rendering.
- Before claiming "done/fixed" → verification-before-completion: show the command output.
EOF

# Append project-specific notes, if any.
notes="$(jq -r '.remind.notes // empty' "$config_file" 2>/dev/null)"
if [ -n "$notes" ]; then
  printf '\n[Project-specific notes]\n%s\n' "$notes"
fi

exit 0
