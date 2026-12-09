# Lab 2 · numbered copy-and-paste sheet

**Use the indicated window.** Agent responses below are illustrative expectations from the rehearsal, not a recorded live OpenCode/NAI transcript. Check actual outcomes; never approve an unexpected diff.


**Objective:** the builder agent builds the app in **7 small tasks** (one commit each) that cover all 5 stories: classify a complaint with the private model, start the 56-day clock, show days remaining, and draft an acknowledgement a human approves.

**Expected outcome:** on the VM, `MOCK_LLM=1 python -m pytest -q` passes, the app runs at `http://localhost:8000`, and `git log` shows one commit per task. The AO can point to at least one diff they rejected or changed.

> **Watch the demo first (8 min).** The facilitator runs one task end to end: the agent restates the task, lists files, waits for "go", writes code and a test, runs the tests, shows the diff and asks to commit. Then the facilitator **rejects** a diff on purpose and the agent redoes it. That's the habit for today: *you are the reviewer, not the typist.*

**Concepts:**
- **Diff:** the exact lines an agent added (+) or removed (−).
- **Test:** a small program that checks the code does what the spec says.
- **Mock mode** (`MOCK_LLM=1`): the app pretends to call the AI with fixed answers, so tests are fast and never need the network.

### Step 2.1 · AGENT OPERATOR: switch to builder and check it read the rules
Switch the agent to **builder** (`shift+tab`; V1: `Tab`). Type:
**2.01 · AGENT CHAT — OpenCode (or Claude Code equivalent)**

```text
Read AGENTS.md, spec.md and docs/build-tasks.md. In 5 bullet points: the stack, the entry point, the rules you must follow, and the 7 tasks. Do not change anything yet.
```
**You should see:** FastAPI/Python, `python -m app.main`, `/health` returns ok, deadline in code, no pushing, and the 7 tasks.
**If not:** if it says `spec.md` is missing, run the Lab 1 catch-up (`scripts/catch-up.sh cp1-spec`) in Terminal 2 first.

### Step 2.2 · AGENT OPERATOR: run task 1 (skeleton)
**2.02 · AGENT CHAT — OpenCode (or Claude Code equivalent)**

```text
/build-task 1 Also update tests/test_health.py so it tests the new FastAPI app with FastAPI's TestClient.
```
The builder will:
1. restate the task;
2. list the files it will touch (`app/main.py`, `requirements.txt`, `tests/test_health.py`);
3. wait for you to type `go`.

Type:
**2.03 · AGENT CHAT — OpenCode (or Claude Code equivalent)**

```text
go
```
OpenCode may ask permission to run `pip install …`. Choose **Allow once**.

**You should see:** the builder runs `MOCK_LLM=1 python -m pytest -q` (passes), then shows `git diff --stat` and proposes a commit message like `T1: FastAPI skeleton with /health`.

**AO reviews the diff before approving.** Ask yourself:
- Did it only touch the files it listed?
- Is `/health` still returning `ok`?
- Is `python -m app.main` still the way to start?

If yes, approve the commit when OpenCode asks to run `git commit` (**Allow once**).

**If not:**
- `pip` can't reach the internet: tell the facilitator [FACILITATOR SETUP] (the VM needs PyPI or a mirror).
- The test fails twice: type `Show me the failing test output and explain it in one sentence, then fix only that.`

### Step 2.3 · QUALITY: check independently after every task
In **Terminal 3**:
**2.04 · TERMINAL — integrated VS Code terminal**

```bash
. .venv/bin/activate && pip install -q -r requirements.txt && MOCK_LLM=1 python -m pytest -q && git log --oneline -5
```
**You should see:** all tests pass and a new `T1:` commit at the top.
**If not:** tell the AO: "Tests fail on my side." The AO pastes your output into OpenCode.

### Step 2.4 · AGENT OPERATOR: tasks 2 and 3 (form, storage, deadline)
Run each task separately. Wait for the commit before you start the next one.
**2.05 · AGENT CHAT — OpenCode (or Claude Code equivalent)**

```text
/build-task 2
```
**2.06 · AGENT CHAT — OpenCode (or Claude Code equivalent)**

```text
/build-task 3 Use the deadline-rules skill. Include the three test anchors from the skill and a test that a future received date is rejected.
```
**Review checklist for task 3** (this is the heart of the app):
- [ ] The deadline is `received_date + 56 days`, done in code
- [ ] There is **no** pause, extend or override field anywhere
- [ ] Tests include 2027-01-10 → 2027-03-07 and 2028-01-10 → 2028-03-06

**Practice rejecting (required once in Lab 2).** If anything looks off, or just to practise, type:
**2.07 · AGENT CHAT — OpenCode (or Claude Code equivalent)**

```text
Reject. <say what is wrong, e.g. "Days remaining must be negative when overdue and shown as OVERDUE in red">. Redo the change and show the new diff.
```

### Step 2.5 · AGENT OPERATOR: task 4 (classification with the private model)
**2.08 · AGENT CHAT — OpenCode (or Claude Code equivalent)**

```text
/build-task 4 Use the complaint-taxonomy and nai-inference-client skills. Complaint text goes only in the user message inside <complaint> tags.
```
After the commit, test **one real call** against the private endpoint (QO, in Terminal 3):
**2.09 · TERMINAL — integrated VS Code terminal**

