#!/usr/bin/env bash
# Facilitator only - run once per team VM (APP-GRP-01..04) before the workshop. Attendees never run this.
# Installs pinned versions of the scanners the lab agents use, from official sources only,
# verifies SHA-256 checksums, and fills offline caches so agents need no internet during the day.
#
# Usage:  sudo tools/install-vm-tools.sh            install
#         tools/install-vm-tools.sh --dry-run       print what would happen, change nothing
# Then:   tools/check-vm-tools.sh                   verify (read-only)
#
# Linux x86_64 only. Needs: curl, tar, sha256sum, python3 (>= 3.10) with venv.
set -euo pipefail

DRY=0; [ "${1:-}" = "--dry-run" ] && DRY=1
PREFIX="${PREFIX:-/usr/local}"            # binaries go to $PREFIX/bin
LAB="${LAB_TOOLS_DIR:-/opt/lab-tools}"    # venv + caches (agents' skills expect /opt/lab-tools/cache)
HERE="$(cd "$(dirname "$0")" && pwd)"

GITLEAKS_VER=8.30.1
GITLEAKS_SHA=551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb
TRIVY_VER=0.77.0
TRIVY_SHA=c9504e6ff8184b91e8e7266c84ad8538f76347f1e5488e07cb083855883cd9a6
KUBECONFORM_VER=0.8.0
KUBECONFORM_SHA=9bc2bffbf71f261128533edaf912153948b7ff238f9a531ae6d34466ec287883
SHELLCHECK_VER=0.12.0
# Upstream publishes no checksum file for ShellCheck; this hash was computed from the official
# GitHub release asset when the pack was built. Re-check it yourself if in doubt.
SHELLCHECK_SHA=11b3672390576d2dc9d7172d52d51a90f917100b07e0f840a1a96bcc6bc9294e
SEMGREP_VER=1.188.0
RUFF_VER=0.17.6

run() { echo "+ $*"; [ "$DRY" = 1 ] || "$@"; }
say() { echo; echo "== $*"; }

[ "$(uname -s)-$(uname -m)" = "Linux-x86_64" ] || { echo "This script supports Linux x86_64 only."; exit 1; }
if [ "$DRY" = 0 ]; then
  mkdir -p "$PREFIX/bin" "$LAB" 2>/dev/null || true
  { [ -w "$PREFIX/bin" ] && [ -w "$LAB" ]; } || { echo "No write access to $PREFIX/bin or $LAB: run with sudo (or use --dry-run)."; exit 1; }
fi
for c in curl tar sha256sum python3; do command -v "$c" >/dev/null || { echo "Missing prerequisite: $c"; exit 1; }; done

TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

# fetch_verify <url> <sha256> <file>: download over HTTPS, verify the pinned hash
fetch_verify() {
  run curl -fsSL --proto '=https' --tlsv1.2 -o "$TMP/$3" "$1"
  if [ "$DRY" = 0 ]; then
    echo "$2  $TMP/$3" | sha256sum -c - || { echo "Checksum mismatch for $3 - stopping."; exit 1; }
  fi
}
# also compare with the checksum file the project publishes for the same release
upstream_sum() {
  [ "$DRY" = 1 ] && { echo "+ check $2 against $1"; return; }
  local sums; sums="$(curl -fsSL --proto '=https' "$1")"
  grep -q "^$3  $2\$" <<<"$sums" || { echo "Upstream checksum file disagrees for $2 - stopping."; exit 1; }
}

say "gitleaks $GITLEAKS_VER (github.com/gitleaks/gitleaks, MIT)"
f=gitleaks_${GITLEAKS_VER}_linux_x64.tar.gz
base=https://github.com/gitleaks/gitleaks/releases/download/v${GITLEAKS_VER}
fetch_verify "$base/$f" "$GITLEAKS_SHA" "$f"
upstream_sum "$base/gitleaks_${GITLEAKS_VER}_checksums.txt" "$f" "$GITLEAKS_SHA"
run tar -xzf "$TMP/$f" -C "$TMP" gitleaks
run install -m 0755 "$TMP/gitleaks" "$PREFIX/bin/gitleaks"

