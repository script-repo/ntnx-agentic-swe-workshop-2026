# Facilitator Run-of-Show: Agentic SE Workshop (v1)

Companion to `workshop-design-v1.md`. Same big idea, roles, lab sequence, timings and catch-up branches.
**Big idea:** *Humans own the problem and the proof; agents do the loop.* **Slogan:** *Spec in, proof out.*

**Conventions**
- Times are America/Toronto, 24-hour clock. "Cum." = elapsed since 9:00.
- Slides are referenced as **Section · "assertion headline"** from v1 §4. The deck is being built separately, so slide numbers are not used here.
- Cues: `[PAUSE 2s]` `[WALK to ...]` `[SLOW]` `[LOUDER]` `[EYE CONTACT: ...]` `[GESTURE: ...]`; **bold** = the one word to stress. "Say" lines are key lines, not a full script. Speak about 130-150 words per minute.
- **[VERIFY]** = product-specific detail to confirm against the lab's OpenCode / Flux / NKP versions. **[ASSUMPTION]** = lab prerequisite not yet confirmed.
- Roles: **Spec Owner (SO), Agent Operator (AO), Pipeline Owner (PO), Proof Owner (QO)**. Facilitator team: **Daemon (lead)**, **Floater 1 (tables A+B)**, **Floater 2 (tables C+D)**; one floater doubles as timekeeper.
- **Demo project.** Daemon's demo app for all demos is one small, made-up app (facilitator's choice, **not** one of the six topics, so no team's answer is given away). **The Unattended Hour project** is a *separate* repo and namespace with its own queue.

---

## Part 1: Prep checklists

### T-1 week
- [ ] Confirm lab: one NKP cluster with per-team Dev/QA/Prod namespaces (12 namespaces) with quotas, **or** a cluster per team [VERIFY which]. Confirm headroom for 4 teams plus the Unattended Hour project.
- [ ] Confirm Flux is bootstrapped, with per-team GitRepository/Kustomization paths and per-environment directories [VERIFY against lab Flux version].
- [ ] Create 4 team repos from the template on GitHub or GitLab; branch protection on; test attendee access with a throwaway account.
- [ ] Agree the image build path (CI, or a prebuilt build helper) and the registry; test a pull from the cluster [ASSUMPTION].
- [ ] OpenCode on the lab workstations or VMs; model endpoint and per-team keys; **load-test 4 teams at once** and note the rate limits [VERIFY provider setup, memory feature, non-interactive mode and flags].
- [ ] Build `starter-kits/` checkpoint branches `cp1-spec` … `cp6-queue` for all 6 topics, plus the generic reference app for original problems.
- [ ] Pre-plant the Lab 4 QA defect; prepare canned pen-test findings for the Lab 5 fallback.
- [ ] Write the pen-test scope statement; review it with the lab owner; **get authorization in writing** before any pen-test run.
- [ ] Prepare the Unattended Hour: ticket list, budget and stop rules, logging to a file Daemon can show; **record a full rehearsal run** and label it with the date: "RECORDING from rehearsal on [date]".
- [ ] Rehearse the 9-step demo end to end 3+ times out loud; film one; mark the time of each section.
- [ ] Dry run with 2 volunteers acting as a team (one engineer, one non-engineer) to calibrate lab timings.
- [ ] Record a backup clip for every demo (Opening, Labs 1-6).
- [ ] Send attendees the one-pager and pre-work: GitHub or GitLab account, laptop, Wi-Fi.
- [ ] Order printed role cards, topic cards, lab one-pagers (objective, outcome, done-check, catch-up branch), countdown timer, a bell or chime.

### T-1 day
- [ ] Re-run the full demo against the production lab; **freeze** versions (no upgrades).
- [ ] Check all 12 team namespaces: quotas, RBAC (pen-test scoped to own namespace only [VERIFY]), registry pull, ingress hostnames and DNS.
- [ ] Verify Flux reconciles a hello app in each team's Dev path.
- [ ] Check model endpoint: keys valid, rate limits known, spend cap set. Test the fallback endpoint if one exists.
- [ ] Verify every attendee account has repo access (or use the sign-in sheet).
- [ ] Charge laptop and clicker; spare laptop with offline copies of: the slides (PDF), specs, kits, recordings.
- [ ] Hotspot tested as a Wi-Fi fallback; local mirror of the kits on a USB stick.
- [ ] Check room: HDMI/USB-C adapters, projector at back-row legibility (terminal font ≥ 20pt), the timer on a second screen, chairs in 4 team pods.
- [ ] Print and cut the catch-up cards (cp branch names and clone commands).

