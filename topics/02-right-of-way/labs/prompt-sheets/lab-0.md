# 0 · Seed and prove the starter
**01 Facilitator terminal** (repository root, once valid team values and image exist)
```bash
./start.sh --topic 02 --team grp01 --org YOUR_ORG --model YOUR_MODEL --seed-tag YOUR_SEED_TAG --format v2
```
Expected: a group-specific Right-of-Way workspace; never stage over a shared team workspace without checking. Use only your authorized group repo, and let the facilitator configure NAI, Flux credentials, and access separately.

**02 OpenCode chat**
> Change only the starter GREETING in app/main.py to Vegetation Triage | Team Evergreen. Run the starter tests. Show me the diff. Do not push or merge.

Expected: one heading diff and passing starter tests. Review it before asking your authorized Git owner to open the PR.

**03 VS Code terminal**
```bash
python -m unittest discover -s tests -v
python -m app.main
```
Expected: one test passes and port 8000 serves the page. In a second terminal: `./scripts/smoke.sh http://127.0.0.1:8000`.

**04 Browser** Open Dev after facilitator promotion to Dev is configured. Compare running build number and exact tag against Actions and Flux. Local rehearsal proved the starting HTTP badge, not your NKP or NAI.
