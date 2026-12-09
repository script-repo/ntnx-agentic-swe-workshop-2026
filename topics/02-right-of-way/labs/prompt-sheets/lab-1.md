# 1 · Agree on the planner workflow
**01 OpenCode chat**
> Draft problem.md for a fictional vegetation planner. Ask at most three questions about intake, urgency and approval. Stop for my approval before writing spec.md. Never use real patrol data, issue dispatch, or give field safety directions.

**02 OpenCode chat, after human review**
> Approved. Write spec.md with five measurable acceptance checks: 20 synthetic inputs, three urgent in top five, filters, durable override and audit, approved-only draft export. Show both docs, then stop.

Expected: docs only. Compare with checkpoints/cp1-spec.

**03 VS Code terminal**
```bash
git diff --check
git status --short
```
Expected: only problem.md and spec.md changed. Human reviewer commits and approves independently. A docs-only merge must not trigger a new image. Optional local facilitator replay from clean status: `scripts/catch-up.sh cp1-spec APPLY`.
