# 3 · Deploy and verify Dev
**01 OpenCode chat:** “Inspect the Archive build workflow and Flux manifest. Check the Dev-only tag write-back, immutable badge and pinned QA/Prod; don't merge or deploy.”
**02 Facilitator terminal:** `kubectl -n ask-the-archive-grp01-dev rollout status deploy/ask-the-archive --timeout=120s`, `kubectl -n flux-system get imagepolicy ask-the-archive-grp01-dev`, `scripts/promote.sh status`. Confirm correct team. Expected: GHCR tag, Flux commit, Dev pod and browser badge match. QA/Prod stay on the seed.
**03 Browser:** Ask “unsolicited vendor proposal”, open the exact citation, then ask “moon cheese”. Check source date and neutral refusal. K3s scratch has ClusterIPs, not real NKP MetalLB addresses.
