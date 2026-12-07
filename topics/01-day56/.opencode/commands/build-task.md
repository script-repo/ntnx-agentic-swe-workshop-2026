---
description: Lab 2 - build exactly one task from docs/build-tasks.md, with a test (usage - /build-task <number> [extra notes])
agent: builder
---
Build exactly ONE task from the Lab 2 task list in `docs/build-tasks.md`, following `spec.md` and `AGENTS.md`.
The task number is the first word of this request, and any words after it are extra notes from the Agent Operator:

$ARGUMENTS

Restate the task and the files you will touch, wait for "go", build it with a test, run `MOCK_LLM=1 python -m pytest -q`, show `git diff --stat`, propose a commit message `T<number>: <summary>`, then stop.
