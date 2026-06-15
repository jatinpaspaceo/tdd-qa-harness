---
description: Scaffold qa-harness.json for this project, plus an optional pre-commit hook and CI workflow.
---

Set up the tdd-qa-harness for the current repository. Work through these steps, asking the user to
confirm before writing each artifact.

## 1. Detect the stack

Inspect the repo root:
- `composer.json` present AND `artisan` present → **Laravel** (PHP).
- `composer.json` present AND a `yiisoft/yii2` dependency → **Yii2** (PHP).
- `package.json` present → **JavaScript/TypeScript**.
- Otherwise → **generic**; ask the user for their style/static/test commands.

## 2. Write `qa-harness.json` at the repo root

Use the detected stack to pick starter gates. Reference: `${CLAUDE_PLUGIN_ROOT}/../../qa-harness.example.json`.

- **Laravel:**
  ```json
  {
    "watch": { "paths": ["app", "tests"], "ext": ["php"] },
    "gates": [
      { "name": "Style",  "command": "vendor/bin/pint --test", "fixHint": "vendor/bin/pint" },
      { "name": "Static", "command": "vendor/bin/phpstan analyse --no-progress" },
      { "name": "Tests",  "command": "php artisan test" }
    ],
    "remind": { "framework": "laravel", "notes": "<project-specific guardrails here>" }
  }
  ```
- **Yii2:** style = your formatter, tests = `vendor/bin/codecept run` (adjust to the repo).
- **JS/TS:** `{ "watch": {"paths":["src"],"ext":["ts","tsx","js","jsx"]},
  "gates":[{"name":"Lint","command":"npm run lint"},{"name":"Test","command":"npm test"}] }`.

Confirm the exact commands with the user — only they know the real scripts. **Never invent commands.**

## 3. Offer to scaffold the deterministic git pre-commit gate

A Claude plugin cannot install a git hook itself. If the user agrees, copy the template and activate it:

```bash
mkdir -p scripts/git-hooks
cp "${CLAUDE_PLUGIN_ROOT}/templates/pre-commit" scripts/git-hooks/pre-commit
chmod +x scripts/git-hooks/pre-commit
git config core.hooksPath scripts/git-hooks
```

This runs the same `gates[]` from `qa-harness.json` before every commit and hard-blocks on red.

## 4. Offer to scaffold CI

If the user agrees, copy the CI workflow template and tell them to adjust services (e.g. a MySQL
service for Laravel) and secrets:

```bash
mkdir -p .github/workflows
cp "${CLAUDE_PLUGIN_ROOT}/templates/ci.yml" .github/workflows/qa.yml
```

## 5. Summary

Tell the user what was written, remind them `qa-harness.json` is committable (it is a QA config, not
a Claude file), and that the plugin's hooks will now no-op only in repos without this file.
