---
name: lab-bounded-reading
description: Read long files (logs, CI output, eval reports, large documents) through search plus small windows instead of pasting them whole, keep an evidence list, and cite file and line for every claim.
---
# Bounded reading

## Steps
1. Note the file size first (`wc -l <file>`).
2. Orient: list headings, or search for errors (`grep -n -i -E "error|fail|traceback" <file>`).
3. Read only a window around each hit (about 60 to 150 lines). Widen only if the window cuts off the answer.
4. Keep an evidence list: claim, exact quoted line, file:line.
5. Stop when the question is answered with evidence, not when the file is exhausted.

## Rules
- Never paste a whole long file into chat, a finding or a ticket. Point to `file:start-end`.
- "The log never says X" needs two different searches that both come back empty. Show both.
- Quote error lines exactly; do not paraphrase a stack trace.

---
Source: adapted from the internal "bounded-long-doc-reading" skill, which is based on Belcak et al., "You don't need long context" (arXiv:2611.05306). Shortened for logs and reports.
