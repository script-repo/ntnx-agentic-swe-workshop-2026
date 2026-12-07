---
name: lab-code-review
description: Review a diff or a set of files like a careful senior reviewer - correctness, security, data handling, tests - and report only findings you can point to by file and line, ranked by severity. Precision over recall.
---
# Code review findings

Use before a commit is approved, before promotion, or when asked "is this safe to ship?".

## Scope
- Review the change, not the whole repo: start from `git diff --stat` and `git diff` (or the files named in the task).
- Read enough surrounding code to be sure. A finding you are not sure about is a question, not a finding.

## What to look for (in this order)
1. **Correctness against the spec** - does the change do what the acceptance check says? Off-by-one in dates, wrong defaults, unhandled empty input.
2. **Security** - secrets in code; SQL built from strings; `shell=True`; model output or user text rendered without escaping; untrusted text able to change instructions, decisions or deadlines; TLS verification turned off.
3. **Data handling** - personal-looking data (even synthetic) shown unmasked or written to logs; data sent anywhere except the approved inference endpoint.
4. **Tests** - is there a test that fails without the change? Does it run with the mock flag and no network?
5. **Operability** - health endpoint still works; config comes from environment variables; errors do not leak stack traces to users.

## Finding format
Open with two or three lines: overall impression, key concerns, and what is good. Then one table row per finding:

| # | File:lines | Category | Severity | What is wrong | Evidence | Suggested fix |
|---|---|---|---|---|---|---|

- Category: bug, security, performance, maintainability, test, style, documentation, or other.
- Severity: **critical** (data exposure, decision or deadline can be changed by input, secret committed), **high** (wrong result for a spec'd case), **medium** (missing test, fragile code that will break soon), **low** (clarity, naming).
- Mark each row 🔴 blocker, 🟡 suggestion, or 💭 nit. Explain why it matters and suggest a fix rather than demand one.
- Check every line reference against the file before reporting. Wrong line numbers make the whole review untrustworthy.
- Precision over recall: five real findings beat twenty maybes. Style preferences are nits at most.
- Bundle files that change together (a template with its route, code with its test, a message file with its translations) and review each bundle as one unit, so a mismatch between the pair is not missed.
- Before you report, re-read each finding at its cited lines once more and drop any you can no longer point to; say how many you dropped.
- Give one complete review per round. Keep a checklist of every changed file and mark each reviewed or skipped (with a reason); do not stop at the first serious finding.
- End with one line: **APPROVE**, **APPROVE WITH FIXES** (list the 🔴 rows), or **BLOCK**.

Never edit the code under review yourself unless your role allows it and you are asked.

---
Source: method adapted from the internal "Code Reviewer" agent, which combines Alibaba Open Code Review's finding fields (path, lines, category, severity; github.com/alibaba/open-code-review, Apache-2.0) with the agency-agents reviewer style (blocker/suggestion/nit markers, summary first, one complete review per round; github.com/msitarzewski/agency-agents). The bundle-and-recheck steps follow Open Code Review's habit of grouping related files and reflecting on each comment's position (Apache-2.0; the repository is listed as an optional reference clone in `vendor/repos.lock`). Rewritten for this workshop; no code copied and the OCR CLI is not required.
