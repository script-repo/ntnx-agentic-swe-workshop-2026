# Lab Guide 01 · "Day 56": The Complaint Clock Keeper

**Mission:** in one day, your team of four builds a small AI app that triages a (synthetic) bank complaint, starts its 56-day clock, and drafts an acknowledgement letter a human must approve, then ships it safely from Dev to QA to Prod.

> **Fictional app, synthetic data.** This topic was inspired by a large Canadian bank's obligations under the public FCAC complaint-handling rules that apply to Canadian banks. The app, the bank ("Maple Ridge Bank") and every complaint in it are made up. Never paste real customer data into anything today.

Version 1 · December 2026 · Agentic Software Engineering Workshop (Nutanix) · Times are America/Toronto.

---

## How to read this guide

Every step looks like this:

1. **Step X.Y · WHO**: the role that does it, and what to do.
2. A grey box with exactly what to type:
   ```bash
   command you copy and paste
   ```
3. **You should see:** what success looks like.
4. **If not:** what to try.

- **Copy and paste commands.** Don't retype them. One box = one paste.
- `<LIKE_THIS>` means a placeholder. Your facilitator gives you the real value (it's usually on your team card).
- **[FACILITATOR SETUP]** marks something the facilitator prepared before the day. You don't need to do it.
- **[VERIFY]** marks something that depends on the exact lab build or tool version. If it doesn't match what you see, tell your facilitator. That's expected, not your fault.
- Your **group number** is on your team card (grp01, grp02, grp03 or grp04). Most commands use `$GRP`, which the VM already set for you, so you don't need to edit them.

**Words you'll meet (one line each; full glossary in Appendix J):**
- **Agent:** an AI assistant with a job, a set of instructions and limits on what it may do.
- **OpenCode:** the tool on your VM where you chat with agents and they read, write and test code.
- **Git / commit / push:** Git saves versions of files. A *commit* is one saved version, and a *push* sends commits to GitHub.
- **Pipeline:** the automatic steps that run after a push: test, build a container, publish it.
- **Container image:** the packaged app, ready to run anywhere. It's stored in **GHCR** (GitHub's image registry).
- **Kubernetes / NKP:** the platform that runs containers. NKP is Nutanix's Kubernetes platform.
- **Flux:** a robot in the cluster that makes the cluster match what's in Git.
- **MetalLB:** gives your app an IP address you can open in a browser.

---

<div style="page-break-before: always"></div>

## The architecture (what happens when you push)

```
  (1) YOU log in                         (8) YOU open the app
      |                                        ^  http://<EXTERNAL-IP>
      v                                        |
+------------------+  ssh   +---------------------------+
| Parallels VDI    |------->| APP-GRP-0N  (team VM)     |
| clone + TUI menu |        | OpenCode + agents, tests, |
+------------------+        | local git repo            |
                            +-------------+-------------+
                                          | (2) git push
                                          v
                            +---------------------------+
                            | GitHub  <org>/day56-grpNN |<-------------+
                            | branch: main              |              |
                            +-------------+-------------+              |
                                          | (3) triggers               |
                                          v                            |
                            +---------------------------+              |
                            | GitHub Actions            |              |
                            | test -> build -> push     |              |
                            +-------------+-------------+              |
                                          | (4) image                  |
                                          v                            |
                            +---------------------------+              |
                            | GHCR ghcr.io/<org>/       |              |
                            |   day56-grpNN:main-...    |              |
                            +-------------+-------------+              |
                                          | (5) Flux sees new tag      |
                                          v                            |
+---------------------------------------------------------------+      |
| NKP cluster                                                   |      |
|  Flux: ImageRepository -> ImagePolicy -> ImageUpdateAutomation|------+
|        (6) commits the new tag into deploy/overlays/dev       |
|  Flux: GitRepository -> Kustomization dev | qa | prod         |
|                             |         |     |                 |
|  namespaces:   day56-grpNN-dev   -qa   -prod                  |
|                Deployment + Service type=LoadBalancer         |
|  (7) MetalLB assigns an EXTERNAL-IP to each Service           |
+---------------------------------------------------------------+
  The app and OpenCode call private inference (Nutanix Enterprise AI)
  at <NAI_ENDPOINT_URL>.
```

