#!/usr/bin/env bash
# Install a PINNED OpenCode release for the current user (no sudo). Idempotent.
#
# Usage:  vm-seed/install-opencode.sh [--version 2.4.5|1.18.29] [--v1] [--force] [--dry-run]
#                                     [--archive FILE]   use a pre-downloaded release archive (offline VMs)
# Env:    OPENCODE_VERSION   same as --version (default 2.4.5, the V2 line; --v1 selects 1.18.29)
#         OPENCODE_HOME      install root (default ~/.opencode; binary lands in $OPENCODE_HOME/bin/opencode,
#                            the same place the official installer uses)
#         BIN_LINK_DIR       where the `opencode` symlink goes (default ~/.local/bin)
#
# Why not `curl https://opencode.ai/install | bash`? The official installer (a) is not pinned to a
# release asset hash and (b) pipes a remote script into a shell. This script downloads the SAME
# release asset the official installer uses (github.com/anomalyco/opencode/releases, asset
# opencode-linux-<arch>[-baseline][-musl].tar.gz) and checks it against the SHA-256 pinned below.
#
# Checksum sources (checked 2026-12-07, and re-verified by downloading the assets):
#   2.4.5   upstream publishes SHA256SUMS in the release; pinned values equal it. With network, this script
#           also compares against it (unless --archive is used).
#   1.18.29 upstream publishes no checksum file for this release; pinned values are the SHA-256 digests GitHub
#           records for each asset of the (immutable) release, and linux-x64 was re-verified by download.
# Linux only (x86_64 or aarch64). Needs: curl (unless --archive), tar, sha256sum.
set -euo pipefail

VERSION="${OPENCODE_VERSION:-2.4.5}"
FORCE=0; DRY=0; ARCHIVE=""
while [ $# -gt 0 ]; do
  case "$1" in
    --version) VERSION="${2:?--version needs a value}"; shift 2 ;;
    --v2) VERSION=2.4.5; shift ;;                 # kept for old command lines; 2.4.5 is the default
    --v1) VERSION=1.18.29; shift ;;
    --force) FORCE=1; shift ;;
    --dry-run) DRY=1; shift ;;
    --archive) ARCHIVE="${2:?--archive needs a file}"; shift 2 ;;
    -h|--help) sed -n '2,24p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; sed -n '2,10p' "$0" >&2; exit 2 ;;
  esac
done
VERSION="${VERSION#v}"

OC_HOME="${OPENCODE_HOME:-$HOME/.opencode}"
LINK_DIR="${BIN_LINK_DIR:-$HOME/.local/bin}"
BASE="https://github.com/anomalyco/opencode/releases/download"

say() { echo "== $*"; }
run() { echo "+ $*"; [ "$DRY" = 1 ] || "$@"; }

# --- pinned SHA-256 table: asset -> hash, per version ---------------------------------------------
pinned_sha() {   # $1=version $2=asset
  case "$1:$2" in
    1.18.29:opencode-linux-x64.tar.gz)               echo ea800b7ff56226b70952126c9fc1e2517ca4c4b5682fd9d3f9e87449697a1194 ;;
    1.18.29:opencode-linux-x64-baseline.tar.gz)      echo 03a3f2f063e23477e3e4c3a738eb389f56c5a6ecf54d6a5a6d91caab557f042d ;;
    1.18.29:opencode-linux-x64-musl.tar.gz)          echo 294bfa0f4647e0fc5d3edceed94e8dc1047757975689f4269aadb91d6774f9ed ;;
    1.18.29:opencode-linux-x64-baseline-musl.tar.gz) echo ca5a08bacb46283eb63645eb2a04dadb4264fbfeb2fc44b9ce689981608f7cc6 ;;
    1.18.29:opencode-linux-arm64.tar.gz)             echo 70baf769395ca4e7a68924026530c390eace194f3b7e4919d4efcb2aa2eed3c0 ;;
    1.18.29:opencode-linux-arm64-musl.tar.gz)        echo 9b9044ede6449dc34888b85f0a51be5777a5886fe5e1cbd67898b13f8a5bec04 ;;
    2.4.5:opencode-linux-x64.tar.gz)                 echo 51a439e5522d4dd05c2ac8e97cf3cfddeffdc3d4116f644acb901741d940fdff ;;
    2.4.5:opencode-linux-x64-baseline.tar.gz)        echo 51a439e5522d4dd05c2ac8e97cf3cfddeffdc3d4116f644acb901741d940fdff ;;
    2.4.5:opencode-linux-x64-musl.tar.gz)            echo 1e6462599dc1ba45bd94a5c8a30b7a58939a1296ef801512f962cdd1758ed546 ;;
    2.4.5:opencode-linux-x64-baseline-musl.tar.gz)   echo 1e6462599dc1ba45bd94a5c8a30b7a58939a1296ef801512f962cdd1758ed546 ;;
    2.4.5:opencode-linux-arm64.tar.gz)               echo d9728b00903624972871c9c19d5c66a1851f8499d532c93666acf5a465454a5e ;;
    2.4.5:opencode-linux-arm64-musl.tar.gz)          echo 77e69cecf73860933f9b6ef2f5950fb93c54a81ab8fa85908ca01f5167db9af5 ;;
    *) return 1 ;;
  esac
}
UPSTREAM_SUMS_VERSIONS=" 2.4.5 "   # releases that ship a SHA256SUMS asset

