#!/usr/bin/env bash
# Install a PINNED Claude Code CLI and the Claude Code VS Code extension for the current user (no sudo, no Node.js,
# no Anthropic login). Idempotent. Settings that point Claude Code at the lab's NAI Agent Gateway are NOT written here:
# vm-seed/configure-endpoint.sh does that (~/.claude/settings.json), and seed-vm.sh runs both.
#
# Usage:  vm-seed/install-claude.sh [--version 2.1.337] [--force] [--dry-run] [--archive FILE]
#                                   [--no-extension] [--extension-archive FILE] [--no-cli]
# Env:    CLAUDE_HOME           install root (default ~/.local/lib/claude-code)
#         BIN_LINK_DIR          where the `claude` symlink goes (default ~/.local/bin)
#         CODE_SERVER_DATA_DIR  --user-data-dir of the code-server service (default ~/.local/share/code-server)
#         CODE_SERVER_BIN       code-server to install the extension with (default: `code-server` on PATH or in BIN_LINK_DIR)
#
# 1. CLI. Source: Anthropic's own release host, https://downloads.claude.ai/claude-code-releases/<ver>/<platform>/claude
#    (a single native binary; this is the URL Anthropic's official install.sh uses). Pinned SHA-256 per platform = the
#    `checksum` values in Anthropic's signed-by-host manifest.json for that version (checked 2026-12-07; the linux-x64 binary
#    was also downloaded and hashed). The binary is verified before anything is installed. We do not run `claude install`
#    or add shell integration: auto-update is also switched off in settings (DISABLE_AUTOUPDATER).
# 2. Extension. Anthropic.claude-code 2.1.337 (publisher Anthropic; published on Open VSX, which is the registry code-server uses),
#    the platform build linux-x64 or linux-arm64, pinned by SHA-256 (equal to the sha256 file Open VSX serves). It bundles
#    its own copy of the same Claude Code and reads ~/.claude/settings.json (env, modelOverrides) like the CLI does.
#    This script also merges claudeCode.* user settings into code-server so the panel never asks for an Anthropic sign-in.
# --no-extension skips the extension (and those settings); --extension-archive FILE uses a pre-downloaded .vsix (offline VMs);
# --archive FILE uses a pre-downloaded CLI binary (offline VMs). Checksums are always verified.
# Linux x86_64 / aarch64 (glibc or musl). Needs: curl (unless archives are given), sha256sum, python3 (settings merge).
set -euo pipefail

VERSION=2.1.337; FORCE=0; DRY=0; ARCHIVE=""; WITH_EXT=1; EXT_ARCHIVE=""; WITH_CLI=1
while [ $# -gt 0 ]; do
  case "$1" in
    --version) VERSION="${2:?}"; shift 2 ;;
    --force) FORCE=1; shift ;;
    --dry-run) DRY=1; shift ;;
    --archive) ARCHIVE="${2:?}"; shift 2 ;;
    --no-extension) WITH_EXT=0; shift ;;
    --extension-archive) EXT_ARCHIVE="${2:?}"; shift 2 ;;
    --no-cli) WITH_CLI=0; shift ;;
    -h|--help) sed -n '2,24p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done
VERSION="${VERSION#v}"
CL_HOME="${CLAUDE_HOME:-$HOME/.local/lib/claude-code}"
LINK_DIR="${BIN_LINK_DIR:-$HOME/.local/bin}"
BASE="https://downloads.claude.ai/claude-code-releases"
run() { echo "+ $*"; [ "$DRY" = 1 ] || "$@"; }