**The one-sentence version:** you push code → Actions tests it and publishes an image → Flux sees the new image and updates **Dev** by itself → **QA** and **Prod** only change when your Proof Owner approves a pull request.

---

## Role cards

Each team has four seats. Everyone does something in every lab; the **lead** signs off the done-check.

| Role | You own | You lead | Your main tools |
|---|---|---|---|
| **Spec Owner (SO)** | The problem, the 5 stories, what's in and out, tickets for the queue | Lab 1, co-lead Lab 6 | OpenCode `spec-writer`, `problem.md`, `spec.md`, `queue/` |
| **Agent Operator (AO)** | Driving the agents: giving tasks, approving or rejecting their changes | Lab 0, Lab 2, Lab 6 | OpenCode `builder`, `data-forger`, `queue-runner` |
| **Pipeline Owner (PO)** | Git, GitHub, Actions, Flux, the cluster, merging PRs | Lab 3, co-lead Lab 4 | Terminal 2: `git`, `gh`, `kubectl`, `flux`, `scripts/promote.sh` |
| **Proof Owner (QO)** | Evidence: tests, evals, pen test, go/no-go decisions | Lab 4, Lab 5 | OpenCode `tester`, `red-teamer`, Terminal 3: tests and `scripts/smoke.sh` |

**Optional rotation after lunch:** AO↔QO and SO↔PO swap seats for Labs 4–6 if your facilitator calls it.

**Seats on the VM:** all four of you SSH into the same team VM. To avoid stepping on each other:
- **Terminal 1 (AO):** the only terminal that runs `opencode`. Other roles use OpenCode by sitting with the AO, or by running their own `opencode` session *only when the guide says so* (Labs 1, 4, 5).
- **Terminal 2 (PO):** git, GitHub and cluster commands.
- **Terminal 3 (QO):** runs tests and smoke checks, reads files.
- **SO:** reads and edits `problem.md`, `spec.md` and tickets (in OpenCode with the AO, or in any editor), and keeps time.

---

## Timing

| Time | Block | Demo / build | Lead |
|---|---|---|---|
| 9:00–9:20 | Opening demo (the Unattended Hour queue starts at 9:20) | 20 | Facilitator |
| 9:20–9:35 | Frame and roles | 15 | Facilitator |
| 9:35–9:45 | **Lab 0** Get in and go live | 3 / 7 | AO |
| 9:45–10:20 | **Lab 1** Spec the problem | 6 / 29 | SO |
| 10:20–10:35 | Break | | |
| 10:35–11:20 | **Lab 2** Build the MVP with agents | 8 / 37 | AO |
| 11:20–11:55 | **Lab 3** Ship to Dev through the pipeline | 6 / 29 | PO |
| 11:55–12:40 | Lunch (write 2 "what's next" tickets for Lab 6) | | SO |
| 12:40–13:15 | **Lab 4** Promote Dev → QA → Prod, with one change held back | 6 / 29 | QO + PO |
| 13:15–13:50 | **Lab 5** Evals and a scoped pen test | 7 / 28 | QO |
| 13:50–14:05 | Break | | |
| 14:05–14:30 | **Lab 6** The queue: agents work tickets with stop rules | 4 / 21 | AO + SO |
| 14:30–14:50 | Showcase (4 minutes per team) | | All |
| 14:50–15:00 | Q&A, the Unattended Hour reveal, close | | Facilitator |

**Behind? Every lab ends with a catch-up command** that moves your team to the facilitator's checkpoint (`cp1-spec` … `cp6-queue`). Using it is normal. It's there so nobody misses the next lab.
