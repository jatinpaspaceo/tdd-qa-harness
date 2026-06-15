---
name: tdd
description: Use when implementing any feature or bug fix — enforces RED/GREEN/REFACTOR test-driven development before writing production code.
---

# Test-Driven Development

Rigid discipline. Do not adapt away the loop.

## The iron law

**No production code without a failing test first.** If you are about to write or change behavior and
there is no failing test that describes it, stop and write the test.

## The loop

1. **RED** — Write ONE minimal test that describes the next desired behavior. Run it. Confirm it
   fails, and that it fails for the *right reason* (the behavior is missing — not a typo, missing
   import, or wrong path).
2. **GREEN** — Write the minimal code to make that test pass. Nothing speculative. Re-run until green.
3. **REFACTOR** — Clean up names, duplication, and structure while keeping the suite green. Re-run
   after each change.

Repeat one behavior at a time. Commit at green.

## Bug fixes

First write a test that **reproduces the bug** (it must fail against the current code). Only then fix
it. The reproduction test is the proof the bug existed and the guard against regression.

## What counts as "done"

- The new test passes.
- The whole suite is green (run it — don't assume).
- You ran the verification command and saw the output. Evidence before assertions.

## When TDD does not apply

Pure configuration, documentation, or conversational work has no behavior to test. Use judgement —
but "this is too simple to test" about *behavioral* code is usually the rationalization that precedes
a regression.

## Pairs with the gates

This project's `qa-harness.json` declares the gates (style, static analysis, tests). The Stop hook
runs them automatically when watched files change; `/qa-gates` runs them on demand. Keep them green.
