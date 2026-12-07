# Original problem template

For teams that bring their own problem. Fill in `problem.md`, then `spec.md`, then show a floater. **The facilitator approves it by 9:35.**

## Scope guardrails
- One service plus at most one simple data store (a file or a small database).
- At most **5** user stories; buildable in about 90 minutes of agent time.
- No real customer or company data. No secrets or third-party accounts.
- Must expose HTTP (an API or a page) and a `GET /health` check so Flux and QA can verify it.
- No GPU, no model training, no integration with an external system.
- The **two-minute test:** can the Spec Owner explain it out loud in two minutes? If not, cut scope or switch to a kit from the menu.

## Steps
1. Copy `problem.md` and fill it in (Lab 1).
2. Copy `spec.md`; write stories with runnable checks. Ask OpenCode to critique, but you decide the scope.
3. Turn each check into a script: copy `acceptance/` from any kit and `helpers.py` and adapt the paths, or ask OpenCode to do this and review it.
4. Copy `AGENTS.md`, fill in the blanks.
5. Use the `prompts/`, `deploy/` and `evals/` folders from the closest kit as your starting point.
6. If you fall behind on Labs 3-6, take the generic reference app checkpoint and keep your own spec.
