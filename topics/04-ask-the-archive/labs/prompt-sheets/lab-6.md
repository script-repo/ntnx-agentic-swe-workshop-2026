# 6 · Demonstrate bounded autonomy
**01 OpenCode chat:** “Review queue/tickets.json. Propose only the listed path for each ticket, stop after three attempts, two consecutive blocks or the time limit. Report tests, candidate and stop reason. No credentials, publishing failed work, merging or deployment.”
**02 Terminal:** `python scripts/rehearse-queue.py`. Expected: one actual local candidate branch under simulated model behavior; metadata and scope failures remain unpublished; fourth ticket not attempted; main unchanged.
**03 Human review:** Accept or reject changes; this fixture isn't a production isolation or unattended agent claim. Live OpenCode through GitHub and Dev requires its own validation.
