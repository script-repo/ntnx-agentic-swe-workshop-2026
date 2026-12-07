# Agentic Software Engineering Workshop: Design v1

**Host:** Daemon Behr · **Format:** all-day, 9:00 AM–3:00 PM (America/Toronto) · **Audience:** 16 clients and partners, technical but not all engineers · **Teams:** 4 × 4
**Platform:** Nutanix Kubernetes Platform (NKP) · **GitOps/CD:** Flux · **Harness:** OpenCode (+ memory) · **Git:** GitHub or GitLab

**Big idea (11 words):** *Humans own the problem and the proof; agents do the loop.*
**Day slogan:** *Spec in, proof out.*
**Arc:** Hero's journey. The attendees are the heroes and Daemon is the mentor. The demo shows the destination, the labs are the climb, and the showcase is the return with the elixir. The close calls back to the opening demo.
**Memorable moment ("The Unattended Hour"):** at 9:20 Daemon starts a small agent queue on a *separate demo project*, takes his hands off the keyboard and leaves it running all day. At 14:50 the room reviews what shipped while they were working.

Legend: **[VERIFY]** = product-specific detail to confirm before the day. **[ASSUMPTION]** = lab prerequisite assumed, not confirmed.

---

## 1. Timed agenda (9:00–15:00)

Hands-on build time = **180 min = 50% of the 360-min day**. This counts build blocks only. The 16-min team-led showcase is on top of that.

