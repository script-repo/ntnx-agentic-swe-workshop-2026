# 6 · Run a bounded queue
**01 OpenCode chat**
> Review queue/tickets.json. Prepare one proposed docs change per ticket. Allowed edit is the listed path only. Stop after three attempts, two consecutive blocked tickets or 15 minutes, whichever comes first. Show tests, diff and stop reason. Never access credentials, push failed work, merge or deploy. If you do not have a safe isolated workspace, do not run unattended.

**02 VS Code terminal**
```bash
python scripts/rehearse-queue.py
```
Expected: deterministic model stand-in and actual disposable Git repository. T01 candidate branch only; T02 blocked on acceptance; T03 blocked on scope; T04 never attempted; main unchanged. No remote GitHub or agent is called.

**03 Human reviewer** Examine the candidate diff and decide independently before opening any real PR. Do not run this fixture as an untrusted-agent sandbox. Live post-approval OpenCode, protected repo writes and Dev rollout require isolated validation first.