```bash
python -m app.main
```
Leave it running. In **Terminal 2** (PO):
**2.10 · TERMINAL — integrated VS Code terminal**

```bash
curl -fsSL http://localhost:8000/complaints -d "channel=web" -d "received_date=2026-12-01" --data-urlencode "text=SYNTHETIC. My credit card was charged an annual fee I was told would be waived." | grep -oE 'credit_card|fees_charges|2027-01-26'
```
**You should see:** a page or JSON containing `credit_card`, `fees_charges` and a deadline of `2027-01-26`.
**If not:**
- `classification pending`: the model call failed. Check Step 0.7 values, then look in Terminal 3 for the error line.
- `Connection refused`: the app isn't running. Start `python -m app.main` again in Terminal 3.
- [VERIFY] The exact route shape depends on what the builder wrote. Ask the builder: `What curl command tests POST /complaints?`

Stop the app in Terminal 3 with `ctrl+c` before you continue.

### Step 2.6 · AGENT OPERATOR: tasks 5, 6 and 7 (letter, decisions, queue)
**2.11 · AGENT CHAT — OpenCode (or Claude Code equivalent)**

```text
/build-task 5 Use the ack-letter-style skill. If a post-check fails, show the red "needs edit" banner and hide Approve.
```
**2.12 · AGENT CHAT — OpenCode (or Claude Code equivalent)**

```text
/build-task 6
```
**2.13 · AGENT CHAT — OpenCode (or Claude Code equivalent)**

```text
/build-task 7
```

### Step 2.7 · EVERYONE: try the app in a browser
QO in Terminal 3:
**2.14 · TERMINAL — integrated VS Code terminal**

```bash
python -m app.main
```
On **your VDI** (not the VM), open a new local terminal and create a tunnel. This forwards your VDI's port 8000 to the VM:
**2.15 · TERMINAL — integrated VS Code terminal**

```bash
ssh -N -L 8000:localhost:8000 <TEAM_USER>@app-grp-0N.<LAB_DOMAIN>
```
Then open `http://localhost:8000` in the VDI browser. For the browser-first workshop, use the facilitator's **Local app URL** instead, or the VS Code forwarded port 8000 if available; the SSH tunnel is only a fallback.

**Try it with sample complaints.** Copy one `text` value from `data/sample-complaints.csv`, for example S02 (fraud) and S08 (the injection attempt):
**2.16 · TERMINAL — integrated VS Code terminal**

```bash
cut -d, -f1-3 data/sample-complaints.csv
```
**You should see:**
- a classification with reasons;
- a deadline date and days left;
- a draft letter that names the deadline date;
- Approve / Edit / Reject buttons;
- a queue sorted by days left.

**SO:** compare what you see with each story in `spec.md` and tick the ones that work.

### Step 2.8 · QUALITY: does every story have a test? (optional, if time)
In **Terminal 3**, stop the app (`ctrl+c`) and start a *second* OpenCode session with the tester agent (it can only edit `tests/` and `evals/`):
**2.17 · TERMINAL — integrated VS Code terminal**

```bash
opencode
```
Switch to **tester** and type:
**2.18 · AGENT CHAT — OpenCode (or Claude Code equivalent)**

```text
For each story in spec.md, tell me which test proves its check. Add any missing test_story<N>_ tests, run MOCK_LLM=1 python -m pytest -q, and give me the pass/fail table.
```
Then quit this session (`ctrl+c`). The PO commits the tests:
**2.19 · TERMINAL — integrated VS Code terminal**

```bash
git add tests && git commit -m "T8: story tests" 
```

### ✅ Lab 2 done-check (AO signs off)
- [ ] `MOCK_LLM=1 python -m pytest -q` passes (QO's terminal)
- [ ] The app starts with `python -m app.main` and `/health` returns `ok`
- [ ] `git log --oneline` shows **one commit per task** (`T1:` … `T7:`)
- [ ] The AO can show **one diff they rejected or changed**
- [ ] One real classification worked against the private endpoint

### Stuck?
| Problem | Fix |
|---|---|
| The agent tries to do two tasks at once | `Stop. Only task <n>. Undo anything outside the files you listed.` |
| The agent edits `deploy/` or `.github/` | It can't (denied). If it asks, answer **Reject** |
| Tests pass for the agent but fail for the QO | Usually a missing package. QO runs `pip install -r requirements.txt` again |
| Port 8000 already in use | Someone else's app is running. `pkill -f "app.main"` (team VM only), then start again |
| Real model returns odd JSON | Ask the builder: `Make the parser tolerant: find the first { and last }, validate against the taxonomy, unknown → other.` |
| Out of time | Use the catch-up below. Your Lab 3 pipeline work is the same either way |

### Catch-up (behind at 11:15? use the checkpoint MVP)
**2.20 · TERMINAL — integrated VS Code terminal**

```bash
scripts/catch-up.sh cp2-mvp
```
Save or commit your existing work first. Type `APPLY` to copy the bundled MVP locally, then review the diff, install dependencies with `pip install -r requirements.txt`, and run `MOCK_LLM=1 python -m pytest -q` in Terminal 3. The checkpoint does not touch deployment files, commit or push.

---

