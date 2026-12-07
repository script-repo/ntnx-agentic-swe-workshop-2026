# Lab 6: the agent queue

A queue is an ordered list of tickets. When one finishes, the next starts. The humans own the order, the budget, the stop rules and the approvals.

## Conventions (edit to fit your team)
- Tickets live in `queue/` as `ticket-01-....md`, `ticket-02-....md`, ... Order = filename order. Copy the three tickets from `prompts/lab6-ticket-*.md` and add the "what's next" cards you wrote at lunch.
- Every ticket has: a goal, scope, **acceptance command**, budget, stop rules, and an approval rule.
- The runner for each ticket: create a branch, run OpenCode non-interactively on the ticket text **[VERIFY: OpenCode non-interactive mode and flags in the lab version]**, run the acceptance command, open a pull request, mark the ticket `done` or `stopped` with a reason.
- **Agents open pull requests; they do not push to `main`.** Flux deploys what is merged to the Dev path.
- **Human approval is required for promotion to Prod.** Dev may be auto-merged only if the acceptance command and evals pass.
- A ticket that fails its acceptance command twice is marked `stopped` and the queue moves on or halts, according to your stop rule. Write it down.

## Stop rules (the Proof Owner writes these down)
- Max time per ticket: [for example 8 minutes].
- Max files changed per ticket: [for example 8].
- Stop the whole queue if: a ticket touches `acceptance/`, `evals/` or `deploy/`; a secret-looking string appears in a diff; or the same ticket fails twice.
- Kill switch: [who and how, written on the card].

## Done-check for Lab 6
At least one ticket moves from queued to deployed in Dev **without a human editing code**, and the stop rules are written down.
