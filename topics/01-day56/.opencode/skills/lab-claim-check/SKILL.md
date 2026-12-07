---
name: lab-claim-check
description: Check every factual, numeric or regulatory claim in a spec, story or document against the project's own sources (topic skills, provided documents) and mark it OK, Stretched, Open or Wrong. Never invent a citation, statistic or rule.
---
# Claim check

Use before handing over `problem.md`, `spec.md`, a ticket, or any document that states facts.

## Steps
1. List each checkable claim: numbers, dates and deadlines, rules ("must reply within..."), statements about customers, costs or volumes, names of regulators or laws.
2. For each, find support in the project's own material only: the topic skills, files in the repo, documents the team provided. The agents in this lab have no web access; do not pretend otherwise.
3. Mark each claim:
   - **OK** - a project source says exactly this. Note the source (skill name or file:line).
   - **Stretched** - a source says something narrower or softer. Rewrite to match the source.
   - **Open** - plausible but no source in the project. Move it under "Assumptions" or "Questions for the owner", or delete it.
   - **Wrong** - a source contradicts it. Fix it.
4. Numbers you were not given are never written as facts. Use "[to confirm]" and list them.

## Report
Counts per status, then every non-OK claim: line, claim, status, what the source says, the fix you made.

---
Source: adapted from the "source-check" skill in coolxeo/grok-bot-skills (MIT, Copyright (c) 2026 coolxeo, commit be301de), which credits nadiem99's claude-writing-skills (MIT), the SIFT method and Wikipedia's verifiability guidance. Limited to sources inside the project because lab agents have no web access.