### T-60 min (8:00-9:00)
| Clock | Task |
|---|---|
| 8:00 | Arrive. Power, projector, clicker, timer, chime. Lay out pods A-D with role cards and topic cards. |
| 8:10 | Cluster health: nodes Ready; Flux reconciling the 4 team Dev paths and the demo project [VERIFY commands]. |
| 8:20 | Model endpoint: one real call per team key; note latency. If slow or down: see Contingency B. |
| 8:30 | Pre-flight the **Unattended Hour** queue: dry-run one ticket; confirm logging; confirm it **cannot touch Prod of any team** or other namespaces. Do not start the real queue yet (it starts at 9:18). |
| 8:40 | Open demo environment in the final screen layout: terminal (≥20pt), browser tabs (app Dev/QA/Prod, Git host, Flux status), slides on screen 2. Close notifications. |
| 8:45 | Floaters walk each pod: test one Git login and one OpenCode start per seat as people arrive. |
| 8:50 | Doors open; coffee; seat teams in pods. Slide A is on screen: black. |
| 8:57 | Timekeeper starts the clock at 9:00. Daemon at the front, not touching the laptop. Silence. |

---

## Part 2: Minute-by-minute run-of-show

### Block 1 · 9:00-9:20 · 20 min · Opening: end-to-end demo (Cum. 0:20)
**Slides:** A · "Hands off the keyboard." → *(live demo)* → A · "That was nine steps and one loop."
**Demo app:** the facilitator's demo app (a small made-up app, not a team topic), pre-warmed session.

| Clock | What Daemon says / does | Teams |
|---|---|---|
| 9:00-9:02 | **Hook.** Black slide. [PAUSE 3s] Hands visibly off the keyboard. Say: "In twenty minutes I'm going to build and ship an app. And I won't **touch** the keyboard once I've handed over the spec." [PAUSE 2s] [EYE CONTACT: back row] "Watch what I *do* with my hands instead." | Watch |
| 9:02-9:05 | Show `spec.md`, already written. Say: "This is the only thing a human has to get **right**." Point to the acceptance checks. Say: "Spec in, proof out." [WALK to screen, GESTURE: tap the checks] | Watch |
| 9:05-9:11 | Hand the spec to **OpenCode**: ask for a plan, then tasks, then run the loop. Show plan → edit → run checks → fix. Cap: 6 min; time-compress with narration. [VERIFY OpenCode commands and UI] | Watch; floaters check seats |
| 9:11-9:16 | Code lands in Git: PR, merge. Flux reconciles to Dev (generic: Git → Flux → NKP). Promote Dev → QA → Prod; show the gate at each step. [VERIFY Flux/NKP specifics] | Watch |
| 9:16-9:18 | Show an eval catching something and a pen-test agent's findings list (in the demo's own QA namespace). Say: "Attackers will use agents too. So do we." | Watch |
| 9:18-9:20 | **Start the Unattended Hour queue** on its own project. [PAUSE 2s] Step **away** from the laptop; hands up. Say: "That queue keeps running while we work. I'll tell you what it did at ten to three." Click to **A · "That was nine steps and one loop."** Walk the nine steps lit in order. | Watch |

**Transition:** "You just watched the destination. Now let's pick your **seats**, and your problem."
**Contingencies:**
- Agent run slow or stuck: cut the live run at 6 min and switch to the pre-run branch (say so: "Here's the run I did this morning"). Never wait silently.
- Model endpoint down: play the recorded Lab 2 run; move on. See Contingency B.
- Flux won't reconcile: show the error, say "failed reconcile is information" (matches Lab 3 slide), then use the recorded clip.
- Queue won't start: show the labelled recording at the reveal; do not fake results (Contingency G).

