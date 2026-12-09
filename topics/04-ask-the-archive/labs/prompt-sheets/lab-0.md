# 0 · Stage and prove the Archive starter
**01 Facilitator terminal:** from the workshop root, run `./start.sh --topic 04 --team grp01 --org YOUR_ORG --model YOUR_MODEL --seed-tag YOUR_SEED_TAG --format v2`. Use your authorized team values; never paste secrets into chat.
**02 OpenCode chat:** “Change only the starter heading to Ask the Archive | Team Lantern. Run tests and show the diff; don't push.”
**03 Terminal:** `python -m unittest discover -s tests -v`, then `python -m app.main`. Open port 8000 and look for the archive heading, healthy endpoint and immutable build badge. GitHub, Flux and NKP access are configured by the facilitator.
