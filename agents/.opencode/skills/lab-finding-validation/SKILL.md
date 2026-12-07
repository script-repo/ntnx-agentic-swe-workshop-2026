---
name: lab-finding-validation
description: Validate a candidate security finding before it is written up - exact reproduction, demonstrated impact, body-diff and marker checks, kill-fast rules, retraction - and keep evidence clean (redacted, minimal, synthetic). Use for every red-team or scanner finding.
---
# Finding validation and evidence hygiene

A finding the team cannot reproduce wastes the Proof Owner's time. Validate first, write second.

## Two questions every finding must answer
1. **Exact steps.** Can you write the reproduction as numbered steps with the exact request (method, path, body) and the exact response lines that show the problem? If not within 5 minutes, it is not ready.
2. **Real impact.** What concretely goes wrong in *this* app: wrong decision, moved deadline, data shown that should be masked, stored record changed, active content in a page? "Technically possible" is not impact.

## Checks that kill false positives
- **Body-diff rule.** A different status code is not a finding if the response body is the same. Compare the full bodies of the normal request and the attack request.
- **Marker discipline.** Use a unique, random-looking marker in your input (for example `ZQX7-CANARY-3947`). A hit only counts if that exact marker comes back where it should not. Common words can match by accident.
- **Echo is not reflection.** If the response just repeats the URL or your input as plain escaped text, nothing happened.
- **Layer-ordering trap.** An error from input validation (for example 400 "invalid input") can appear before authentication or business checks run. Send a well-formed request too before deciding which layer you reached.
- **Policy is not state.** A blanket "blocked" message that appears whatever you send tells you nothing.
- **Run twice.** Reproduce the full chain at least twice from a clean start before rating severity.

## Kill fast
- Cannot fill in the exact steps in 5 minutes: park it.
- Needs more than two unlikely conditions at once: kill it.
- Nothing tangible goes wrong: kill it.
- It is documented, intended behaviour in the spec: kill it (or raise it as a spec question).

## Severity
Rate only what you demonstrated. Use the severity scale in the topic's rules of engagement. If you only proved one step of a chain, rate that step and list the rest as "not demonstrated".

## Retraction
If a finding turns out wrong, do not delete it silently. Mark it:
`Retracted: <name> - <one-line reason> - <what evidence disproved it>`.

## Evidence hygiene
- Synthetic data only. Even so, mask anything that looks like an account number, SIN or phone number down to the last 4 characters in the write-up, unless the leak of the full value *is* the finding (then show it once).
- Never paste API keys, tokens, cookies or `Authorization` headers into findings, logs or chat. Write `[REDACTED]`.
- Keep only what proves the bug: the request, the relevant response lines, the time. Trim long responses with a note like `... 40 lines trimmed ...`.
- Write findings only to the findings file the rules of engagement name. Do not save raw dumps elsewhere in the repo.
- Record times as local time with the zone, for example `14:05 ET`.

---
Source: adapted from Claude-BugHunter by Sachin Sharma (github.com/elementalsouls/Claude-BugHunter, commit 82f1306): the "triage-validation" skill (vendored there from github.com/shuvonsec/claude-bug-bounty, MIT, Copyright (c) 2026 Claude Bug Bounty Hunter Contributors) and the "evidence-hygiene" skill (CC BY 4.0, https://creativecommons.org/licenses/by/4.0/). Changes: cut the 7-question gate to the two questions that apply to an internal lab; removed bug-bounty program, payout, CVSS, HAR/PCAP/Burp material; reworded throughout.
