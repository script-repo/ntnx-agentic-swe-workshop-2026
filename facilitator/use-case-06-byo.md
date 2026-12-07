# Use case 6: "Your Problem, Our Pattern" (Bring Your Own Mission)

Alternates: *Blank Canvas, Same Rules* · *Off-Menu*

**Who:** any team, from any organization. Best for a team whose members share a real problem they'd love to solve back at the office.
**Difficulty:** 2–5. It depends on scope, which the facilitator gates at 9:35.
**One-sentence pitch:** Build the app you actually want, as long as it runs the same play as everyone else: spec in, proof out.

## The pattern every option must follow (the non-negotiables)
A team's idea qualifies only if it meets all seven:
1. **AI inference at the core:** the app's main job uses a model (classify, extract, summarize, translate, retrieve-and-answer, or agents) served from the lab's private inference endpoint. No external AI APIs.
2. **A human makes the call:** there's a clear decision point where a person approves, edits or rejects what the AI produced. Nothing consequential goes out unattended.
3. **Safe data only:** synthetic or public data. No real customer, citizen, employee or production data, and nothing confidential brought from work.
4. **Spec first:** a `problem.md` and `spec.md` with at most 5 user stories, each with a check someone can actually run (Lab 1 done-check).
5. **Ships through the pipeline:** code goes into Git, and Flux deploys it to NKP and promotes it through Dev, QA and Prod. No hand-deploying.
6. **Something real to attack:** at least one Lab 5 target (prompt injection, personal-information leakage, made-up answers, misrouting, bias, or an access-control escape) plus at least two evals.
7. **Queue-able:** a backlog of 3+ follow-on tickets that the Lab 6 agent queue can run.

## The 2-minute test (facilitator gate, by 9:35)
The Spec Owner pitches in two minutes, answering five questions:
- Who uses it, and what decision does it help them make?
- What does the AI do, and what does the human decide?
- What data will we use, and is it synthetic or public?
- What's the smallest version that's useful by 2:30?
- How could it go wrong, and how will we test for that?

**Pass:** the team goes ahead. **Too big:** the facilitator cuts it to the smallest useful slice on the spot. **Fails a non-negotiable:** the team picks a flagship (1–5) and keeps its idea as a stretch goal or a follow-up.

## Scope guardrails
- One web app with one main screen and one main AI job. The AI job can be a short agent chain, but no more than 3 agents unless the team is very strong.
- No logins beyond a simple role switch, no payments, no external integrations, no mobile apps, and no fine-tuning or model training.
- If the idea sounds like "a platform", cut it down to a single workflow.

## What the team gets
- **Starter kit:** the original-problem template (`starter-kits/original-problem-template/`): blank `problem.md`, `spec.md` skeleton, generic `AGENTS.md`, deploy and Flux skeletons, and an eval stub.
- **Agents:** the same core OpenCode agent set as the flagships (spec writer, builder, tester, red-teamer) with generic skills. The team adapts the agents' prompts during Lab 1.
- **Same labs, same clock:** the same done-checks as every other team. The catch-up branches are generic, since there's no pre-built reference app.

## Risk note
- This option has the highest risk of the day: no reference app to catch up from, and the easiest one to overscope.
- Recommend it only to a team that is confident on the tooling side, or to a team that will accept a hard scope cut at 9:35.
- If a team falls more than one lab behind by lunch, the facilitator offers to switch it to the closest flagship's catch-up branch.

## Team mapping (updated)
- Teams A, B and C each take a flagship: 1, 2 or 3.
- Team D takes 4, 5 or 6.
- Any team may swap to 6 if it passes the 2-minute test.
- Whichever of 4 or 5 isn't picked becomes a demo.
