---
name: lab-handoff-brief
description: Write a six-part handoff brief when stopping before a task is finished - blocked queue ticket, step budget nearly used, or a long session that must continue later - so the next person or agent can continue without repeating work.
---
# Handoff brief

Write this into the place your task names (for a queue ticket: its Result section, after the status line). Keep it under about 25 lines.

1. **Objective** - the original ask, close to word for word, plus any later corrections. Do not paraphrase away constraints.
2. **Established facts** - only what you verified, each with where (file:line, or command and its result). Put guesses under a separate line: **Unverified ideas**.
3. **Applied changes** - files changed, and anything you reverted.
4. **Verification state** - what was tested, the exact result, and what is still untested.
5. **Dead ends** - what you tried that failed and why, so nobody repeats it.
6. **Next step and done condition** - the very next action, and the concrete check that means done.

Rules:
- A partial run is never reported as done. The status is `DONE`, `PARTIAL` or `BLOCKED`, written in the format the topic's queue protocol uses (for example `Status: PARTIAL`).
- Do not include secrets, full logs or large pastes. Point to the file and line range instead.
- Before writing DONE, re-read the original ask and check every requirement against what you actually observed.

---
Source: adapted from the internal "forward-handoff-brief" and "compact-and-resume" skills (both based on Belcak et al., arXiv:2611.05306) and the verify-against-the-ask step of the internal "harness-handoff-verify" skill (botdirectory.ai "Claude Proxy" pattern). Reworded for queue tickets.
