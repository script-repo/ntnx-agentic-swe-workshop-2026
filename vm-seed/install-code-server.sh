#!/usr/bin/env bash
# Install a PINNED code-server (browser VS Code) for the current user (no sudo). Idempotent.
#
# Usage:  vm-seed/install-code-server.sh [--version 4.149.0] [--force] [--dry-run] [--archive FILE]
#                                        [--no-extension] [--extension-archive FILE]
# Env:    CODE_SERVER_HOME      install root (default ~/.local/lib/code-server)
#         BIN_LINK_DIR          where the `code-server` symlink goes (default ~/.local/bin)
#         CODE_SERVER_DATA_DIR  --user-data-dir of the service (default ~/.local/share/code-server); the extension and
#                               the user settings below are written under it (User/settings.json, extensions/)
#
# After code-server itself, this script also (1) installs the OFFICIAL OpenCode extension, sst-dev.opencode 1.0.1 (the
# publisher SST/anomalyco; MIT; published on Open VSX, which is the registry code-server uses), from the Open VSX .vsix,
# pinned by SHA-256 (equal to the sha256 file Open VSX serves for it); and (2) merges user settings that turn the built-in
# GitHub Copilot Chat off (chat.disableAIFeatures, github.copilot.enable) so attendees get OpenCode instead.
# --no-extension skips both; --extension-archive FILE uses a pre-downloaded .vsix (offline VMs; the checksum is still verified).
#
# Source: official release assets at github.com/coder/code-server/releases (asset
# code-server-<ver>-linux-<amd64|arm64>.tar.gz, a self-contained build that bundles its own Node.js).
# Checksums: upstream publishes NO checksum file for this release (checked 2026-12-07: the release has only the
# .deb/.rpm/tar.gz assets and package.tar.gz). The pinned SHA-256 values below are the digests GitHub records for each
# asset of the (immutable) v4.149.0 release; linux-amd64 was also re-verified by downloading the asset.
# Linux x86_64 / aarch64, glibc. Needs: curl (unless --archive), tar, sha256sum.
set -euo pipefail

VERSION=4.149.0; FORCE=0; DRY=0; ARCHIVE=""; WITH_EXT=1; EXT_ARCHIVE=""
while [ $# -gt 0 ]; do
  case "$1" in
    --version) VERSION="${2:?}"; shift 2 ;;
    --force) FORCE=1; shift ;;
    --dry-run) DRY=1; shift ;;
    --archive) ARCHIVE="${2:?}"; shift 2 ;;
    --no-extension) WITH_EXT=0; shift ;;
    --extension-archive) EXT_ARCHIVE="${2:?}"; shift 2 ;;
    -h|--help) sed -n '2,22p' "$0"; exit 0 ;;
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

# ---- OpenCode extension (instead of GitHub Copilot) + user settings ------------------------------------------------------------------
[ "$WITH_EXT" = 1 ] || { echo "== OpenCode extension skipped (--no-extension)"; exit 0; }
EXT_ID=sst-dev.opencode; EXT_VER=1.0.1
EXT_SHA=3720676437e00d8f7b17ff6fdb68137bd5709ee572ed265cd746a1c70a72dec6
EXT_URL="https://open-vsx.org/api/sst-dev/opencode/$EXT_VER/file/sst-dev.opencode-$EXT_VER.vsix"
DATA_DIR="${CODE_SERVER_DATA_DIR:-$HOME/.local/share/code-server}"
CS_BIN="$TARGET/bin/code-server"
cs() { "$CS_BIN" --user-data-dir "$DATA_DIR" "$@"; }
has_ext() { local o; o="$(cs --list-extensions --show-versions 2>/dev/null || true)"; grep -qx "$EXT_ID@$EXT_VER" <<<"$o"; }

echo "== extension $EXT_ID $EXT_VER (Open VSX, official OpenCode extension) -> $DATA_DIR/extensions"
if [ "$DRY" = 0 ] && [ "$FORCE" = 0 ] && has_ext; then
  echo "Already installed: $EXT_ID@$EXT_VER"
else
  XTMP="$(mktemp -d)"; trap 'rm -rf "$XTMP"; [ -z "${TMP:-}" ] || rm -rf "$TMP"' EXIT
  if [ -n "$EXT_ARCHIVE" ]; then
    [ -f "$EXT_ARCHIVE" ] || { echo "Extension archive not found: $EXT_ARCHIVE"; exit 1; }
    run cp "$EXT_ARCHIVE" "$XTMP/ext.vsix"
  else
    run curl -fsSL --proto '=https' --tlsv1.2 -o "$XTMP/ext.vsix" "$EXT_URL"
  fi
  if [ "$DRY" = 1 ]; then echo "+ verify SHA-256 of the .vsix equals $EXT_SHA"
  else
    echo "$EXT_SHA  $XTMP/ext.vsix" | sha256sum -c - || { echo "Checksum mismatch for $EXT_ID - not installing it."; exit 1; }
  fi
  run mkdir -p "$DATA_DIR"
  if [ "$DRY" = 1 ]; then echo "+ code-server --user-data-dir $DATA_DIR --install-extension <vsix>"
  else cs --install-extension "$XTMP/ext.vsix" 2>&1 | grep -v 'config file' || true; fi
  if [ "$DRY" = 0 ]; then
    has_ext || { echo "Extension $EXT_ID@$EXT_VER is not installed after the install step."; exit 1; }
    echo "Installed: $EXT_ID@$EXT_VER"
  fi
fi

echo "== user settings: GitHub Copilot Chat off, OpenCode on ($DATA_DIR/User/settings.json)"
if [ "$DRY" = 1 ]; then echo "+ merge settings (chat.disableAIFeatures=true, github.copilot.enable={\"*\":false}, ...)"; exit 0; fi
mkdir -p "$DATA_DIR/User"
python3 - "$DATA_DIR/User/settings.json" <<'PY'
import json, os, sys
path = sys.argv[1]
want = {
    "chat.disableAIFeatures": True,                 # hides VS Code's built-in Chat view and disables the bundled Copilot Chat extension
    "github.copilot.enable": {"*": False},          # no Copilot inline completions, for any language
    "github.copilot.nextEditSuggestions.enabled": False,
    "extensions.ignoreRecommendations": True,       # never recommend Copilot or other AI extensions
    "extensions.autoUpdate": False,                 # keep the pinned OpenCode extension
    "extensions.autoCheckUpdates": False,
    "workbench.startupEditor": "none",
    "terminal.integrated.defaultProfile.linux": "bash",   # the OpenCode extension types `opencode` into a bash terminal
}
cur = {}
if os.path.exists(path):
    try:
        with open(path) as f:
            cur = json.load(f)
        if not isinstance(cur, dict):
            raise ValueError("not an object")
    except Exception as e:
        print("NOTE: %s is not plain JSON (%s); left unchanged. Add these settings yourself: %s" % (path, e, json.dumps(want)))
        sys.exit(0)
cur.update(want)
tmp = path + ".tmp"
with open(tmp, "w") as f:
    json.dump(cur, f, indent=2); f.write("\n")
os.replace(tmp, path)
print("settings written: " + ", ".join(sorted(want)))
PY