### Block 2 · 9:20-9:35 · 15 min · The spine, teams, roles, topic pick (Cum. 0:35)
**Slides:** B · "Today you own the problem, not the typing." → B · "Humans own the problem and the proof." → B · "Four seats, one team: each seat leads labs." → B · "Pick a problem you can ship by 2:30." → B · "Every lab: see it, do it, prove it."

| Clock | Daemon | Teams |
|---|---|---|
| 9:20-9:24 | Say: "Today you own the problem, not the **typing**." [PAUSE] Show the two-column slide: what humans own vs. what agents do. Say: "Humans own the problem and the **proof**. Agents do the loop." Repeat the line, slower. | Listen |
| 9:24-9:27 | Role grid: one sentence per seat, naming which labs each leads. Say: "Every seat leads at least one lab. Nobody **watches** today." Teams assign seats; non-engineers are encouraged to take Spec or Proof. | Pick seats (SO, AO, PO, QO) |
| 9:27-9:33 | Topic cards on tables. Say: "Pick one of six, or bring your own that passes the **two-minute test**." Floaters walk pods, approve original problems against the guardrails. | Choose topic; SO reads the card aloud |
| 9:33-9:35 | Show the lab rhythm strip. Say: "Every lab: **see** it, **do** it, **prove** it." Hand out lock-in cards (team name, topic, seats). | Hand lock-in card to floater |

**Transition:** "First, a ten-minute check that everyone's keyboard works. **Lab 0.**"
**Contingencies:** Team can't choose: floater assigns topic 1-6 by seat count. Original problem too big: cut to 3 stories or switch topic. Team ahead: pre-read their kit README stretch goal.

### Block 3 · 9:35-9:45 · 10 min · Lab 0: Setup & smoke test (Cum. 0:45)
**Slides:** B · "Every lab: see it, do it, prove it." (stay on this slide)
- **Demo (9:35-9:38):** open the template repo, start OpenCode, change one line, push; show the hello page update. [VERIFY OpenCode start command]
- **Build (9:38-9:45):** AO starts OpenCode and connects it to the lab model endpoint; PO checks repo and cluster access; SO and QO read the topic kit README.
- **Say:** "If your hello page loads, you're **in**."
- **Done-check:** hello page URL loads; each member names their role. At 9:44 timekeeper calls "one minute".
- **Catch-up:** pre-seeded repo with a working hello app.
- **Transition:** "Now the part that decides the whole day: the **spec**."
- **Contingencies:** Git login fails: floater uses the sign-in sheet and a shared lab account. OpenCode won't start: pair with a team whose seat works; floater fixes in the background. Model endpoint down: Contingency B.

### Block 4 · 9:45-10:20 · 35 min · Lab 1: Problem → Spec (Cum. 1:20)
**Slides:** C · "A spec is a contract the agent can't misread." → C · "Acceptance criteria are checks you can run."
- **Objective / outcome:** `problem.md` and `spec.md` (≤5 stories, a check per story, non-goals) committed to a feature branch.
- **Demo (9:45-9:51):** a vague one-liner → problem statement → spec. Show the side-by-side from the pre-captured runs (vague spec = vague app). Say: "A spec is a contract the agent can't **misread**." [PAUSE] "If you can't write the check, you haven't written the **requirement**."
- **Build (9:51-10:20), SO leads:** use the kit's `problem.md` and `spec.md` skeletons; QO turns criteria into checks (the kit's `acceptance/` folder); AO asks OpenCode to critique the spec; PO sets up the branch and PR flow.
- **Huddle at 10:05** (script below).
- **Done-check:** ≤5 stories; ≥1 runnable check per story; non-goals listed; floater confirms MVP-sized (one service, one data store).
- **Catch-up:** `cp1-spec` for the chosen topic (or generic reference spec for original problems).
- **Transition (10:19):** "Spec committed? Good. **Break**. When you're back, the agent does the typing."
- **Contingencies:** Team over-scoped: floater cuts to 3 stories; move the rest to non-goals. SO is stuck: floater asks "who is the user and what do they do first?" Team ahead: write a second set of negative-case checks.

