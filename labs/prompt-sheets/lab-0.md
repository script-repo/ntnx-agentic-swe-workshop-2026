# Lab 0 • numbered paste sheet

Use your team card. Sign in to VDI, open browser VS Code, open the staged Workspace folder, and open OpenCode in that folder. Your facilitator provides repository-scoped credentials; do not paste any secret into an agent. If the GitHub helper is not yet configured, stop and ask the facilitator.

**0.01 TERMINAL — verify project**
```bash
pwd && git remote -v && ls
```
Expected: your team's staged folder, its own agentic-workshop-grpNN repository, AGENTS.md, app, deploy and scripts.

**0.02 AGENT CHAT — readiness**
```text
Read AGENTS.md and list the available workshop agents. Check the current project and team without displaying any API keys or credentials. Do not modify anything.
```
Illustrative model reply: "I found the team's Day 56 project and six agents: spec-writer, data-forger, builder, tester, red-teamer, queue-runner. No files changed." Stop if the agent does not respond.

**0.03 AGENT CHAT — customize heading (replace the bracketed names)**
```text
Change only the visible web app heading to "[SCENARIO NAME] | [TEAM NAME]". Preserve the build badge, tests and deployment files. Show your proposed diff and wait for approval.
```
Illustrative reply: "I'll edit only the heading in the app and run the existing tests. Here's the diff." Review the actual diff.

**0.04 AGENT CHAT — approve change**
```text
I approve the heading change. Run the tests, commit the change on a new branch and show me the diff. Do not merge.
```
Expected: tests green and one branch commit. No changes to deployment files.

**0.05 AGENT CHAT — request PR**
```text
Use the facilitator-provided repository-scoped GitHub workflow to open a pull request for this branch. Show the link and changed files. Do not merge.
```
Expected: one PR in your team's repo. If the scoped helper is unavailable, ask the facilitator; do not use an administrator token.

**0.06 AGENT CHAT — after reviewing PR**
```text
I approve this pull request. Merge only this reviewed pull request into our team's main branch after its required checks pass. Show me the merge commit and Actions link.
```
Expected: confirmed merge and Actions run. If it cannot merge, ask the facilitator.

**0.07 BROWSER — check Actions and Git**
Open the team Actions URL. Wait for a green build, note image tag and run number. Open the dev overlay history and find Flux's commit for that same tag.

**0.08 TERMINAL — check rollout**
```bash
scripts/smoke.sh dev
```
Expected: SMOKE PASS and your Dev URL.

**0.09 BROWSER — verify the result**
Open your Dev URL and refresh. Expect your scenario and team heading, and the new numbered build at bottom left. Capture a screenshot. The exact run number and URL will differ for every team.

**Evidence**: heading diff, PR link, Actions run, image tag, Flux commit, screenshot. GitHub and K3s stages have been exercised separately; live NAI and NKP access must pass before workshop use.