[ "$(uname -s)" = Linux ] || { echo "Linux only."; exit 1; }
case "$(uname -m)" in x86_64|amd64) ARCH=x64 ;; aarch64|arm64) ARCH=arm64 ;; *) echo "Unsupported CPU: $(uname -m)"; exit 1 ;; esac
PLATFORM="linux-$ARCH"
if [ -f "/lib/libc.musl-x86_64.so.1" ] || [ -f "/lib/libc.musl-aarch64.so.1" ]; then PLATFORM="$PLATFORM-musl"; fi
case "$VERSION:$PLATFORM" in
  2.1.337:linux-x64)         SHA=e102f5752019657477a0f39f9c8eed2bab7bf99e6adbbe4be10f939a8990e282 ;;
  2.1.337:linux-arm64)       SHA=1159d8c5981163c3c988f8f543f0314ae2decee19d9c97926bad203ce93fb5ca ;;
  2.1.337:linux-x64-musl)    SHA=cd423eaa2cbb6d52e20439213bb2c8828676bd4caad652f824b8b931f157470e ;;
  2.1.337:linux-arm64-musl)  SHA=7ba572ed08c0ff12023ac1e21a5f774b2a6b07b092594514b7e6ba03c53b017d ;;
  *) echo "No pinned checksum for Claude Code $VERSION / $PLATFORM. Supported: 2.1.337. Pin the SHA-256 from $BASE/<ver>/manifest.json in this script to add one."; exit 1 ;;
esac
need=(sha256sum); { [ -n "$ARCHIVE" ] || [ "$WITH_CLI" = 0 ]; } || need+=(curl)
for c in "${need[@]}"; do command -v "$c" >/dev/null || { echo "Missing prerequisite: $c"; exit 1; }; done

TARGET="$CL_HOME/$VERSION/claude"
installed_ok() { local out; [ -x "$TARGET" ] || return 1; out="$("$TARGET" --version 2>&1 || true)"; grep -qE "^$VERSION " <<<"$out"; }

if [ "$WITH_CLI" = 1 ]; then
  echo "== Claude Code CLI $VERSION ($PLATFORM) -> $TARGET"
  if [ "$FORCE" = 0 ] && installed_ok; then
    echo "Already installed: Claude Code $VERSION (use --force to reinstall)."
  else
    TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
    if [ -n "$ARCHIVE" ]; then
      [ -f "$ARCHIVE" ] || { echo "Archive not found: $ARCHIVE"; exit 1; }
      run cp "$ARCHIVE" "$TMP/claude"
    else
      run curl -fsSL --proto '=https' --tlsv1.2 -o "$TMP/claude" "$BASE/$VERSION/$PLATFORM/claude"
    fi
    if [ "$DRY" = 1 ]; then echo "+ verify SHA-256 of the claude binary equals $SHA"
    else
      echo "$SHA  $TMP/claude" | sha256sum -c - || { echo "Checksum mismatch for the Claude Code binary - stopping. Nothing was installed."; exit 1; }
    fi
    run mkdir -p "$CL_HOME/$VERSION"
    run chmod 755 "$TMP/claude"
    run mv -f "$TMP/claude" "$TARGET.new"
    run mv -f "$TARGET.new" "$TARGET"
    if [ "$DRY" = 0 ]; then installed_ok || { echo "Installed binary does not report $VERSION."; exit 1; }; echo "Installed: Claude Code $VERSION"; fi
  fi
  run mkdir -p "$LINK_DIR"
  run ln -sfn "$TARGET" "$LINK_DIR/claude"
  case ":$PATH:" in *":$LINK_DIR:"*) ;; *) echo "NOTE: $LINK_DIR is not on your PATH. Add:  export PATH=\"$LINK_DIR:\$PATH\"" ;; esac
fi

# ---- VS Code extension ----------------------------------------------------------------------------------------------------------------
[ "$WITH_EXT" = 1 ] || { echo "== Claude Code VS Code extension skipped (--no-extension)"; exit 0; }
EXT_ID=Anthropic.claude-code; EXT_VER=2.1.337
case "$ARCH" in
  x64)   EXT_TP=linux-x64;   EXT_SHA=313c482e642e31c3e3f9b99ee2740468ec07d3c5a0035db38900e8a253b28dc3 ;;
  arm64) EXT_TP=linux-arm64; EXT_SHA=4683d7676a2347595aa55065c264e346380282a9f54986a705e2996973244f7a ;;