### Break 1 · 10:20-10:35 · 15 min (Cum. 1:35)
Run the **Break reset checklist** (Part 3). Priority during this break: check model endpoint latency; confirm every team has `spec.md` committed or has taken `cp1-spec`; start screen on **C · "Small tasks beat big prompts."** (idle slide).
- **Unattended Hour check (Daemon, 30 s):** peek at the queue log. Do not intervene or show the room.

### Block 5 · 10:35-11:20 · 45 min · Lab 2: Spec → OpenCode → MVP (Cum. 2:20)
**Slides:** C · "Agents work in loops: plan, edit, run, check." → C · "Small tasks beat big prompts." → C · "Memory stops the agent re-learning your project." → C · "You review diffs, not keystrokes."
- **Objective / outcome:** a running MVP on the branch; local checks pass; project instructions/memory file updated [VERIFY OpenCode memory mechanics and file name].
- **Demo (10:35-10:43):** split a spec into 4-6 tasks; run one loop (plan → edit → run → check → fix); show a bad diff being **rejected** and a corrective instruction going in. Say: "You review **diffs**, not keystrokes." [PAUSE] "The agent is fast. It is not **right**. That's your job."
- **Build (10:43-11:20), AO leads:** use the kit's `prompts/lab2-*` prompts; AO feeds tasks one at a time; QO runs `acceptance/` after each task; SO answers scope questions; PO prepares the Dockerfile and manifests (kit `deploy/`) for Lab 3.
- **Huddle at 11:00.**
- **Done-check:** acceptance checks pass locally; app starts; one commit per task; AO can point to a diff they rejected or changed.
- **Catch-up:** `cp2-mvp`.
- **Transition (11:19):** "It runs on your machine. That's not **shipped**. Next: Git, Flux, Dev."
- **Contingencies:** See Contingency A (slow or stuck agent) and B (endpoint down). Team ahead: start on the stretch goal in a feature branch (not main).

### Block 6 · 11:20-11:55 · 35 min · Lab 3: Git → Flux → Dev (Cum. 2:55)
**Slides:** D · "Git is the only door to production." → D · "Flux makes the cluster match Git." → D · "A failed reconcile is information, not an outage."
- **Objective / outcome:** merged PR; image built [ASSUMPTION]; Flux shows the app Ready in Dev; team URL works.
- **Demo (11:20-11:26):** commit → merge → image → Flux reconcile → pod running → URL. Introduce a deliberate manifest error and show how Flux reports it [VERIFY Flux status commands/output]. Say: "Git is the only **door**. No side doors." [WALK to the diagram, tap the arrow]
- **Build (11:26-11:55), PO leads:** use the kit's `deploy/` templates (placeholders: repo URL, namespace, registry); AO helps generate manifests; QO runs the smoke check against the Dev URL; SO checks stories.
- **Huddle at 11:40.**
- **Done-check:** Dev URL passes the smoke check; Flux reports Ready [VERIFY].
- **Catch-up:** `cp3-dev`.
- **Transition (11:54):** "Before lunch, jot two **tickets** for the afternoon: what should the agents do next?"
- **Contingencies:** Contingency C (Flux) and D (cluster contention). **Hard cut at 11:55**, no extensions.

### Lunch · 11:55-12:40 · 45 min (Cum. 3:40)
- **11:55-11:58:** each team writes **2 "what's next" tickets** on a card (feature or fix). SO owns the card; floaters collect.
- Run the **Lunch reset checklist** (Part 3).
- **Unattended Hour check (Daemon, 1 min):** note progress in the log.
- Idle slide: **E · "Promotion moves evidence forward, not just code."**

