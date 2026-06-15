---
description: Show tdd-qa-harness status for this repo — opt-in state, gates, config validity, and tool availability.
---

Diagnose the tdd-qa-harness setup for the current repository. Run:

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/status.sh"
```

Relay the output to the user. It reports:
- whether the repo is **opted in** (has a valid `qa-harness.json`) or the hooks are no-opping;
- whether the config is **valid JSON** (and how to fix it if not);
- the **watched paths/extensions** and the **gates**, with a ✓/⚠ marker showing whether each gate's
  tool is found on PATH.

If a gate shows `tool MISSING`, tell the user to install that tool or fix the command. If the repo is
not opted in, suggest `/qa-init`.
