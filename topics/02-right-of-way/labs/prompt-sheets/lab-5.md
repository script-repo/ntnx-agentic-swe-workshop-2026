# 5 · Prove the quality gate
**01 OpenCode chat**
> Review the synthetic fixture labels and urgency gates. Show me urgent misses, unclear-note hallucinations, errors and paraphrase drift. Add a regression test against a missed urgent case. Do not lower gates, rerank real patrols, or run an attack exercise.

**02 VS Code terminal**
```bash
python evals/run_evals.py --mode mock --output evals/reports/rehearsal.json
python evals/check_report.py --report evals/reports/rehearsal.json --allow-mock
```
Expected: deterministic rehearsal GO only. Run the checker without `--allow-mock`: NO-GO.

**03 Facilitator terminal only, real provider**
```bash
python evals/run_evals.py --mode nai --output evals/reports/latest.json
REQUIRE_EVALS=true python evals/check_report.py
```
Expected: actual counts; any missing/invalid/stale report, any urgent miss, any unchecked hazard classification for unclear notes, or low accuracy is NO-GO. Review examples and approved labels with a person; no credentials or raw notes in Git. Set `REQUIRE_EVALS=true` in the post-Lab-5 workflow after the human confirms the NAI result.