### Block 7 · 12:40-13:15 · 35 min · Lab 4: Promotion path & QA (Cum. 4:15)
**Slides:** E · "Promotion moves evidence forward, not just code." → E · "A green deploy is not a working feature."
- **Energy reset (12:40-12:42):** stand up, one question: "Who has a green deploy that doesn't actually work yet?" [ASK: show of hands] Then start.
- **Objective / outcome:** app running in QA and Prod; promotion log with all three gates; one change held back by QA.
- **Demo (12:40-12:46):** promote a change; QA finds the pre-planted defect; promotion blocked; fix goes through again. Say: "A green deploy is not a working **feature**." [PAUSE]
- **Build (12:46-13:15), QO leads sign-off; PO leads promotion PRs:** the kit's `acceptance/` checks run against each environment; PO promotes via PRs (directories/overlays [ASSUMPTION]); AO fixes defects; SO checks stories in QA.
- **Optional rotation (decide at 12:40):** swap AO ↔ QO and SO ↔ PO unless the team is behind.
- **Huddle at 13:00.**
- **Done-check:** same version in QA and Prod; promotion log has 3 gates; QO can show one failing check they caught.
- **Catch-up:** `cp4-promoted`.
- **Transition (13:14):** "It's live. Now let's try to **break** it, with an agent."
- **Contingencies:** Contingency D (cluster contention: stagger promotions A/B then C/D). Team ahead: extra negative-case checks.

### Block 8 · 13:15-13:50 · 35 min · Lab 5: Evals + security + agent pen test (Cum. 4:50)
**Slides:** F · "Evals are tests for the agent's work." → F · "Attackers will use agents too, so test with one." → F · "Agent pen testers need rules of engagement." → F · "Findings need an owner and a decision."
- **Objective / outcome:** `evals/` running in the pipeline; scan report; pen-test findings triaged; ≥1 fix merged and promoted at least to QA.
- **Demo (13:15-13:22):** an eval catches an agent-introduced regression; run a scoped pen-test agent against the **demo's own QA namespace**; read the findings. **Read the rules of engagement aloud:** own namespace only, lab only, no real data. Say: "Rules of **engagement** first. Then the attack." [PAUSE] [VERIFY pen-test agent tooling]
- **Build (13:22-13:50), QO leads:** use the kit's `prompts/lab5-*` and `evals/`; AO runs the pen-test agent **after floater confirms scope**; SO ranks findings by user impact; PO adds evals/scan as a pipeline step [ASSUMPTION CI stage].
- **Huddle at 13:36.**
- **Done-check:** evals run in the pipeline; findings list has severity and decision for each; one fix merged and promoted to QA.
- **Catch-up:** `cp5-hardened` (evals + canned findings).
- **Transition (13:49):** "You've built, shipped and tested. Now let the **queue** do it for you. **Break** first."
- **Contingencies:** pen-test agent strays outside scope: **stop it immediately** (kill the run), tell the room, check the target namespace. Pen-test endpoint slow: use canned findings (`cp5-hardened`). Hard cut at 13:50.

### Break 2 · 13:50-14:05 · 15 min (Cum. 5:05)
Run the **Break reset checklist**. Extra: confirm each team has ≥3 ordered tickets in `queue/` (use lunch cards); floaters pre-check each team's queue runner config against the kit `prompts/lab6-*`. Daemon: 2-minute Unattended Hour log check and decide which log excerpt to show at 14:53.

### Block 9 · 14:05-14:30 · 25 min · Lab 6: The agent queue (Cum. 5:30)
**Slides:** G · "When one task finishes, the next starts." → G · "Queues need budgets, scopes and stop rules." → G · "Automation raises the bar on human judgment."
- **Objective / outcome:** `queue/` with ≥3 ordered tickets; runner with budgets and stop rules; ≥1 ticket from queued to deployed in Dev with no human editing code.
- **Demo (14:05-14:09):** queue picks ticket 2 after ticket 1; PR opens; pipeline deploys to Dev; a stop rule halts a runaway task. Say: "When one task finishes, the next **starts**." [PAUSE] "And the stop rule is yours." Mention the Unattended Hour project: "That's the same thing running since nine-twenty." [VERIFY OpenCode non-interactive mode and flags]
- **Build (14:09-14:30), SO leads tickets, AO wires the queue:** kit's `prompts/lab6-*` tickets; PO confirms runs land through PRs, not direct pushes; QO writes the stop rules and the approval policy (**recommend: human approves Prod**).
- **Huddle at 14:19 (60 seconds).**
- **Done-check:** ≥1 ticket queued → deployed in Dev without human code edits; stop rule written down.
- **Catch-up:** `cp6-queue`.
- **Transition (14:29):** "Whatever state you're in, **stop** typing. Pick the story you'll tell."
- **Contingencies:** Contingency A, B, C. Queue won't run for a team: take `cp6-queue` and show the pre-run result, **labelled**. Team ahead: add a ticket from the kit's stretch goal.