[ "$(uname -s)" = "Linux" ] || { echo "This script supports Linux only (team VMs)."; exit 1; }
case "$(uname -m)" in
  x86_64|amd64) ARCH=x64 ;;
  aarch64|arm64) ARCH=arm64 ;;
  *) echo "Unsupported CPU: $(uname -m)"; exit 1 ;;
esac
need=(tar sha256sum); [ -n "$ARCHIVE" ] || need+=(curl)
for c in "${need[@]}"; do command -v "$c" >/dev/null || { echo "Missing prerequisite: $c"; exit 1; }; done

# Same variant rules as the official installer: -baseline when the CPU has no AVX2, -musl on musl libc.
target="linux-$ARCH"
if [ "$ARCH" = x64 ] && ! grep -qwi avx2 /proc/cpuinfo 2>/dev/null; then target="$target-baseline"; fi
ldd_out=""; command -v ldd >/dev/null 2>&1 && ldd_out="$(ldd --version 2>&1 || true)"
if [ -f /etc/alpine-release ] || grep -qi musl <<<"$ldd_out"; then target="$target-musl"; fi
ASSET="opencode-$target.tar.gz"
SHA="$(pinned_sha "$VERSION" "$ASSET")" || { echo "No pinned checksum for OpenCode $VERSION / $ASSET."; echo "Supported versions: 2.4.5 (default, V2), 1.18.29 (V1, --v1). To add one, pin its SHA-256 in pinned_sha()."; exit 1; }

BIN="$OC_HOME/bin/opencode"
installed_version() { [ -x "$BIN" ] && "$BIN" --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1 || true; }

say "OpenCode $VERSION ($ASSET) -> $BIN"
cur="$(installed_version)"
if [ "$cur" = "$VERSION" ] && [ "$FORCE" = 0 ]; then
  echo "Already installed: opencode $cur at $BIN (use --force to reinstall)."
  link_only=1
else
  link_only=0
  [ -n "$cur" ] && echo "Replacing installed version $cur with $VERSION."
fi

if [ "$link_only" = 0 ]; then
  TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
  if [ -n "$ARCHIVE" ]; then
    [ -f "$ARCHIVE" ] || { echo "Archive not found: $ARCHIVE"; exit 1; }
    run cp "$ARCHIVE" "$TMP/$ASSET"
  else
    run curl -fsSL --proto '=https' --tlsv1.2 -o "$TMP/$ASSET" "$BASE/v$VERSION/$ASSET"
  fi
  if [ "$DRY" = 1 ]; then
    echo "+ verify SHA-256 of $ASSET equals $SHA"
  else
    echo "$SHA  $TMP/$ASSET" | sha256sum -c - || { echo "Checksum mismatch for $ASSET - stopping. Nothing was installed."; exit 1; }
    if [ -z "$ARCHIVE" ] && [[ "$UPSTREAM_SUMS_VERSIONS" == *" $VERSION "* ]]; then
      sums="$(curl -fsSL --proto '=https' "$BASE/v$VERSION/SHA256SUMS")"
      grep -q "^$SHA  $ASSET\$" <<<"$sums" || { echo "Upstream SHA256SUMS disagrees for $ASSET - stopping."; exit 1; }
      echo "Upstream SHA256SUMS agrees."
    fi
  fi
  run tar -xzf "$TMP/$ASSET" -C "$TMP" opencode
  run mkdir -p "$OC_HOME/bin"
  run install -m 0755 "$TMP/opencode" "$BIN.new"
  run mv -f "$BIN.new" "$BIN"          # atomic replace, safe if opencode is running
  [ "$DRY" = 1 ] || { got="$(installed_version)"; [ "$got" = "$VERSION" ] || { echo "Installed binary reports '$got', expected $VERSION."; exit 1; }; echo "Installed: opencode $got"; }
fi

run mkdir -p "$LINK_DIR"
if [ "$(readlink "$LINK_DIR/opencode" 2>/dev/null || true)" != "$BIN" ]; then
  if [ -e "$LINK_DIR/opencode" ] && [ ! -L "$LINK_DIR/opencode" ]; then
    echo "NOTE: $LINK_DIR/opencode exists and is not a symlink; leaving it alone."
  else
    run ln -sfn "$BIN" "$LINK_DIR/opencode"
  fi
fi
case ":$PATH:" in *":$LINK_DIR:"*) ;; *) echo "NOTE: $LINK_DIR is not on your PATH. Add this line to ~/.bashrc:  export PATH=\"$LINK_DIR:\$PATH\"" ;; esac
case "$VERSION" in
  1.*) echo "This is OpenCode 1.x (opt-in): topic folders use opencode.json + compat/opencode-v1/ (seed-vm.sh --v1 stages them that way)." ;;
  *)   echo "This is OpenCode 2.x: topic folders use opencode.jsonc + .opencode/agents (default format)." ;;
esac
echo "Next: vm-seed/verify-vm.sh"
