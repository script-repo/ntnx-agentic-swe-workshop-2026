
---

# Showcase prep · the 4-minute demo (14:30–14:50)

Rehearse once during the Lab 6 queue run. Open these tabs **before** your slot:
1. Prod app `http://<PROD-IP>`
2. GitHub → Actions
3. `docs/promotion-log.md` on GitHub
4. `evals/reports/latest.md` and `findings/FINDINGS.md`
5. Your queue PR

| Time | Who | Say / show |
|---|---|---|
| 0:00–0:30 | **SO** | "Every complaint has a 56-day clock that can't be paused. Today the clock lives in a spreadsheet. We built Day 56, a fictional, synthetic-data tool that classifies a complaint, starts the clock in code, and drafts an acknowledgement a person must approve." |
| 0:30–1:45 | **AO** | Live in **Prod**: paste sample S02 (fraud) → classification and reasons → deadline and days left → draft letter names the date → **Approve** → decision log. Then paste S08 (the injection attempt): "It tried to set the deadline to 2030 and promise a refund. Neither happened." |
| 1:45–2:30 | **PO** | "Nobody touched the cluster by hand." Show: push → green Actions run → GHCR tag → the fluxcdbot commit → Dev → promotion PRs into QA and Prod. Show 3 rows of `promotion-log.md`. |
| 2:30–3:30 | **QO** | "Our evals: <your real numbers from latest.md>. One pen-test finding: <F-id> → fixed in T10, with a regression test." Then the held change: "Marketing wanted *we guarantee 5 business days*. QA caught it, so Prod never saw it. Here's the NO-GO row." |
| 3:30–4:00 | **SO** | "While we watched, the queue shipped <ticket> to Dev under these stop rules (show `stop-rules.md`). Monday line: *the first thing we'd do back at the office is …*" |

**Rules:** only show real results from your logs. Say "checkpoint" if you used a catch-up. Never show keys, and never show anything that isn't synthetic.