esac
EXT_URL="https://open-vsx.org/api/Anthropic/claude-code/$EXT_TP/$EXT_VER/file/Anthropic.claude-code-$EXT_VER@$EXT_TP.vsix"
DATA_DIR="${CODE_SERVER_DATA_DIR:-$HOME/.local/share/code-server}"
CS_BIN="${CODE_SERVER_BIN:-}"
[ -n "$CS_BIN" ] || CS_BIN="$(command -v code-server 2>/dev/null || true)"
[ -n "$CS_BIN" ] || { [ -x "$LINK_DIR/code-server" ] && CS_BIN="$LINK_DIR/code-server"; } || true
echo "== extension $EXT_ID $EXT_VER ($EXT_TP, Open VSX) -> $DATA_DIR/extensions"
if [ -z "$CS_BIN" ] && [ "$DRY" = 0 ]; then
  echo "code-server was not found (run vm-seed/install-code-server.sh first, or set CODE_SERVER_BIN). Extension NOT installed."; exit 1
fi
cs() { "$CS_BIN" --user-data-dir "$DATA_DIR" "$@"; }
has_ext() { local o; o="$(cs --list-extensions --show-versions 2>/dev/null || true)"; grep -qix "$EXT_ID@$EXT_VER" <<<"$o"; }
if [ "$DRY" = 0 ] && [ "$FORCE" = 0 ] && has_ext; then
  echo "Already installed: $EXT_ID@$EXT_VER"
else
  XTMP="$(mktemp -d)"; trap 'rm -rf "$XTMP"; [ -z "${TMP:-}" ] || rm -rf "$TMP"' EXIT
  if [ -n "$EXT_ARCHIVE" ]; then
    [ -f "$EXT_ARCHIVE" ] || { echo "Extension archive not found: $EXT_ARCHIVE"; exit 1; }
    run cp "$EXT_ARCHIVE" "$XTMP/Anthropic.claude-code-$EXT_VER@$EXT_TP.vsix"
  else
    command -v curl >/dev/null || { echo "Missing prerequisite: curl"; exit 1; }
    run curl -fsSL --proto '=https' --tlsv1.2 -o "$XTMP/Anthropic.claude-code-$EXT_VER@$EXT_TP.vsix" "$EXT_URL"
  fi
  if [ "$DRY" = 1 ]; then echo "+ verify SHA-256 of the .vsix equals $EXT_SHA"
  else
    echo "$EXT_SHA  $XTMP/Anthropic.claude-code-$EXT_VER@$EXT_TP.vsix" | sha256sum -c - || { echo "Checksum mismatch for $EXT_ID - not installing it."; exit 1; }
  fi
  run mkdir -p "$DATA_DIR"
  if [ "$DRY" = 1 ]; then echo "+ code-server --user-data-dir $DATA_DIR --install-extension <vsix>"
  else cs --install-extension "$XTMP/Anthropic.claude-code-$EXT_VER@$EXT_TP.vsix" 2>&1 | grep -v 'config file' || true; fi
  if [ "$DRY" = 0 ]; then
    has_ext || { echo "Extension $EXT_ID@$EXT_VER is not installed after the install step."; exit 1; }
    echo "Installed: $EXT_ID@$EXT_VER"
  fi
fi

echo "== user settings: Claude Code panel never asks for a sign-in ($DATA_DIR/User/settings.json)"
if [ "$DRY" = 1 ]; then echo "+ merge settings (claudeCode.disableLoginPrompt=true, claudeCode.hideOnboarding=true, ...)"; exit 0; fi
mkdir -p "$DATA_DIR/User"
python3 - "$DATA_DIR/User/settings.json" <<'PY'
import json, os, sys
path = sys.argv[1]
want = {
    "claudeCode.disableLoginPrompt": True,    # the lab uses the NAI gateway token from ~/.claude/settings.json, not an Anthropic sign-in
    "claudeCode.hideOnboarding": True,
    "claudeCode.promptSuggestions": False,    # the extension documents this as unavailable with third-party providers
    "claudeCode.useTerminal": True,           # the editor button opens `claude` in a terminal; the webview tab stays blank in code-server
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
