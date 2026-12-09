# Lab 1 · numbered copy-and-paste sheet

**Use the indicated window.** Agent responses below are illustrative expectations from the rehearsal, not a recorded live OpenCode/NAI transcript. Check actual outcomes; never approve an unexpected diff.


**Objective:** turn "complaints keep missing the 56-day deadline" into a one-page problem statement and a spec with **exactly 5 stories**, each with a check that anyone can read and the tester can automate.

**Expected outcome:** `problem.md` and `spec.md` committed and pushed, with the Spec Owner's initials on the spec.

> **Watch the demo first (6 min).** The facilitator shows `spec-writer` asking clarifying questions and pushing back on a feature that's too big. Notice that the agent writes *checks*, not code.

**Concept:** a *spec* is the contract between your team and the agents: if it isn't in `spec.md`, the builder won't build it.

### Step 1.1 · SPEC OWNER + AGENT OPERATOR: switch OpenCode to spec-writer
In Terminal 1 (OpenCode is open), press `shift+tab` until the bottom bar shows **spec-writer** (V1: `Tab`).
**You should see:** the agent name `spec-writer` in the status bar.
**If not:** use `ctrl+x` then `a` and pick it from the list. If it's missing, quit and restart `opencode` in the team's staged Workspace folder. Agents load from `.opencode/agents/` in the folder where OpenCode starts.

### Step 1.2 · SPEC OWNER: start the spec with the saved command
Type this (you can edit the words in quotes to match how *you* see the problem):
**1.01 · AGENT CHAT — OpenCode (or Claude Code equivalent)**

```text
/write-spec "Our complaints team gets complaints by phone, web, email and in branches. Each one must get a final response within 56 calendar days, and the clock cannot be paused. Today people copy complaints into a spreadsheet, guess the category, and count days by hand, so some cases get close to the deadline before anyone notices. Acknowledgement letters are written from scratch and sometimes promise things we cannot promise. We want a tool that classifies each complaint, shows the deadline and days left, sorts the work queue by urgency of the clock, and drafts an acknowledgement letter that a person approves before anything goes out. Synthetic data only."
```
**You should see:** spec-writer asks up to 3 questions, one at a time (for example *"Who approves letters?"*).
**If not:** if it starts writing code, say: `Stop. You only write problem.md and spec.md.` If `/write-spec` isn't recognized, paste the text without `/write-spec` and add "Use the day56-spec-format skill."

### Step 1.3 · SPEC OWNER: answer the questions in plain words
Good answers are short and concrete. For example:
- *Who uses it?* "A complaints analyst. A team lead approves letters."
- *What counts as received?* "The date the customer first contacted us, entered by the analyst."
- *Any languages?* "English and French complaints come in, but the MVP letter is English only."

### Step 1.4 · EVERYONE: review problem.md (5 minutes)
spec-writer shows `problem.md` and waits. Open it in Terminal 3:
**1.02 · TERMINAL — integrated VS Code terminal**

```bash
cat problem.md
```
Check against this list (SO decides):
- [ ] Says who has the problem and what it costs them, **with no invented statistics**
- [ ] Mentions the 56-day rule and the no-pause rule only as the `deadline-rules` skill states them
- [ ] Has an *Out of scope* list (no sending email, no real data, no login, no final-response letters)

Then in OpenCode type `ok` (or tell it what to change).

### Step 1.5 · SPEC OWNER: review spec.md
spec-writer writes `spec.md` with 5 stories. Read it aloud to the team. Expect stories close to these:
1. Log a complaint (text, received date, channel)
2. See the AI classification with reasons
3. See the 56-day deadline and days left, calculated by the app, with no pause
4. Get a draft acknowledgement that names the deadline date and makes no promises
5. Approve / Edit / Reject the draft with a logged decision, and a queue sorted by days left

**Each role checks one thing:**
- **QO:** every story has at least one *Given / When / Then* check with real example values (for example *Given a complaint received 2027-01-10, then the deadline shows 2027-03-07*).
- **PO:** nothing needs new infrastructure (no new database server, no email server).
- **AO:** each story looks buildable in about 30 minutes of agent time. Too big? Ask spec-writer to split it or park it under *Not now*.
- **SO:** the non-goals are listed. Then add your initials and the time to the `Status:` line.

To ask for a change, type for example:
**1.03 · AGENT CHAT — OpenCode (or Claude Code equivalent)**

```text
Story 3: add a check that a complaint received 2028-01-10 has deadline 2028-03-06 (leap year). Move "French letters" to Not now.
```

### Step 1.6 · PIPELINE OWNER: commit and push the spec
**1.04 · TERMINAL — integrated VS Code terminal**

```bash
git add problem.md spec.md && git commit -m "Lab 1: problem and spec agreed" && git push origin main
```
**You should see:** `main -> main`. **No pipeline run starts.** The workflow ignores changes to `.md` files on purpose, so documents don't rebuild the app.
**If not:** `rejected`: run `git pull --rebase origin main` and push again.

### ✅ Lab 1 done-check (SO signs off)
- [ ] `spec.md` has **5 stories or fewer** (5 is the target)
- [ ] Every story has **at least one runnable check** with concrete values
- [ ] Non-goals are written down
- [ ] It's MVP-sized: the AO agrees each story fits in Lab 2
- [ ] Both files are pushed (`git log -1 --oneline` shows the Lab 1 commit)

### Stuck?
| Problem | Fix |
|---|---|
| spec-writer writes 8–10 stories | `Keep exactly 5. Move the rest to "Not now".` |
| Checks are vague ("works well") | `Rewrite every check as Given/When/Then with example values a tester can run.` |
| It invents numbers ("30% of complaints…") | `Remove all statistics that are not in the deadline-rules skill.` |
| It wants to edit other files | That's blocked by its permissions. Say `Only problem.md and spec.md.` |

### Catch-up (behind at 10:15? use the checkpoint spec)
**1.05 · TERMINAL — integrated VS Code terminal**

```bash
scripts/catch-up.sh cp1-spec
```
This copies the bundled draft `problem.md` and `spec.md` locally if neither exists. It does not touch deployment files or push. Read both, add the Spec Owner’s initials and time, then complete Step 1.6. If either file already exists, review the matching checkpoint under `checkpoints/cp1-spec/` manually.

---

