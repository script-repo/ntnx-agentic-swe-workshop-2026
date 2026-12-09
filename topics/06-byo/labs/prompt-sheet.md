# Topic 06 · Bring Your Own Mission
**Agent** means the workshop coding agent. **Terminal** means the workspace shell. Expected outputs are examples, not actual NAI/OpenCode transcripts. Do not paste credentials or real data. The Resource Desk is not your task unless you independently choose that idea and the facilitator approves it.

### Lab 0 · Prove the empty pipeline
1. **Agent:** “Change only app/heading.txt to <our provisional mission> | <team>. Show the diff and stop.” Expect one file. **Terminal:** `git diff -- app/heading.txt && python -m unittest discover -s tests -v`. **Browser:** after human-reviewed merge compare build badge, image tag and Dev URL. Nothing domain-specific should appear.

### Lab 1 · Pass the two-minute gate
2. **Agent:** “Ask me who does what, the one decision, safe data, one AI job and human review. Draft a single-screen slice, no outbound actions. Identify one failure we can measure. Do not implement yet.” Expect questions and proposed scope.
3. **Terminal:** `cp docs/mission-pitch.template.json mission-pitch.json`, fill it, then `python scripts/check-mission.py mission-pitch.json`. Expect structural PASS or specific gaps. **Facilitator:** PASS / NARROW / SWITCH.
4. **Agent after PASS:** “Write problem.md and spec.md for the agreed mission. Five stories maximum, runnable checks, two independent metrics, one quality failure, three queue-sized tickets. Wait for approval.” Expect docs, no code.

### Lab 2 · Build a testable workflow
5. **Agent:** “Build only the next approved story. Keep input synthetic, use the agreed private endpoint, show sources/uncertainty, and require a human decision before anything consequential. Test the happy path and hold path. Show diff; do not push.” Expect a focused patch and results.
6. **Terminal:** `python -m unittest discover -s tests -v` (or the reviewed team command). **Browser:** submit one labelled happy input and one hold input, check human approval logic, and save evidence.

### Lab 3 · Dev rollout
7. **Browser:** reviewed commit → Actions → GHCR image → Flux Dev pin → running badge. QA and Prod remain pinned. Smoke test one real approved fixture and a hold case. Save screenshot and tag. **Agent:** “Summarize the evidence and mismatches. Do not deploy or change pins.”

### Lab 3B · Design
8. **Agent:** “Use our reference for hierarchy, typography, contrast, spacing and focus. Do not alter inference, approvals, policy, or build badge. Save desktop/mobile before-and-after and show unchanged checks.” **Browser:** verify a phone viewport, keyboard focus and preserved actions. No ref means a one-paragraph design brief.

### Lab 4 · Promote/reject/restore
9. **Terminal, Pipeline Owner:** `bash scripts/promote.sh status`; reviewed `bash scripts/promote.sh dev qa`. Only after QA proof use reviewed `bash scripts/promote.sh qa prod`. Verify image and decision in both. Agreed controlled bad QA case must not reach Prod; reviewed `bash scripts/promote.sh set qa <approved-tag>` restores QA.

### Lab 5 · Measure quality
10. **Agent:** “Use the reviewed labels, apply our two declared metrics and false-acceptance/hold check. Do not invent accuracy or change thresholds. Keep mock and real evidence separate.” **Terminal:** run the team's evaluator, then `python scripts/check-mission-report.py --report <report.json> --policy evals/policy.json --revision <candidate-sha>`. Expect fixture NO-GO; actual report still needs human review.

### Lab 6 · Bounded follow-ups
11. **Agent:** “Limit work to the one approved ticket and named files. Run the reviewed tests. Stop with evidence on failing tests, time, scope or two consecutive blocked jobs. No remote writes or merges.” **Proof Owner:** inspect queues, resulting candidate, blocked evidence and main unchanged. Facilitator may use the separate example to demonstrate local stop rules.
