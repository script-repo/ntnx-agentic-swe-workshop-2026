#!/usr/bin/env bash
# Smoke test an environment: scripts/smoke.sh dev|qa|prod   (or scripts/smoke.sh http://host:port)
set -euo pipefail
cd "$(dirname "$0")/.."
target="${1:-dev}"
if [[ "$target" == http* ]]; then url="$target"; else
  GRP="$(grep -m1 -o 'right-of-way-[a-z0-9]*-dev' deploy/overlays/dev/kustomization.yaml | sed 's/^right-of-way-//; s/-dev$//')"
  ip="$(kubectl -n "right-of-way-${GRP}-${target}" get svc right-of-way -o jsonpath='{.status.loadBalancer.ingress[0].ip}')"
  [ -n "$ip" ] || { echo "No external IP yet for ${target}. Try: kubectl -n right-of-way-${GRP}-${target} describe svc right-of-way"; exit 1; }
  url="http://${ip}"
fi
echo "Checking ${url}"
[ "$(curl -fsS --max-time 5 "${url}/health")" = "ok" ] && echo "  /health ... ok" || { echo "  /health FAILED"; exit 1; }
home="$(curl -fsS --max-time 5 "${url}/" || true)"
grep -q "Vegetation Triage" <<<"$home" && echo "  home page ... ok" || { echo "  home page FAILED"; exit 1; }
echo "SMOKE PASS: ${url}"