### Block 10 · 14:30-14:50 · 20 min · Closing showcase (Cum. 5:50)
**Slides:** H · "Show what shipped, not what you built."
- **Order:** draw at 14:28. Timer protocol (Part 3).
- **Say (14:30):** "Show what **shipped**, not what you built." Four minutes each: problem, live app in Prod, queue run, one lesson.
- 14:30-14:34 Team 1 · 14:34-14:35 changeover · 14:35-14:39 Team 2 · 14:39-14:40 changeover · 14:40-14:44 Team 3 · 14:44-14:45 changeover · 14:45-14:49 Team 4 · 14:49-14:50 reset for Q&A.
- Team demo fails: show the catch-up branch result, **labelled**; keep the clock.
- **Transition (14:49):** "That's four teams who shipped. Before I show you my queue, I want your **questions**."

### Block 11 · 14:50-15:00 · 10 min · Q&A, the reveal, close (Cum. 6:00)
Order follows v1: Q&A **before** the final close; the reveal then carries the close.
| Clock | Daemon |
|---|---|
| 14:50-14:53 | **Q&A (3 min).** Repeat each question, answer, bridge back to the big idea. Take 3-4 questions. Say at 14:52: "Last question." |
| 14:53-14:56 | **The reveal. Slide H · "While we worked, the queue kept working."** Open the Unattended Hour log and Git history. Read the **real** timestamps. Say: "At nine-twenty I took my hands off the keyboard. Here's what happened while we worked." [PAUSE] Read what completed, what stopped and why, honestly. If something failed, say so: "That's the stop rule doing its **job**." If the live run failed, show the labelled recording and say "This is the recording from rehearsal on [date]." |
| 14:56-15:00 | **Close.** Slide H · "Your Monday: one ticket, one spec, one loop." [SLOW] "You own the problem. You own the **proof**. The loop does the rest." Black slide: "Hands off the keyboard. Eyes on the evidence." [PAUSE 3s] Walk off on the last word. No "Questions?" slide, and no extra thank-you after the line. |

### Teardown · 15:00-15:30
- [ ] Stop the Unattended Hour queue; save its log and Git history to the facilitator archive.
- [ ] Export each team's repo link and promotion log (ask teams to keep their repos).
- [ ] Snapshot lab state (namespaces, Flux status) for the debrief.
- [ ] **Revoke** model keys, repo tokens, and pen-test permissions; stop spend.
- [ ] Remove team namespaces after the retention window agreed with the lab owner [ASSUMPTION].
- [ ] Collect feedback; collect printed cards; photograph the whiteboards.
- [ ] Facilitator debrief (15 min): where did timings slip, which checkpoints used catch-up, which risks fired.

---

## Part 3: Reusable scripts and protocols

### Checkpoint-huddle script (2 minutes, at each build midpoint)
Timekeeper calls it, Daemon speaks. [LOUDER] "**Hands off**, eyes up. [PAUSE 2s] One sentence per team: where are you against the done-check?" Point at each pod in order A → D.
- Each lead answers with one of: **"On track"**, **"Behind by one thing: [x]"**, **"Ahead"**.
- If **behind**: "You can take the checkpoint branch **now**, no penalty. Say 'catch-up'." Floater hands the cp card.
- If **ahead**: "Open the kit's stretch goal in a feature branch. Do not touch main."
- Close: "**Back** to work. Next huddle at [time]."
- Floaters log each team's status in the facilitator tracker (team, lab, status, catch-up used).

### Break reset checklist
- [ ] Timer on screen, chime ready; restart clock at the exact return time.
- [ ] Model endpoint latency check; cluster health glance.
- [ ] Next lab's idle slide on screen; next demo environment pre-loaded.
- [ ] Floaters confirm each team's done-check state or catch-up branch.
- [ ] Open windows, water, power strips; reset projector if it slept.
- [ ] Daemon: 30-second Unattended Hour log peek; don't intervene.
- [ ] Two-minute warning announcement before restart.

