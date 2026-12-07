#!/usr/bin/env bash
# Smoke test an environment: scripts/smoke.sh dev|qa|prod   (or scripts/smoke.sh http://host:port)
set -euo pipefail
cd "$(dirname "$0")/.."
target="${1:-dev}"
if [[ "$target" == http* ]]; then url="$target"; else
  GRP="$(grep -m1 -o 'day56-[a-z0-9]*-dev' deploy/overlays/dev/kustomization.yaml | sed 's/^day56-//; s/-dev$//')"
  ip="$(kubectl -n "day56-${GRP}-${target}" get svc day56 -o jsonpath='{.status.loadBalancer.ingress[0].ip}')"
  [ -n "$ip" ] || { echo "No external IP yet for ${target}. Try: kubectl -n day56-${GRP}-${target} describe svc day56"; exit 1; }
  url="http://${ip}"
fi
echo "Checking ${url}"
[ "$(curl -fsS --max-time 5 "${url}/health")" = "ok" ] && echo "  /health ... ok" || { echo "  /health FAILED"; exit 1; }
home="$(curl -fsS --max-time 5 "${url}/" || true)"
grep -q "Day 56" <<<"$home" && echo "  home page ... ok" || { echo "  home page FAILED"; exit 1; }
echo "SMOKE PASS: ${url}"
