#!/usr/bin/env bash
# The ONE read-only check for a team VM (changes nothing; never prints secret values).
# Usage: prereqs/check.sh [--endpoint]   --endpoint also calls GET $NAI_BASE_URL/models once to test reachability + key
# Exit: 0 = ready, 1 = a REQUIRED item is missing/wrong. Warnings (scanners, env vars, endpoint) do not fail the check.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(dirname "$here")"
TEST_ENDPOINT=0; [ "${1:-}" = "--endpoint" ] && TEST_ENDPOINT=1
# optional env files (same names as .env.example)
for f in "$repo/.env" "$HOME/.workshop.env"; do
  # shellcheck source=/dev/null
  if [ -f "$f" ]; then set -a; . "$f"; set +a; echo "loaded env file: $f"; fi
done
fail=0; warn=0
ok()   { printf '  %-9s %s\n' "ok" "$1"; }
bad()  { printf '  %-9s %s\n' "MISSING" "$1"; fail=1; }
wrn()  { printf '  %-9s %s\n' "WARN" "$1"; warn=1; }

echo "== required tools"
for c in git curl tar sha256sum python3; do if command -v "$c" >/dev/null 2>&1; then ok "$c"; else bad "$c"; fi; done
if command -v python3 >/dev/null 2>&1; then
  if python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)'; then ok "python3 >= 3.10 ($(python3 -V 2>&1))"; else bad "python3 >= 3.10"; fi
  if python3 -c 'import yaml' 2>/dev/null; then ok "PyYAML (apply-pack.sh)"; else bad "PyYAML  (fix: python3 -m pip install --user pyyaml  or  sudo apt install python3-yaml)"; fi
fi
if command -v whiptail >/dev/null 2>&1 || command -v dialog >/dev/null 2>&1; then ok "whiptail/dialog (nicer menu in start.sh)"; else wrn "no whiptail/dialog: start.sh falls back to a plain numbered menu (fine)"; fi

echo "== OpenCode"
if command -v opencode >/dev/null 2>&1; then
  v="$(opencode --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)"
  case "$v" in
    1.18.29) ok "opencode $v (default, V1 line the lab was tested on)" ;;
    2.4.5)   ok "opencode $v (V2 option)" ;;
    "")      bad "opencode is on PATH but --version printed nothing" ;;
    *)       wrn "opencode $v is not a tested version (tested: 1.18.29, 2.4.5). It may still work; run prereqs/install-opencode.sh to pin." ;;
  esac
else
  bad "opencode not found (run prereqs/install-opencode.sh; ensure ~/.local/bin is on PATH)"
fi

echo "== inference endpoint settings (values are never printed)"
for v in NAI_BASE_URL NAI_API_KEY NAI_MODEL; do
  val="${!v:-}"
  if [ -z "$val" ]; then wrn "$v is not set (copy .env.example to .env, or ask your facilitator)"
  elif [[ "$val" == *"<"*">"* ]]; then wrn "$v still holds the placeholder from .env.example"
  else ok "$v is set"; fi
done
if [ "$TEST_ENDPOINT" = 1 ]; then
  if [ -n "${NAI_BASE_URL:-}" ] && [ -n "${NAI_API_KEY:-}" ] && [[ "$NAI_BASE_URL$NAI_API_KEY" != *"<"* ]]; then
    code="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 10 -H "Authorization: Bearer $NAI_API_KEY" "${NAI_BASE_URL%/}/models" 2>/dev/null || echo 000)"
    case "$code" in 200) ok "endpoint answered GET /models (HTTP 200)" ;; 000) wrn "endpoint unreachable (network/DNS/TLS)" ;; 401|403) wrn "endpoint reachable but rejected the key (HTTP $code)" ;; *) wrn "endpoint answered HTTP $code" ;; esac
  else wrn "skipping endpoint test: NAI_BASE_URL / NAI_API_KEY not set"; fi
fi

echo "== workshop repo integrity"
if python3 "$repo/agents/tools/vendor.py" verify >/tmp/.vendor-verify.$$ 2>&1; then ok "agent pack vendor/ matches MANIFEST.sha256"; else bad "vendor/ does not match MANIFEST.sha256 (see below)"; cat /tmp/.vendor-verify.$$; fi
rm -f /tmp/.vendor-verify.$$
if [ -x "$repo/start.sh" ]; then ok "start.sh present"; else bad "start.sh missing or not executable"; fi

echo "== scanners the agents use (optional; agents report SKIPPED without them)"
"$repo/agents/tools/check-vm-tools.sh" 2>&1 | sed 's/^/  /' || true
echo "  (kubectl / trivy offline DB / etc. above are facilitator-provided; MISSING there is a warning, not a failure)"

echo
if [ "$fail" = 0 ]; then echo "RESULT: READY (required items ok$( [ "$warn" = 1 ] && echo ", with warnings above"))"; else echo "RESULT: NOT READY - fix the MISSING items above"; fi
exit "$fail"
