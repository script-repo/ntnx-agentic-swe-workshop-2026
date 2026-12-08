#!/usr/bin/env bash
# One-line setup for a team VM (Linux): clone this repo, then seed OpenCode + code-server + workspaces + services.
#
#   curl -fsSL https://raw.githubusercontent.com/script-repo/ntnx-agentic-swe-workshop-2026/main/bootstrap.sh | bash
#
# With options (everything after `--` goes to vm-seed/seed-vm.sh; try --help there):
#   curl -fsSL <url> | bash -s -- --team grp02 --topics 01 --oc-port 4096 --cs-port 8080
# With endpoint settings (set the variables on the bash side of the pipe; they are never echoed or put in the URL):
#   curl -fsSL <url> | NAI_BASE_URL=https://host/enterpriseai/gateway/v1 NAI_API_KEY=... NAI_MODEL=... bash
#   (to keep the key out of shell history, put KEY=VALUE lines in a file and pass:  bash -s -- --secrets-file /path/file)
# OpenCode 2.x (the default, pinned 2.4.5) always asks for a web password (user "opencode"; it has no no-auth mode). The lab default
# password is `opencode`. Override it with WORKSHOP_OC_PASSWORD=... next to the NAI_* variables. A re-run with no flag keeps a password already on the VM.
# Show it with vm-seed/services.sh password. To rotate the inference endpoint later without reseeding: vm-seed/configure-endpoint.sh (or: vm-seed/services.sh endpoint).
# Claude Code (pinned CLI + VS Code extension) is installed too and talks natively to the NAI Agent Gateway's Messages API: set NAI_CLAUDE_MODEL (a Messages-type unified endpoint name; default NAI_MODEL), optionally NAI_ANTHROPIC_BASE_URL and NAI_CLAUDE_API_KEY. Add NAI_INSECURE_TLS=1 when the gateway certificate is not trusted. Skip Claude Code with --no-claude. See vm-seed/README.md.
# Bootstrap-only options (before the seed options):
#   --dir DIR        install directory (default ~/ntnx-agentic-swe-workshop-2026, or $WORKSHOP_REPO_DIR)
#   --ref REF        branch or tag to use (default main)
#   --repo-url URL   clone URL (default $WORKSHOP_REPO_URL or the public GitHub URL)
#   --dry-run        change nothing: clone to a temp folder if needed and print the seed plan
# Safe to re-run: it updates the clone (fast-forward only), keeps existing settings and staged work, and restarts the
# services only when their settings changed. Scanner install (trivy, semgrep, ...) runs only with root or passwordless sudo.
set -euo pipefail

REPO_URL="${WORKSHOP_REPO_URL:-https://github.com/script-repo/ntnx-agentic-swe-workshop-2026.git}"
DIR="${WORKSHOP_REPO_DIR:-$HOME/ntnx-agentic-swe-workshop-2026}"
REF="${WORKSHOP_REF:-main}"; DRY=0; pass=()
while [ $# -gt 0 ]; do
  case "$1" in
    --dir) DIR="${2:?--dir needs a path}"; shift 2 ;;
    --ref) REF="${2:?--ref needs a value}"; shift 2 ;;
    --repo-url) REPO_URL="${2:?--repo-url needs a value}"; shift 2 ;;
    --dry-run) DRY=1; pass+=(--dry-run); shift ;;
    -h|--help) sed -n '2,21p' "$0"; exit 0 ;;
    *) pass+=("$1"); shift ;;
  esac
done

say() { echo "[bootstrap] $*"; }
[ "$(uname -s)" = Linux ] || { echo "This bootstrap supports Linux only." >&2; exit 1; }
[ "$(id -u)" != 0 ] || say "WARNING: running as root. Workspaces and services will belong to root; a normal lab user is recommended."

# ---- dependencies: git, curl, tar (+ coreutils sha256sum, python3 checked later by seed-vm.sh) --------------------------------
missing=(); for c in git curl tar sha256sum python3 gh; do command -v "$c" >/dev/null 2>&1 || missing+=("$c"); done
if [ "${#missing[@]}" -gt 0 ]; then
  say "missing tools: ${missing[*]}"
  sudo_cmd=""; if [ "$(id -u)" = 0 ]; then sudo_cmd="env"; elif command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then sudo_cmd="sudo -n"; fi
  if [ -z "$sudo_cmd" ]; then
    echo "Cannot install them automatically (no root and no passwordless sudo). Ask an admin to run, for example:" >&2
    echo "    sudo apt-get install -y git curl tar coreutils python3 python3-venv python3-yaml gh     (Debian/Ubuntu)" >&2
    echo "    sudo dnf install -y git curl tar coreutils python3 python3-pyyaml gh               (RHEL/Fedora)" >&2
    exit 1
  fi
  if [ "$DRY" = 1 ]; then say "[dry-run] would install: ${missing[*]} via $sudo_cmd apt-get/dnf"
  elif command -v apt-get >/dev/null 2>&1; then $sudo_cmd apt-get update -qq </dev/null && $sudo_cmd apt-get install -y -qq git curl tar coreutils python3 python3-venv python3-yaml gh </dev/null
  elif command -v dnf >/dev/null 2>&1; then $sudo_cmd dnf install -y -q git curl tar coreutils python3 python3-pyyaml gh </dev/null
  else echo "No apt-get or dnf found: install ${missing[*]} manually and re-run." >&2; exit 1; fi
fi

# ---- get or update the repo ----------------------------------------------------------------------------------------------------------
tmp_clone=""
cleanup() { [ -z "$tmp_clone" ] || rm -rf "$tmp_clone"; }
trap cleanup EXIT
if [ -d "$DIR/.git" ]; then
  say "updating $DIR (fast-forward only)"
  if [ -n "$(git -C "$DIR" status --porcelain 2>/dev/null)" ]; then say "local changes present: keeping the current checkout as is"
  elif [ "$DRY" = 1 ]; then say "[dry-run] would run: git fetch + merge --ff-only origin/$REF"
  else
    git -C "$DIR" fetch -q origin "$REF" </dev/null && git -C "$DIR" checkout -q "$REF" 2>/dev/null || true
    git -C "$DIR" merge -q --ff-only "origin/$REF" </dev/null 2>/dev/null || say "could not fast-forward (diverged?): keeping the current checkout"
  fi
elif [ -e "$DIR" ] && [ -n "$(ls -A "$DIR" 2>/dev/null)" ]; then
  echo "$DIR exists and is not a git checkout of this repo. Choose another folder with --dir." >&2; exit 1
elif [ "$DRY" = 1 ]; then
  tmp_clone="$(mktemp -d)"; say "[dry-run] cloning to a temporary folder to show the plan (would clone to $DIR)"
  git clone -q --branch "$REF" "$REPO_URL" "$tmp_clone/repo" </dev/null; DIR="$tmp_clone/repo"
else
  say "cloning $REPO_URL ($REF) into $DIR"
  git clone -q --branch "$REF" "$REPO_URL" "$DIR" </dev/null
fi
[ -x "$DIR/vm-seed/seed-vm.sh" ] || { echo "vm-seed/seed-vm.sh not found in $DIR - wrong repo or branch?" >&2; exit 1; }
say "repo at $(git -C "$DIR" rev-parse --short HEAD 2>/dev/null || echo '?') - starting vm-seed/seed-vm.sh"
"$DIR/vm-seed/seed-vm.sh" "${pass[@]}" </dev/null
