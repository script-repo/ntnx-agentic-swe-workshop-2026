#!/usr/bin/env bash
# Install a PINNED code-server (browser VS Code) for the current user (no sudo). Idempotent.
#
# Usage:  vm-seed/install-code-server.sh [--version 4.149.0] [--force] [--dry-run] [--archive FILE]
# Env:    CODE_SERVER_HOME  install root (default ~/.local/lib/code-server)
#         BIN_LINK_DIR      where the `code-server` symlink goes (default ~/.local/bin)
#
# Source: official release assets at github.com/coder/code-server/releases (asset
# code-server-<ver>-linux-<amd64|arm64>.tar.gz, a self-contained build that bundles its own Node.js).
# Checksums: upstream publishes NO checksum file for this release (checked 2026-12-07: the release has only the
# .deb/.rpm/tar.gz assets and package.tar.gz). The pinned SHA-256 values below are the digests GitHub records for each
# asset of the (immutable) v4.149.0 release; linux-amd64 was also re-verified by downloading the asset.
# Linux x86_64 / aarch64, glibc. Needs: curl (unless --archive), tar, sha256sum.
set -euo pipefail

VERSION=4.149.0; FORCE=0; DRY=0; ARCHIVE=""
while [ $# -gt 0 ]; do
  case "$1" in
    --version) VERSION="${2:?}"; shift 2 ;;
    --force) FORCE=1; shift ;;
    --dry-run) DRY=1; shift ;;
    --archive) ARCHIVE="${2:?}"; shift 2 ;;
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done
VERSION="${VERSION#v}"
CS_HOME="${CODE_SERVER_HOME:-$HOME/.local/lib/code-server}"
LINK_DIR="${BIN_LINK_DIR:-$HOME/.local/bin}"
BASE="https://github.com/coder/code-server/releases/download"
run() { echo "+ $*"; [ "$DRY" = 1 ] || "$@"; }

[ "$(uname -s)" = Linux ] || { echo "Linux only."; exit 1; }
case "$(uname -m)" in x86_64|amd64) ARCH=amd64 ;; aarch64|arm64) ARCH=arm64 ;; *) echo "Unsupported CPU: $(uname -m)"; exit 1 ;; esac
case "$VERSION:$ARCH" in
  4.149.0:amd64) SHA=2a6afc1696d11214b03ac6114e7a46e87d6454efb022f9d5bee4d1fd10e510c1 ;;
  4.149.0:arm64) SHA=f9b22c68c3a6a4ecacd06ff6ad800f2913af33c6c87dfa5715f0b54fedbc7067 ;;
  *) echo "No pinned checksum for code-server $VERSION / $ARCH. Supported: 4.149.0. Pin a new SHA-256 in this script to add one."; exit 1 ;;
esac
need=(tar sha256sum); [ -n "$ARCHIVE" ] || need+=(curl)
for c in "${need[@]}"; do command -v "$c" >/dev/null || { echo "Missing prerequisite: $c"; exit 1; }; done

DIRNAME="code-server-$VERSION-linux-$ARCH"
ASSET="$DIRNAME.tar.gz"
TARGET="$CS_HOME/$DIRNAME"
installed_ok() {   # --version may log a "Wrote default config" line first, so use a scratch config dir and look at every line
  local out cfg; [ -x "$TARGET/bin/code-server" ] || return 1
  cfg="$(mktemp -d)"; out="$(XDG_CONFIG_HOME="$cfg" "$TARGET/bin/code-server" --version 2>&1 || true)"; rm -rf "$cfg"
  grep -qE "^$VERSION " <<<"$out"
}

echo "== code-server $VERSION ($ASSET) -> $TARGET"
if [ "$FORCE" = 0 ] && installed_ok; then
  echo "Already installed: code-server $VERSION (use --force to reinstall)."
else
  TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
  if [ -n "$ARCHIVE" ]; then
    [ -f "$ARCHIVE" ] || { echo "Archive not found: $ARCHIVE"; exit 1; }
    run cp "$ARCHIVE" "$TMP/$ASSET"
  else
    run curl -fsSL --proto '=https' --tlsv1.2 -o "$TMP/$ASSET" "$BASE/v$VERSION/$ASSET"
  fi
  if [ "$DRY" = 1 ]; then echo "+ verify SHA-256 of $ASSET equals $SHA"
  else
    echo "$SHA  $TMP/$ASSET" | sha256sum -c - || { echo "Checksum mismatch for $ASSET - stopping. Nothing was installed."; exit 1; }
  fi
  run mkdir -p "$CS_HOME"
  run tar -xzf "$TMP/$ASSET" -C "$TMP"
  run rm -rf "$TARGET.new"
  run mv "$TMP/$DIRNAME" "$TARGET.new"
  run rm -rf "$TARGET"
  run mv "$TARGET.new" "$TARGET"
  if [ "$DRY" = 0 ]; then installed_ok || { echo "Installed binary does not report $VERSION."; exit 1; }; echo "Installed: code-server $VERSION"; fi
fi
run mkdir -p "$LINK_DIR"
run ln -sfn "$TARGET/bin/code-server" "$LINK_DIR/code-server"
case ":$PATH:" in *":$LINK_DIR:"*) ;; *) echo "NOTE: $LINK_DIR is not on your PATH. Add:  export PATH=\"$LINK_DIR:\$PATH\"" ;; esac