### Lunch reset checklist (in addition)
- [ ] Collect the "what's next" cards; type or photograph them.
- [ ] Re-test Git and OpenCode for any seat that failed in the morning.
- [ ] Clean up stuck pods/namespaces; check quotas ahead of the afternoon's heavier load.
- [ ] Rebuild the Lab 4 demo state (pre-planted defect restored).
- [ ] Check network from the afternoon seats; confirm hotspot ready.
- [ ] Decide whether to run the optional role rotation at 12:40.
- [ ] Daemon eats; rehearse the Lab 4 and 5 openings once.

### Showcase timer protocol
- **Slot:** 4:00 per team, visible countdown on the second screen; changeover 1:00.
- **Run:** 0:00-1:00 SO frames the problem; 1:00-3:00 AO and PO show the live app in Prod and the queue run; 3:00-3:45 QO shows one failing check they caught; 3:45-4:00 any seat gives one lesson.
- **Signals:** chime at **3:00** (amber: wrap the demo); chime at **3:45** (red: last lesson); two chimes at **4:00** (hard stop, the floater walks forward).
- **Order:** drawn at 14:28. Next team connects during the changeover.
- **If a team demo breaks:** show the catch-up branch result, labelled, and keep the clock.
- **If behind schedule:** shrink to **3:00 per team** (frame 0:45; demo 1:30; QO 0:30; lesson 0:15). Do **not** cut the reveal or the close.
- Daemon thanks each team by name in one sentence, then moves on.

### Contingency playbook (all scenarios)
| ID | Scenario | Immediate action (≤2 min) | Fallback | What Daemon says |
|---|---|---|---|---|
| **A** | **Agent run is slow or stuck** | Operator cancels the run, splits the task smaller, re-issues; floater checks the model endpoint | Take the next `cp` branch for that lab; the team keeps its spec | "Slow agent? Make the task **smaller**." |
| **B** | **Model endpoint is down or rate-limited** | Floater switches that team to the backup key/endpoint [ASSUMPTION]; stagger runs across teams | Use recorded lab runs and `cp` branches; teams review diffs and run checks on the pre-built code | "The tool is down. The **spec and the proof** are still yours." |
| **C** | **Flux won't reconcile** | PO reads the Flux error message with the floater [VERIFY commands]; check the manifest path, namespace and image reference | `cp3-dev` (pre-validated manifests); floater applies the fix | "A failed reconcile is **information**." |
| **D** | **Cluster contention** | Stagger deploys (A/B, then C/D); check quotas; floater clears stuck pods in the team's own namespace only | Teams share a pre-built Dev; demo from the recorded promotion | "Four teams, one cluster: take turns. Sound familiar?" |
| **E** | **A team is behind** | At the huddle or when noticed, offer the next `cp` branch with no penalty; note it | `cpN` for the lab; sit the lagging seat with the lead | "Catch-up is a **feature**, not a failure." |
| **F** | **A team is ahead** | Point at the kit's stretch goal; use a feature branch, not main | Add negative-case checks; extra queue tickets | "Done early? Ship the **stretch**." |
| **G** | **Wi-Fi fails** | Switch the facilitator laptop to the hotspot; teams to the hotspot or wired where possible | Local mirror of kits on USB; recorded demos; PDF slides; teams read specs offline and review `cp` branches printed | "No network? Then we review **evidence** offline." |
| **H** | **Unattended Hour queue fails** | Don't intervene during the day except to read the log; record what failed and when | At 14:53 show the **labelled recording from rehearsal** and say so clearly; also show the real log of what happened, even if it failed. **Never fake the result.** | "This is the recording from rehearsal on [date]. The live queue stopped at [time] because [reason]." |
| **I** | **Pen-test agent leaves scope** | Kill the run, notify the room, inspect the namespace | Canned findings from `cp5-hardened` | "That's why we wrote **rules of engagement**." |
| **J** | **Projector/laptop failure** | Swap to the spare laptop | PDF slides and a clicker; narrate the demo from recordings | "Fallbacks are part of the **process**." |
| **K** | **Time is slipping** | Hard cuts: Lab 3 ends 11:55, Lab 5 ends 13:50 | Showcase shrinks to 3:00 per team | "We're on the clock; ship what you **have**." |
