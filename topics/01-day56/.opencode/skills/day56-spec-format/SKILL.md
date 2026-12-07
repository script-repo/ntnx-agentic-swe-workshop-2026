---
name: day56-spec-format
description: Template and rules for writing problem.md and spec.md for the Day 56 complaint app - exactly 5 MVP stories, each with Given/When/Then checks a non-coder can read.
---
# Day 56 spec format

## problem.md template
```
# Problem
## Who has the problem
## What happens today (in their words)
## Why it matters (cite only the FCAC rule in deadline-rules; no invented numbers)
## What "better" looks like by end of day
## Out of scope (non-goals)
## Assumptions
```

## spec.md template
```
# Spec: Day 56 Complaint Clock Keeper (team __GRP__)
Status: draft | agreed (Spec Owner initials + time)

## Story 1: <short title>
As a <role>, I want <thing>, so that <reason>.
### Checks
- [ ] Given <starting state with example values>, when <action>, then <observable result>.
### Not in this story
- ...
(repeat for stories 2-5)

## Not now (parking lot)
## Open questions
```

## Rules
- Exactly 5 stories. If there are more ideas, park them under "Not now".
- Every check uses concrete example values (a received date like 2027-01-10, synthetic complaint text).
- A check must be observable from the outside: something on screen, in the API, or in the audit log.
- Suggested MVP stories (adapt the words, keep the intent):
  1. Log a complaint (text, received date, channel) and see it saved with an id.
  2. See the model's classification (product, issue type, urgency, flags) with reasons.
  3. See the 56-day deadline date and days remaining, computed in code, with no pause.
  4. Get a draft acknowledgement letter that names the deadline date and promises no outcome.
  5. Approve / Edit / Reject the draft, with every decision logged (who, when, what), and a queue sorted by fewest days remaining.
- Non-goals to list: sending email, real customer data, login/SSO, French translation, final-response letters, integration with any real complaints system.
