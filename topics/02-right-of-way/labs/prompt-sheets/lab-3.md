# 3 · Build, publish and prove Dev
**01 OpenCode chat**
> Inspect the Vegetation Triage build workflow and Flux Dev overlay. Preserve timestamp tag and immutable build badge. Verify that QA and Prod remain pinned. Do not merge or change a cluster.

**02 Facilitator terminal** (use the team context only)
```bash
kubectl -n right-of-way-grp01-dev rollout status deploy/right-of-way --timeout=120s
kubectl -n flux-system get imagepolicy right-of-way-grp01-dev
scripts/promote.sh status
```
Expected: Dev deployment image, Flux tag, and GHCR match; QA and Prod retain their earlier tags. Use authorized GitHub review and normal CI. If any step disagrees, stop before promotion.

**03 Browser** Open the Dev link on your team card. Paste data/patrol-notes.csv into the intake form, count 20 and filter for danger tree. Confirm three rows, working build badge, and a separate per-team URL. Rehearsal K3s uses internal ClusterIP with port forwarding; NKP needs actual MetalLB addresses and credential checks.
