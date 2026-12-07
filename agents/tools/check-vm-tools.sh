#!/usr/bin/env bash
# Read-only check that the lab agent tools are installed and their offline caches exist.
# Changes nothing. Exit code 0 = all present, 1 = something missing (agents will report it as SKIPPED).
# Usage: tools/check-vm-tools.sh
set -uo pipefail
LAB="${LAB_TOOLS_DIR:-/opt/lab-tools}"
missing=0
row() { printf '%-12s %-10s %-10s %s\n' "$1" "$2" "$3" "$4"; }
row TOOL EXPECTED FOUND STATUS
check() {  # name expected version-command...
  local name="$1" want="$2"; shift 2
  if ! command -v "$name" >/dev/null 2>&1; then row "$name" "$want" "-" "MISSING"; missing=1; return; fi
  local got; got="$("$@" 2>&1 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)"
  if [ "$got" = "$want" ]; then row "$name" "$want" "$got" "ok"; else row "$name" "$want" "${got:-?}" "DIFFERENT VERSION (works, but not the tested one)"; fi
}
check gitleaks    8.30.1  gitleaks version
check trivy       0.77.0  trivy --version
check kubeconform 0.8.0   kubeconform -v
check shellcheck  0.12.0  shellcheck --version
check semgrep     1.188.0 semgrep --version
check ruff        0.17.6  ruff --version
echo
echo "Already expected on the VM image (not installed by this pack):"
for c in git python3 curl jq kubectl opencode; do
  if command -v "$c" >/dev/null 2>&1; then row "$c" "" "" "ok"; else row "$c" "" "" "MISSING"; missing=1; fi
done
echo
if [ -d "$LAB/cache/trivy/db" ]; then echo "trivy offline DB:          ok ($LAB/cache/trivy/db)"
else echo "trivy offline DB:          MISSING ($LAB/cache/trivy/db)"; missing=1; fi
if [ -d "$LAB/cache/kubeconform" ] && [ -n "$(ls -A "$LAB/cache/kubeconform" 2>/dev/null)" ]; then
  echo "kubeconform schema cache:  ok ($LAB/cache/kubeconform)"
else
  echo "kubeconform schema cache:  MISSING ($LAB/cache/kubeconform)"; missing=1
fi
if [ -w "$LAB/cache/trivy" ]; then echo "trivy cache writable:      ok"; else echo "trivy cache writable:      NO (trivy scans may fail for this user)"; fi
exit $missing