say "trivy $TRIVY_VER (github.com/aquasecurity/trivy, Apache-2.0)"
f=trivy_${TRIVY_VER}_Linux-64bit.tar.gz
base=https://github.com/aquasecurity/trivy/releases/download/v${TRIVY_VER}
fetch_verify "$base/$f" "$TRIVY_SHA" "$f"
upstream_sum "$base/trivy_${TRIVY_VER}_checksums.txt" "$f" "$TRIVY_SHA"
run tar -xzf "$TMP/$f" -C "$TMP" trivy
run install -m 0755 "$TMP/trivy" "$PREFIX/bin/trivy"

say "kubeconform $KUBECONFORM_VER (github.com/yannh/kubeconform, Apache-2.0)"
f=kubeconform-linux-amd64.tar.gz
base=https://github.com/yannh/kubeconform/releases/download/v${KUBECONFORM_VER}
fetch_verify "$base/$f" "$KUBECONFORM_SHA" "$f"
upstream_sum "$base/CHECKSUMS" "$f" "$KUBECONFORM_SHA"
run tar -xzf "$TMP/$f" -C "$TMP" kubeconform
run install -m 0755 "$TMP/kubeconform" "$PREFIX/bin/kubeconform"

say "shellcheck $SHELLCHECK_VER (github.com/koalaman/shellcheck, GPL-3.0)"
f=shellcheck-v${SHELLCHECK_VER}.linux.x86_64.tar.gz
fetch_verify "https://github.com/koalaman/shellcheck/releases/download/v${SHELLCHECK_VER}/$f" "$SHELLCHECK_SHA" "$f"
run tar -xzf "$TMP/$f" -C "$TMP" "shellcheck-v${SHELLCHECK_VER}/shellcheck"
run install -m 0755 "$TMP/shellcheck-v${SHELLCHECK_VER}/shellcheck" "$PREFIX/bin/shellcheck"

say "semgrep $SEMGREP_VER and ruff $RUFF_VER from PyPI into $LAB/venv"
run mkdir -p "$LAB"
run python3 -m venv "$LAB/venv"
run "$LAB/venv/bin/python" -m pip install --quiet --upgrade pip
run "$LAB/venv/bin/python" -m pip install --quiet "semgrep==${SEMGREP_VER}" "ruff==${RUFF_VER}"
for b in semgrep pysemgrep ruff; do
  if [ "$DRY" = 1 ] || [ -e "$LAB/venv/bin/$b" ]; then run ln -sf "$LAB/venv/bin/$b" "$PREFIX/bin/$b"; fi
done

say "Offline caches in $LAB/cache (so agents never download during the workshop)"
run mkdir -p "$LAB/cache/trivy" "$LAB/cache/kubeconform"
run "$PREFIX/bin/trivy" --cache-dir "$LAB/cache/trivy" fs --download-db-only --quiet
# a misconfig scan downloads the check bundle once; scan an empty folder holding one tiny Dockerfile
run mkdir -p "$TMP/warm"
[ "$DRY" = 1 ] || printf 'FROM scratch\n' > "$TMP/warm/Dockerfile"
run "$PREFIX/bin/trivy" --cache-dir "$LAB/cache/trivy" fs --scanners misconfig --quiet --format json --output "$TMP/warm.json" "$TMP/warm"
run "$PREFIX/bin/kubeconform" -cache "$LAB/cache/kubeconform" -summary "$HERE/kubeconform-prewarm.yaml"
# trivy writes scan results into its cache, so the lab user needs write access there
run chmod -R a+rwX "$LAB/cache"

say "Done. Now run: tools/check-vm-tools.sh"
