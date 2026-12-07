# Evals: Customer Onboarding Checklist Portal

Evals are tests for **the agent's work**, run during the build, not just at the end. Two small examples:

| Eval | Needs the app running? | What it grades | Run |
|---|---|---|---|
| `eval_spec_coverage.py` | No | Does every story in `spec.md` have a matching acceptance test? | `python evals/eval_spec_coverage.py` |
| `run_cases.py` + `eval_cases.json` | Yes (`BASE_URL`) | Input to expected output cases drawn from the spec (including negative cases). Prints a score. | `BASE_URL=http://localhost:8080 python evals/run_cases.py` |

**How to use them**
1. After each agent task in Lab 2, run both. A drop in score or a missing story is a signal to review the diff.
2. In Lab 5, add at least 5 more cases (use `prompts/lab5-eval-and-pentest.md`, Part A), including cases an attacker or a careless user would send.
3. Wire them into the pipeline as a step that fails the build below the threshold (`--threshold 100` by default). The exact CI stage depends on your Git host and runner **[ASSUMPTION / VERIFY]**.

**Rules of thumb**
- Every case should trace to a sentence in `spec.md`. If it can't, change the spec first.
- Keep cases deterministic: no clocks, no randomness, no dependence on other cases' data.
- An eval the agent can edit to make itself pass is not an eval. Review changes to `eval_cases.json` like code.
