# 1 · Agree on the evidence contract
**01 OpenCode chat:** “Draft problem.md for a fictional cited knowledge desk. Ask at most three clarifying questions and wait. No real policies, staff records or credentials.”
**02 OpenCode chat after human approval:** “Write spec.md with five acceptance stories: cited answer, refusal, exact citation, pre-retrieval role filtering and approved ingestion. Don't change the app.”
**03 Terminal:** `git diff --check` and `git status --short`. Expected: problem.md and spec.md only. Optional local replay from a clean tree: `scripts/catch-up.sh cp1-spec APPLY`.
