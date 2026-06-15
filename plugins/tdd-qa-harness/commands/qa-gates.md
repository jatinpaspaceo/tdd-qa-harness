---
description: Run all QA gates declared in this project's qa-harness.json and report pass/fail.
---

Run the project's configured QA gates on demand (useful before pushing).

1. Run the bundled gate runner:

   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/scripts/run-gates.sh"
   ```

2. Report the result to the user:
   - If it exits **0**, all gates passed — say so and show the per-gate summary.
   - If it exits **non-zero**, one or more gates failed — show the captured output and the
     `fixHint` for each failed gate, and stop (do not claim success).

If the command prints nothing and exits 0, this repo has not opted in — tell the user to run
`/qa-init` to create a `qa-harness.json`.