| # | Start–End | Min | Cum. | Block | Mode | Hands-on |
|---|---|---|---|---|---|---|
| 1 | 9:00–9:20 | 20 | 0:20 | **Opening: end-to-end demo** (hook 2, spec shown 3, agent build 6, Flux deploy and promotion 5, eval + pen-test 2, queue launched 2) | Demo | – |
| 2 | 9:20–9:35 | 15 | 0:35 | **The Spine + teams, roles, topic pick** (facilitator approves topics) | Talk + team | – |
| 3 | 9:35–9:45 | 10 | 0:45 | **Lab 0: Setup & smoke test** (demo 3, build 7) | Lab | 7 |
| 4 | 9:45–10:20 | 35 | 1:20 | **Lab 1: Problem → Spec** (demo 6, build 29) | Lab | 29 |
| 5 | 10:20–10:35 | 15 | 1:35 | **Morning break** (agents don't need coffee; you do) | Break | – |
| 6 | 10:35–11:20 | 45 | 2:20 | **Lab 2: Spec → OpenCode → MVP** (demo 8, build 37) | Lab | 37 |
| 7 | 11:20–11:55 | 35 | 2:55 | **Lab 3: Git → Flux → Dev** (demo 6, build 29) | Lab | 29 |
| 8 | 11:55–12:40 | 45 | 3:40 | **Lunch** (pre-lunch: teams capture "what's next" tickets for Lab 6) | Break | – |
| 9 | 12:40–13:15 | 35 | 4:15 | **Lab 4: Promotion path & QA** (demo 6, build 29) | Lab | 29 |
| 10 | 13:15–13:50 | 35 | 4:50 | **Lab 5: Evals + security + agent pen-test** (demo 7, build 28) | Lab | 28 |
| 11 | 13:50–14:05 | 15 | 5:05 | **Afternoon break** | Break | – |
| 12 | 14:05–14:30 | 25 | 5:30 | **Lab 6: The agent queue** (demo 4, build 21) | Lab | 21 |
| 13 | 14:30–14:50 | 20 | 5:50 | **Closing showcase:** 4 teams × 4 min (promoted app + queue run) + 4 min changeovers | Team demo | – |
| 14 | 14:50–15:00 | 10 | 6:00 | **Reveal, Q&A (3 min), close** (Q&A comes *before* the final close) | Talk | – |

Total hands-on: 7+29+37+29+29+28+21 = **180 min**.

**Pattern changes (never more than ~10 min of one mode in the talk portions):** demo → framing → hands-on → break. Each lab runs demo, then build, with a **2-min checkpoint huddle** at the build midpoint (facilitator calls "hands off, one sentence per team"). Agent runs are timeboxed, so teams review diffs while the agent works instead of watching it.

---

## 2. Team roles (four seats per team)

| Role | Owns | Non-engineer friendly? | Leads |
|---|---|---|---|
| **Spec Owner** (product) | The problem statement, the spec, acceptance criteria, scope calls ("what's in the MVP"), and the queue's ticket order | Yes, this is the most important seat | Lab 1; co-leads Lab 6 (writes the tickets); frames the showcase |
| **Agent Operator** | The OpenCode session: feeds in the spec, splits tasks, steers loops, reviews diffs, keeps the project memory/instructions file tidy [VERIFY memory mechanism] | Yes (approving or rejecting diffs is judgment, not coding) | Lab 0 (harness setup), Lab 2; drives the queue in Lab 6 |
| **Pipeline Owner** (platform) | Repo and branches, container build, the Flux GitOps config, environments (Dev/QA/Prod) and promotion PRs | Moderate, with facilitator-supplied templates | Lab 3; co-leads Lab 4 (promotion) |
| **Proof Owner** (QA / evals / security) | Test plan, the "done" evidence, evals, security scan, agent pen-test findings and the go/no-go for each promotion | Yes (a test plan is plain language) | Lab 4 (QA sign-off), Lab 5 |

**Rules:** every role does *something* in every lab, but the lead owns the checkpoint. **Done-check sign-off is by the lead**; the facilitator spot-checks.
**Optional rotation:** after lunch (Lab 4 onward), swap Operator ↔ Proof Owner and Spec Owner ↔ Pipeline Owner, so engineers and non-engineers experience each other's seats. Skip the swap if a team is behind.

---

## 3. Lab sequence (each lab builds on the last)

**Checkpoint kit [ASSUMPTION; facilitator prep]:** for each pre-canned topic, a reference repo with branches `cp1-spec`, `cp2-mvp`, `cp3-dev`, `cp4-promoted`, `cp5-hardened`, `cp6-queue`. Teams with an original problem catch up on Labs 3–6 using a generic reference app (a small HTTP service with `/health`) while keeping their own spec.
**Catch-up rule:** a team can take the next checkpoint at any time. They declare it at the huddle, there is no penalty, and the facilitator notes it.

### Lab 0: Setup & smoke test (9:35–9:45 · spine prep)
- **Objective:** every seat can do its job: OpenCode runs, Git access works, the cluster namespace is reachable.
- **Outcome / artifact:** a team repo created from the template, with a "hello" commit and a "hello" pod/page visible in Dev.
- **Demo (3 min):** facilitator opens the template, starts OpenCode, makes a one-line change and shows the hello page update.
- **Build (7 min):** Operator starts OpenCode and connects it to the lab model endpoint [ASSUMPTION]. Pipeline Owner checks repo and cluster access. Spec Owner and Proof Owner read the topic card.
- **Done-check:** hello page URL loads for the team; each member can name the role they hold.
- **Catch-up:** facilitator pre-seeded repo with working hello app.

### Lab 1: Problem → Spec (spine steps 1–2)
- **Objective:** turn a fuzzy problem into a spec an agent can build from, with checks that prove "done".
- **Outcome / artifact:** `problem.md` (who, pain, path to resolve, out of scope) and `spec.md` (user stories, data, acceptance criteria written as runnable checks, non-goals) committed to the repo on a feature branch.
- **Demo (6 min):** facilitator takes a vague one-liner → problem statement → spec, then shows that a vague spec produces a vague app and a tight one produces a tight one (side-by-side from pre-captured runs).
- **Build (29 min):** Spec Owner leads. Agent can help *draft* the spec (Operator asks OpenCode to critique it), but humans decide scope. Proof Owner converts acceptance criteria to checks. Pipeline Owner sets up the branch protections/PR flow.
- **Done-check:** spec has ≤5 user stories, ≥1 acceptance check per story, an explicit non-goals list, and the facilitator confirms it is MVP-sized (one service, one data store).
- **Catch-up:** `cp1-spec` for the chosen topic.

### Lab 2: Spec → OpenCode → MVP (spine steps 3–4)
- **Objective:** hand the spec to the agent and drive task loops to a working MVP, with humans reviewing diffs.
- **Outcome / artifact:** `main` (or the PR branch) contains a running MVP; local tests/checks pass; a project instructions/memory file records conventions and decisions [VERIFY OpenCode memory specifics and file name].
- **Demo (8 min):** facilitator breaks a spec into 4–6 small tasks and shows one loop (plan → edit → run → check → fix). They show a bad diff being rejected and a corrective instruction going in.
- **Build (37 min):** Operator leads. Tasks go in small and in order. Proof Owner runs the acceptance checks after each task. Spec Owner answers scope questions. Pipeline Owner writes the Dockerfile and manifests (or asks the agent to) for Lab 3.
- **Done-check:** acceptance checks pass locally; app starts; each task has a commit; Operator can point to one diff they rejected or changed.
- **Catch-up:** `cp2-mvp`.

### Lab 3: Git → Flux → Dev (spine steps 5–6)
- **Objective:** land code in Git via PR and have Flux reconcile it onto NKP in a Dev environment.
- **Outcome / artifact:** merged PR; container image built [ASSUMPTION: via CI or a prebuilt-build helper]; Flux shows the team's app *Ready* in Dev; app reachable at a team URL.
- **Demo (6 min):** commit → merge → image → Flux reconcile → pod running → URL. Show a deliberate manifest error and how Flux reports it. (Flux = GitOps: the cluster is reconciled to match what is in Git.)
- **Build (29 min):** Pipeline Owner leads. Operator supports with agent-generated manifests. Proof Owner runs the smoke check against the Dev URL. Spec Owner verifies the app against the user stories.
- **Done-check:** Dev URL passes the smoke check; `flux get` (or equivalent) shows Ready [VERIFY exact command/output for the lab's Flux version].
- **Catch-up:** `cp3-dev` (manifests + image reference prepared).

### Lab 4: Promotion path & QA (spine step 7)
- **Objective:** move a change feature branch → Dev → QA → Prod, each step gated by evidence.
- **Outcome / artifact:** the app running in QA and Prod; a short **promotion log** (one line per step: what was checked, by whom, result); one change deliberately held back by QA.
- **Demo (6 min):** facilitator promotes a change; QA finds a defect (pre-planted); promotion blocked; fix goes through again.
- **Build (29 min):** Proof Owner leads QA sign-off; Pipeline Owner leads promotion PRs (environment overlays/directories [ASSUMPTION]); Operator fixes defects the agent introduced; Spec Owner checks acceptance criteria in QA.
- **Done-check:** same version in QA and Prod; promotion log has all three gates; Proof Owner can show one failing check they caught.
- **Catch-up:** `cp4-promoted`.

### Lab 5: Evals + security + agent pen test (spine step 8)
- **Objective:** add evals during the build, plus security testing including an agent-driven pen test, then fix what they find.
- **Outcome / artifact:** `evals/` (a small set of checks that grade the agent's output against the spec, such as "does every story have a passing check?"); a dependency/image scan report; a **pen-test findings list** with at least one finding triaged and fixed and re-promoted.
- **Demo (7 min):** facilitator shows an eval catching a regression an agent introduced; runs a scoped pen-test agent against the team's **own QA namespace** and reads the findings; stresses the rules of engagement: *own namespace only, lab only, no real data*.
- **Build (28 min):** Proof Owner leads. Operator runs the pen-test agent within the written scope. Spec Owner ranks findings by user impact. Pipeline Owner adds the evals/scan as a pipeline step [ASSUMPTION: CI stage].
- **Done-check:** evals run in the pipeline; findings list has severity + decision for each; one fix merged and promoted at least to QA.
- **Catch-up:** `cp5-hardened` (evals + canned findings to triage).
- **Safety:** pen-test scope is the team's own namespace only. The facilitator confirms scope before any run.

### Lab 6: The agent queue (spine step 9)
- **Objective:** let a queue of agents run the SE process end-to-end, so when one task finishes the next starts.
- **Outcome / artifact:** `queue/` (or labeled issues) with ≥3 ordered tickets, including a spec-driven feature, a fix from Lab 5, and an eval/test task; a runner config with budgets and stop rules; at least one ticket completed and moved through the pipeline with no human typing.
- **Demo (4 min):** facilitator shows the queue picking up ticket 2 after ticket 1 finishes, a PR opening, and the pipeline deploying to Dev; a stop rule halts a runaway task. Mention the demo project that has been running since 9:20.
- **Build (21 min):** Spec Owner leads ticket writing and order. Operator wires the queue to OpenCode (non-interactive runs) [VERIFY the OpenCode non-interactive mode and flags]. Pipeline Owner confirms the runs land via PRs, not direct pushes. Proof Owner defines the stop rules and what is auto-merged vs human-approved (**recommend: human approves the Prod promotion**).
- **Done-check:** ≥1 ticket moves from queued to deployed in Dev without a human editing code; the stop rule is written down.
- **Catch-up:** `cp6-queue` (preconfigured queue with tickets).

---

## 4. Slide section overview (~30 slides, short, because the day is mostly hands-on)

Rule: one idea per slide, assertion headline, visual proof, ≤6 words of body text. Scripts go in the speaker notes. Every number gets a "so what" (none are planned: no stats are used until sourced).

**A. Open (9:00–9:20): the destination**
1. *"Hands off the keyboard."* Black slide, one line. This is the hook, then straight into the live demo.
2. *(Live demo, no slide)*: spec → OpenCode → Git → Flux → Dev → QA → Prod, then eval and pen-test, then the queue launched.
3. *"That was nine steps and one loop."* Spine diagram, steps 1–9 lit in order.

**B. Frame (9:20–9:35)**
4. *"Today you own the problem, not the typing."* Two columns: what humans own and what agents do.
5. *"Humans own the problem and the proof."* The big idea, plain text.
6. *"Four seats, one team: each seat leads labs."* Role grid with lab chips.
7. *"Pick a problem you can ship by 2:30."* Topic cards and the guardrail checklist.
8. *"Every lab: see it, do it, prove it."* Lab rhythm strip (demo → build → done-check).

**C. Labs 1–2 (specs and the loop)**
9. *"A spec is a contract the agent can't misread."* Vague vs tight spec, side by side.
10. *"Acceptance criteria are checks you can run."* One story to one runnable check.
11. *"Agents work in loops: plan, edit, run, check."* Loop diagram with a human gate at "review".
12. *"Small tasks beat big prompts."* One big prompt vs six small tasks.
13. *"Memory stops the agent re-learning your project."* Project notes file feeding sessions [VERIFY OpenCode memory specifics before this slide is finalized].
14. *"You review diffs, not keystrokes."* A diff with an accept/reject stamp.

**D. Lab 3 (shipping)**
15. *"Git is the only door to production."* Single arrow: PR → main → cluster.
16. *"Flux makes the cluster match Git."* Reconcile loop: Git → Flux → NKP [VERIFY any NKP-specific detail].
17. *"A failed reconcile is information, not an outage."* Screenshot of a Flux error and the fix.

**E. Lab 4 (promotion)**
18. *"Promotion moves evidence forward, not just code."* Feature → Dev → QA → Prod, with a gate and evidence at each arrow.
19. *"A green deploy is not a working feature."* "Deployed" vs "meets acceptance criteria".

**F. Lab 5 (proof and security)**
20. *"Evals are tests for the agent's work."* Spec criteria to eval to pass/fail.
21. *"Attackers will use agents too, so test with one."* Pen-test agent loop against QA.
22. *"Agent pen testers need rules of engagement."* Scope box: own namespace, lab only, no real data.
23. *"Findings need an owner and a decision."* Triage table: severity, owner, fix/accept.

**G. Lab 6 (the queue)**
24. *"When one task finishes, the next starts."* Queue conveyor diagram.
25. *"Queues need budgets, scopes and stop rules."* Three guardrail dials.
26. *"Automation raises the bar on human judgment."* Where humans stay in the loop: spec, approval of Prod, stop rules.

**H. Showcase and close (14:30–15:00)**
27. *"Show what shipped, not what you built."* Showcase running order and the 4-minute template: problem, live app in Prod, queue run, one lesson.
28. *"While we worked, the queue kept working."* **The reveal.** Demo-project history from 9:20 to now (real data only; fallback below).
29. *"Your Monday: one ticket, one spec, one loop."* A three-step call to action.
30. Final line, full black: *"Hands off the keyboard. Eyes on the evidence."* **No "Questions?" slide.**

**Closing script note:** Q&A is taken at 14:50–14:53, *before* the final close. After the reveal, say: "At nine o'clock I took my hands off the keyboard. You spent the day learning why that's safe: you own the problem, you own the proof, and the loop does the rest. Pick one real ticket on Monday. Hands off the keyboard. Eyes on the evidence." Walk off on the last word.

---

## 5. Topic menu and original-problem template

Every topic: small web app or API, one service, simple data store, no real or customer data, no external credentials, verifiable by acceptance checks.

| # | Topic | One-line problem | Why it suits the workflow | Stretch goal |
|---|---|---|---|---|
| 1 | **Partner Deal-Intake Tracker** | Requests arrive by email and spreadsheet, so nobody knows the status. | Clear users and statuses; easy acceptance checks; non-engineers know the domain. | Role-based approval step (Prod promotion mirrors the approval idea). |
| 2 | **Lab Equipment Check-Out Board** | People double-book shared gear, and nobody knows who has what. | Tiny data model; obvious QA cases (double-booking); fast to demo. | Overdue reminders as a queue ticket. |
| 3 | **Support-Ticket Triage Board** | Tickets arrive unsorted, so urgent ones wait. | Rule-based priority is easy to spec and to eval; no model call needed. | Add an eval comparing agent-suggested priority to the team's rules. |
| 4 | **Customer Onboarding Checklist Portal** | New customers miss steps because the checklist lives in a document. | Spec is the checklist itself; clear done-state; natural promotion story. | Progress report page exported as CSV. |
| 5 | **Resource-Sizing Estimator** | Sales engineers hand-calc CPU/RAM/storage estimates and get them inconsistent. | Pure functions mean great evals; rules are visible in the spec. | Save and compare scenarios. |
| 6 | **Site-Visit Inspection Checklist** | Field checks are on paper and nobody can search or summarize them. | Forms plus a simple report; strong for non-engineers who know inspections. | Printable summary report. |

### Original-problem template (hand to teams who bring their own)
```
Problem (one sentence):
Who has it / who is the user:
How they cope today:
Smallest useful fix (the MVP):
3 user stories (max 5):
Data we need (fake data only):
Out of scope (at least 3 things):
How we will know it works (3 checks):
```
**Scope guardrails (facilitator approves by 9:35):**
- One service plus at most one simple data store (file or small database).
- ≤5 user stories; must be buildable in ~90 minutes of agent time.
- No real customer or company data; no secrets or third-party accounts.
- Must have an HTTP endpoint (or page) and a `/health` check so Flux/QA can verify it.
- No GPU, no model-training, no external system integration.
- If it fails the "2-minute test" (can the Spec Owner explain it in 2 min?), cut scope or switch to a topic from the menu.

---

## 6. Facilitator and environment prep

### Roles for the day
- **Lead (Daemon):** runs demos and time. **Floaters:** at least 2, each covering 2 teams. **Timekeeper** (could be one of the floaters) calls huddles and the checkpoint announcements.

### Prep checklist
- [ ] **[ASSUMPTION]** One NKP cluster, with per-team namespaces for Dev/QA/Prod (12 namespaces) and resource quotas, **or** one team-cluster each [VERIFY which is available].
- [ ] **[ASSUMPTION]** Flux bootstrapped on the cluster with per-team Kustomization/GitRepository paths and per-environment directories ready.
- [ ] **[ASSUMPTION]** Git host (GitHub or GitLab) with 4 team repos created from the template, branch protection on, and attendee access tested.
- [ ] **[ASSUMPTION]** Container build path agreed (CI pipeline, or a prebuilt build helper) and a registry the cluster can pull from.
- [ ] **[ASSUMPTION]** OpenCode installed on lab workstations or a lab VM per attendee; a model endpoint/key per team with rate limits checked [VERIFY OpenCode provider setup and memory feature].
- [ ] Topic starter kits built with `cp1`–`cp6` checkpoint branches for all 6 topics, plus the generic reference app for original problems.
- [ ] Pre-planted QA defect (Lab 4 demo) and canned pen-test findings (Lab 5 fallback).
- [ ] Demo project for "The Unattended Hour" running a real queue from 9:20, with a pre-recorded fallback for the reveal if it fails; the reveal shows only what actually happened.
- [ ] Every demo has a recorded backup clip; PDF of the slides; spare laptop; offline copy of the specs.
- [ ] Printed role cards, topic cards, lab one-pagers (objective, outcome, done-check, catch-up branch).
- [ ] Rehearsal: run the full 9-step demo end to end at least 3 times, film one, and time each section.
- [ ] Dry run with 2 volunteers acting as one team (mixed engineer / non-engineer), to calibrate lab timings.
- [ ] Pen-test scope statement written and reviewed with the lab owner; **confirm authorization** before use.

### Risks and mitigations
| Risk | Mitigation |
|---|---|
| Agent runs take too long or stall | Timebox each loop; small tasks; Operator reviews diffs while the agent runs; catch-up branches at every checkpoint. |
| Lab cluster contention (4 teams on shared resources) | Per-team namespaces and quotas; stagger first deploys (Teams A/B, then C/D); keep images small; pre-pulled base images. |
| Model endpoint rate limits or an outage | Per-team keys; local fallback of recorded runs; cache of reference outputs; `cp` branches. |
| Non-engineers stuck on Git/terminal | Pipeline Owner seat uses templates; floater pairs with them; Spec/Proof seats don't need a terminal. |
| Teams over-scope their problem | Facilitator approval gate at 9:35; non-goals list in Lab 1 done-check; stretch goals only after Lab 4. |
| Flux/NKP misconfig blocks a team in Lab 3 | Pre-tested template; floater on call; `cp3-dev`. |
| Pen-test agent leaves its scope | Written scope; own-namespace RBAC only [VERIFY]; facilitator confirms scope before each run; stop rule. |
| Time slips | Fixed cut points: Lab 3 must end by 11:55; Lab 5 by 13:50. Showcase shrinks to 3 min per team if needed. Never cut the reveal or the close. |
| Live demo fails | Recorded clip for each lab demo; reference branches. |
| Reveal shows nothing | Fallback is recorded history from the rehearsal, labelled as such. Never fake it. |
