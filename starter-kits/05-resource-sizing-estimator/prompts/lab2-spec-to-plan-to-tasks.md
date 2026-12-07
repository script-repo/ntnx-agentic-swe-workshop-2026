# Lab 2 prompts: spec to plan to tasks to MVP

Use these in order in OpenCode, from the repo root. The Agent Operator pastes; the Spec Owner answers questions; the Proof Owner runs the checks. Stack choice is the team's. Replace `[...]` placeholders. **[VERIFY]** OpenCode's plan/build modes and commands against the lab version; paste as normal chat messages if unsure.

## Prompt 1: understand and plan (no code yet)
```
Read AGENTS.md, spec.md, and everything in acceptance/. Do not write any code yet.
1. Summarize the problem and the MVP in five lines.
2. List anything in spec.md that is ambiguous or missing, as numbered questions.
3. Propose a stack that is small and boring for [our team's language preference, or "your recommendation"].
4. Propose a plan: the files you will create and the order you will build them.
Stop and wait for my answers.
```

## Prompt 2: turn the plan into small tasks
```
Using the answers I gave, write tasks.md: 4 to 6 small tasks in build order.
Each task must have: a title, the files it touches, and the exact acceptance test(s) from acceptance/ that should pass when it is done (for example test_story1_*).
Task 1 must be: a running service with GET /health returning 200 and the PORT variable honoured.
Do not start implementing. Wait for me to approve tasks.md.
```

## Prompt 3: run one task loop (repeat per task)
```
Do task [N] from tasks.md only.
Loop: plan the change, edit the files, run the service, run the acceptance checks for this task, and fix until they pass.
Do not change acceptance/ or evals/. Do not start the next task.
When done: show me the diff summary, the check output, and anything you were unsure about. Then make one commit with a clear message.
```
Review the diff before approving. Reject and re-prompt if the diff does more than the task. Say what to change, not "try again".

## Prompt 4: record what you learned
```
Update AGENTS.md: fill in the Stack and the run command, add one line per decision to the Decisions log, and note any known issues. Keep it short. Commit.
```

## Prompt 5: final MVP check
```
Run all acceptance checks and both evals (commands are in AGENTS.md). Report: pass/fail per story, anything flaky, and any spec statement that is not covered by a test. Do not fix anything in this step, just report.
```

## Done-check for Lab 2
All acceptance checks pass locally; the app starts; one commit per task; the Operator can point to one diff they rejected or changed; `AGENTS.md` is updated.
