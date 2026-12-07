#!/usr/bin/env bash
# Seed ONE team VM so attendees only need a browser. Run it as the lab user (the account that will own the
# workspaces) BEFORE the event. Idempotent: safe to re-run; it never overwrites attendee work.
#
#   vm-seed/seed-vm.sh [options]            (usually called by bootstrap.sh)
#
# What it does:
#   1. checks base tools (+PyYAML); 2. writes the endpoint settings (0600, outside the repo);
#   3. installs pinned OpenCode and pinned code-server (user-level, checksum-verified);
#   4. optionally installs the pinned scanners + offline caches (needs root / non-interactive sudo);
#   5. writes the global OpenCode provider config (env references only, no key inside);
#   6. stages the topic workspaces (start.sh, non-interactive);
#   7. installs + starts the OpenCode web and code-server services and prints the URLs. OpenCode 2.x (the default) has no
#      no-auth mode: it always asks for a password (user "opencode"). The seed generates one, or uses WORKSHOP_OC_PASSWORD.
#      Show it later with:  vm-seed/services.sh password    (one-click sign-in link: vm-seed/services.sh link)
#
# Endpoint settings (never echoed): flags/env/secrets-file, first match wins:
#   --secrets-file FILE (KEY=VALUE lines) | env NAI_BASE_URL NAI_API_KEY NAI_MODEL | values already in endpoint.env | placeholders
# Options:
#   --team grpNN            team seat (default: from hostname like app-grp-02, else $TEAM, else grp01)
#   --org NAME              GitHub org/user for the team repo remote (default $GITHUB_ORG or "workshop-org")
#   --topics LIST           01 (default) | all | none | comma list of numbers/slugs, e.g. 01,04
#   --default-topic N       topic OpenCode opens in (default: first of --topics)
#   --workspace-root DIR    default ~/workshop
#   --opencode-version V    2.4.5 (default) or 1.18.29 (--v1)         --code-server-version V (default 4.149.0)
#   --oc-password PW        fixed OpenCode web password for the whole team (also env WORKSHOP_OC_PASSWORD, min 8 chars,
#                           no spaces or quotes). Default: generated once per VM and kept in service.env (mode 0600).
#   --oc-host H --oc-port P default 0.0.0.0 4096                      --cs-host H --cs-port P default 0.0.0.0 8080
#   --code-server-password PW   optional; default is --auth none (also env CODE_SERVER_PASSWORD)
#   --service-mode auto|systemd-user|systemd-system|process|none   (default auto)
#   --vm-tools auto|yes|no  scanners (trivy/semgrep/...): auto = only if root or `sudo -n` works (default)
#   --seed-tag TAG          image seed tag from your facilitator, written into the staged deploy files
#   --restage               move an existing staged workspace aside (<dir>.bak-<time>) and stage it again
#   --opencode-archive F / --code-server-archive F   use pre-downloaded release archives (offline VMs)
#   --vscode-extension-archive F   pre-downloaded sst-dev.opencode-1.0.1.vsix (offline VMs)   --no-vscode-extension   skip it (and the Copilot-off settings)
#   --public-host HOST      name/IP to print in URLs (default: auto-detected)
#   --dry-run               show what would be done; change nothing
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(dirname "$here")"
CONF="${WORKSHOP_CONFIG_DIR:-$HOME/.config/workshop}"

TEAM_SEL=""; ORG="${GITHUB_ORG:-}"; TOPICS=01; DEFAULT_TOPIC=""; ROOT="${WORKSHOP_DIR:-$HOME/workshop}"
OC_VER=2.4.5; CS_VER=4.149.0; OC_HOST=0.0.0.0; OC_PORT=4096; CS_HOST=0.0.0.0; CS_PORT=8080
CS_PW="${CODE_SERVER_PASSWORD:-}"; OC_PW_IN="${WORKSHOP_OC_PASSWORD:-}"; MODE=auto; VMTOOLS=auto; RESTAGE=0; DRY=0; OC_ARCH=""; CS_ARCH=""; EXT_ARCH=""; NO_EXT=0; PUBLIC_HOST=""; SECRETS_FILE=""; SEED_TAG=""
while [ $# -gt 0 ]; do
  case "$1" in
    --team) TEAM_SEL="${2:?}"; shift 2 ;;       --org) ORG="${2:?}"; shift 2 ;;
    --topics) TOPICS="${2:?}"; shift 2 ;;       --default-topic) DEFAULT_TOPIC="${2:?}"; shift 2 ;;
    --workspace-root) ROOT="${2:?}"; shift 2 ;; --opencode-version) OC_VER="${2:?}"; shift 2 ;;
    --v2) OC_VER=2.4.5; shift ;;    --v1) OC_VER=1.18.29; shift ;;                --code-server-version) CS_VER="${2:?}"; shift 2 ;;
    --oc-host) OC_HOST="${2:?}"; shift 2 ;;     --oc-port) OC_PORT="${2:?}"; shift 2 ;;
    --cs-host) CS_HOST="${2:?}"; shift 2 ;;     --cs-port) CS_PORT="${2:?}"; shift 2 ;;
    --code-server-password) CS_PW="${2:?}"; shift 2 ;;
    --service-mode) MODE="${2:?}"; shift 2 ;;   --vm-tools) VMTOOLS="${2:?}"; shift 2 ;;
    --restage) RESTAGE=1; shift ;;              --dry-run) DRY=1; shift ;;
    --opencode-archive) OC_ARCH="${2:?}"; shift 2 ;; --code-server-archive) CS_ARCH="${2:?}"; shift 2 ;;
    --public-host) PUBLIC_HOST="${2:?}"; shift 2 ;; --secrets-file) SECRETS_FILE="${2:?}"; shift 2 ;;
    --seed-tag) SEED_TAG="${2:?}"; shift 2 ;;
    --vscode-extension-archive) EXT_ARCH="${2:?}"; shift 2 ;; --no-vscode-extension) NO_EXT=1; shift ;;
    --oc-password) OC_PW_IN="${2:?}"; shift 2 ;;
    -h|--help) sed -n '2,40p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1 (see --help)" >&2; exit 2 ;;
  esac
done
case "$MODE" in auto|systemd-user|systemd-system|process|none) ;; *) echo "bad --service-mode" >&2; exit 2 ;; esac
case "$VMTOOLS" in auto|yes|no) ;; *) echo "bad --vm-tools" >&2; exit 2 ;; esac
[[ "$OC_PORT$CS_PORT" =~ ^[0-9]+$ ]] || { echo "ports must be numbers" >&2; exit 2; }

say()  { echo; echo "######## $*"; }
note() { echo "  $*"; }
do_() { if [ "$DRY" = 1 ]; then echo "  [dry-run] $*"; else "$@"; fi; }

if [ -z "$TEAM_SEL" ]; then
  hn="$(hostname -s 2>/dev/null | tr '[:upper:]' '[:lower:]' || true)"
  if [[ "$hn" =~ grp-?([0-9]{2}) ]]; then TEAM_SEL="grp${BASH_REMATCH[1]}"; else TEAM_SEL="${TEAM:-grp01}"; fi
fi
[[ "$TEAM_SEL" =~ ^grp[0-9]{2}$ ]] || { echo "--team must look like grp01 (got '$TEAM_SEL')" >&2; exit 2; }
ORG="${ORG:-workshop-org}"
case "$OC_VER" in 1.*) OC_FLAVOR=v1 ;; 2.*) OC_FLAVOR=v2 ;; *) echo "bad OpenCode version $OC_VER" >&2; exit 2 ;; esac

# ---- topic resolution ------------------------------------------------------------------------------------------------
tk() { sed -n "s/^$2=//p" "$1/TOPIC.txt" 2>/dev/null | head -1; }
resolve_topic() {   # echoes the topic dir for a number/slug/dir name
  local d b
  for d in "$repo"/topics/*/; do
    d="${d%/}"; b="$(basename "$d")"
    if [ "$1" = "$b" ] || [ "$1" = "$(tk "$d" slug)" ] || [ "$1" = "${b%%-*}" ] || [ "$1" = "$((10#${b%%-*}))" ]; then echo "$d"; return 0; fi
  done; return 1
}
topic_list=()
case "$TOPICS" in
  none) ;;
  all) for d in "$repo"/topics/*/; do topic_list+=("$(basename "${d%/}")"); done ;;
  *) IFS=, read -ra _t <<<"$TOPICS"; for t in "${_t[@]}"; do d="$(resolve_topic "$t")" || { echo "Unknown topic '$t'" >&2; exit 2; }; topic_list+=("$(basename "$d")"); done ;;
esac
primary_dir="$ROOT"
if [ "${#topic_list[@]}" -gt 0 ]; then
  pt="${DEFAULT_TOPIC:-${topic_list[0]}}"; pd="$(resolve_topic "$pt")" || { echo "Unknown --default-topic '$pt'" >&2; exit 2; }
  primary_dir="$ROOT/$TEAM_SEL-$(tk "$pd" slug)"
fi

# ---- endpoint settings (merge: flags/env/secrets-file > existing file > placeholder) ----------------------------------------
getv() { [ -f "$1" ] || return 0; sed -n "s/^$2='\\(.*\\)'\$/\\1/p" "$1" 2>/dev/null | head -1 || true; }
ENVF="$CONF/endpoint.env"; SVCF="$CONF/service.env"; SEEDF="$CONF/seed.conf"
hash_conf() { { cat "$SEEDF" "$ENVF" "$SVCF" 2>/dev/null || true; } | sha256sum | cut -d' ' -f1; }
conf_before="$(hash_conf)"   # settings as they were before this run, to decide later whether the services must restart
sf_get() { [ -n "$SECRETS_FILE" ] && [ -f "$SECRETS_FILE" ] && sed -E -n "s/^[[:space:]]*(export[[:space:]]+)?$1=['\"]?([^'\"]*)['\"]?[[:space:]]*\$/\\2/p" "$SECRETS_FILE" | head -1 || true; }
pick() {   # pick KEY PLACEHOLDER -> value
  local k="$1" v="${!1:-}"
  [ -n "$v" ] || v="$(sf_get "$k")"
  [ -n "$v" ] || v="$(getv "$ENVF" "$k")"
  [ -n "$v" ] || v="$2"
  case "$v" in *"'"*|*$'\n'*) echo "$k contains a quote or newline, which is not supported." >&2; exit 2 ;; esac
  printf '%s' "$v"
}
NAI_BASE_URL="$(pick NAI_BASE_URL https://CHANGE_ME_ENDPOINT_HOST/api/v1)"
NAI_API_KEY="$(pick NAI_API_KEY CHANGE_ME_API_KEY)"
NAI_MODEL="$(pick NAI_MODEL CHANGE_ME_MODEL)"
placeholders=()
for k in NAI_BASE_URL NAI_API_KEY NAI_MODEL; do case "${!k}" in *CHANGE_ME*) placeholders+=("$k") ;; esac; done
rand() { head -c 32 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 24; }
# OpenCode web password. 2.x always needs one: WORKSHOP_OC_PASSWORD / --oc-password, else the one already in service.env, else generated.
# 1.x has none unless you set one explicitly.
OC_PW="$OC_PW_IN"
if [ -n "$OC_PW" ]; then
  case "$OC_PW" in *"'"*|*[[:space:]]*) echo "The OpenCode password must not contain spaces, quotes or newlines." >&2; exit 2 ;; esac
  [ "${#OC_PW}" -ge 8 ] || { echo "The OpenCode password must be at least 8 characters." >&2; exit 2; }
fi
[ -n "$OC_PW" ] || OC_PW="$(getv "$SVCF" OPENCODE_PASSWORD)"
[ -n "$OC_PW" ] || OC_PW="$(getv "$SVCF" OPENCODE_SERVER_PASSWORD)"
if [ "$OC_FLAVOR" = v2 ] && [ -z "$OC_PW" ]; then OC_PW="$(rand)"; fi
[ -n "$CS_PW" ] || CS_PW="$(getv "$SVCF" CODE_SERVER_PASSWORD)"

if [ "$OC_FLAVOR" = v2 ]; then oc_login="password, user 'opencode'"; elif [ -n "$OC_PW" ]; then oc_login=password; else oc_login=none; fi
say "Plan"
note "team: $TEAM_SEL    org: $ORG    workspace root: $ROOT"
note "topics to stage: ${topic_list[*]:-none}    OpenCode opens in: $primary_dir"
note "OpenCode $OC_VER ($OC_FLAVOR) on $OC_HOST:$OC_PORT (web login: $oc_login)    code-server $CS_VER on $CS_HOST:$CS_PORT (auth: $([ -n "$CS_PW" ] && echo password || echo none))"
note "endpoint settings: $([ "${#placeholders[@]}" -eq 0 ] && echo "all provided" || echo "PLACEHOLDERS for ${placeholders[*]}")  (file: $ENVF, mode 0600; values are never printed)"
[ "$DRY" = 1 ] && note "DRY RUN: nothing will be changed."

# ---- 1. base tools -------------------------------------------------------------------------------------------------------------
say "1/7 base tools"
miss=0; for c in git curl tar sha256sum python3; do if command -v "$c" >/dev/null 2>&1; then note "ok       $c"; else note "MISSING  $c"; miss=1; fi; done
[ "$miss" = 0 ] || { echo "Install the missing tools (for example: sudo apt install git curl tar coreutils python3) and re-run." >&2; exit 1; }
python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' || { echo "python3 >= 3.10 is required." >&2; exit 1; }
if python3 -c 'import yaml' 2>/dev/null; then note "ok       PyYAML"
elif [ "$DRY" = 1 ]; then note "[dry-run] would install PyYAML (pip --user, or apt/dnf python3-yaml via sudo -n)"
elif python3 -m pip install --user --quiet pyyaml 2>/dev/null && python3 -c 'import yaml' 2>/dev/null; then note "installed PyYAML (user)"
elif command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null && { sudo -n apt-get install -y python3-yaml >/dev/null 2>&1 || sudo -n dnf install -y python3-pyyaml >/dev/null 2>&1; }; then note "installed python3-yaml (system)"
else echo "PyYAML is required to stage topics: run  sudo apt install python3-yaml  (or python3 -m pip install --user pyyaml)" >&2; exit 1; fi

# ---- 2. endpoint settings -----------------------------------------------------------------------------------------------------------
say "2/7 endpoint settings (0600, outside the repo)"
write_secret() {   # write_secret FILE 'content-producing function'
  local f="$1" tmp; tmp="$(mktemp "$CONF/.tmp.XXXXXX")"; chmod 600 "$tmp"; "$2" > "$tmp"; mv -f "$tmp" "$f"; chmod 600 "$f"
}
emit_endpoint() { printf "NAI_BASE_URL='%s'\nNAI_API_KEY='%s'\nNAI_MODEL='%s'\n" "$NAI_BASE_URL" "$NAI_API_KEY" "$NAI_MODEL"; }
emit_service() {
  if [ "$OC_FLAVOR" = v2 ]; then printf "OPENCODE_PASSWORD='%s'\n" "$OC_PW"; else printf "OPENCODE_SERVER_PASSWORD='%s'\n" "$OC_PW"; fi
  printf "CODE_SERVER_PASSWORD='%s'\n" "$CS_PW"
}
if [ "$DRY" = 1 ]; then note "[dry-run] would write $ENVF and $SVCF (0600) in $CONF (0700)"
else
  mkdir -p "$CONF"; chmod 700 "$CONF"
  write_secret "$ENVF" emit_endpoint; write_secret "$SVCF" emit_service
  note "wrote $ENVF and $SVCF (mode $(stat -c %a "$ENVF"), values hidden)"
fi
if [ "${#placeholders[@]}" -gt 0 ]; then
  note "!! Placeholders written for: ${placeholders[*]}"
  note "   Set the real values later with:  vm-seed/seed-vm.sh --secrets-file FILE   (or re-run with NAI_BASE_URL / NAI_API_KEY / NAI_MODEL in the environment)"
  note "   or edit $ENVF (keep mode 0600), then: vm-seed/services.sh restart"
  note "   If NAI_MODEL was a placeholder when topics were staged, re-run with --restage after setting it."
fi
snippet_begin="# >>> workshop endpoint (managed by vm-seed/seed-vm.sh) >>>"
if [ -f "$HOME/.bashrc" ] && grep -qF "$snippet_begin" "$HOME/.bashrc"; then note "your .bashrc already loads the endpoint settings"
elif [ "$DRY" = 1 ]; then note "[dry-run] would add a guarded block to ~/.bashrc (loads endpoint.env, adds ~/.local/bin to PATH)"
else
  # shellcheck disable=SC2016
  { echo; echo "$snippet_begin"
    echo '[ -f "$HOME/.config/workshop/endpoint.env" ] && { set -a; . "$HOME/.config/workshop/endpoint.env"; set +a; }'
    echo 'case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac'
    echo "# <<< workshop endpoint <<<"; } >> "$HOME/.bashrc"
  note "added a guarded block to ~/.bashrc (terminals in OpenCode/code-server get NAI_* and PATH)"
fi

# ---- 3. OpenCode + code-server -------------------------------------------------------------------------------------------------------------
say "3/7 OpenCode $OC_VER and code-server $CS_VER + OpenCode VS Code extension (pinned, SHA-256 verified)"
oc_args=(--version "$OC_VER"); cs_args=(--version "$CS_VER")
[ "$DRY" = 1 ] && { oc_args+=(--dry-run); cs_args+=(--dry-run); }
[ -n "$OC_ARCH" ] && oc_args+=(--archive "$OC_ARCH"); [ -n "$CS_ARCH" ] && cs_args+=(--archive "$CS_ARCH")
[ -n "$EXT_ARCH" ] && cs_args+=(--extension-archive "$EXT_ARCH"); [ "$NO_EXT" = 1 ] && cs_args+=(--no-extension)
"$here/install-opencode.sh" "${oc_args[@]}" </dev/null | sed 's/^/  /'
"$here/install-code-server.sh" "${cs_args[@]}" </dev/null | sed 's/^/  /'
export PATH="$HOME/.local/bin:$HOME/.opencode/bin:$PATH"

# ---- 4. scanners -----------------------------------------------------------------------------------------------------------------------------------
say "4/7 scanners + offline caches (optional, needs root)"
can_root=0; if [ "$(id -u)" = 0 ]; then can_root=1; elif command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then can_root=2; fi
tools="$repo/agents/tools/install-vm-tools.sh"
if [ "$VMTOOLS" = no ]; then note "skipped (--vm-tools no): agents will report scans as SKIPPED"
elif [ "$VMTOOLS" = auto ] && [ "$can_root" = 0 ]; then note "skipped: no root and no non-interactive sudo. Later, as an admin:  sudo $tools   (agents report scans as SKIPPED until then)"
elif [ "$DRY" = 1 ]; then note "[dry-run] would run: $([ "$can_root" = 2 ] && echo 'sudo -n ')$tools"
else
  if [ "$can_root" = 1 ]; then rc=0; "$tools" </dev/null || rc=$?; elif [ "$can_root" = 2 ]; then rc=0; sudo -n "$tools" </dev/null || rc=$?; else rc=1; echo "  --vm-tools yes needs root or passwordless sudo"; fi
  if [ "$rc" != 0 ]; then
    [ "$VMTOOLS" = yes ] && { echo "scanner install failed (exit $rc)" >&2; exit 1; }
    note "WARNING: scanner install failed (exit $rc); continuing. Agents will report scans as SKIPPED. Retry: sudo $tools"
  fi
fi

# ---- 5. global OpenCode config ---------------------------------------------------------------------------------------------------------------------
say "5/7 OpenCode provider config (references env vars; contains no key)"
gdir="$HOME/.config/opencode"
if [ "$OC_FLAVOR" = v1 ]; then gfile="$gdir/opencode.json"; gsrc="$repo/topics/01-day56/compat/opencode-v1/opencode.json"
else gfile="$gdir/opencode.jsonc"; gsrc="$repo/topics/01-day56/opencode.jsonc"; fi
render_global() { sed -e "s|__NAI_MODEL__|$NAI_MODEL|g" -e "s|__GRP__|$TEAM_SEL|g" "$gsrc"; }
want_sha="$(render_global | sha256sum | cut -d' ' -f1)"; prev_sha="$(getv "$SEEDF" GLOBAL_CONFIG_SHA 2>/dev/null || true)"
cur_sha=""; [ -f "$gfile" ] && cur_sha="$(sha256sum "$gfile" | cut -d' ' -f1)"
if [ -f "$gfile" ] && [ "$cur_sha" != "$want_sha" ] && [ "$cur_sha" != "$prev_sha" ]; then
  note "$gfile exists and was not written by this script: left alone."
elif [ "$cur_sha" = "$want_sha" ]; then note "$gfile is up to date"
elif [ "$DRY" = 1 ]; then note "[dry-run] would write $gfile"
else mkdir -p "$gdir"; render_global > "$gfile"; chmod 600 "$gfile"; note "wrote $gfile (mode 600)"; fi
# Switching an already seeded VM from 1.x to 2.x: drop the old V1 global config only if this script wrote it.
if [ "$OC_FLAVOR" = v2 ] && [ "$DRY" = 0 ] && [ -f "$gdir/opencode.json" ] && [ -n "$prev_sha" ] && [ "$(sha256sum "$gdir/opencode.json" | cut -d' ' -f1)" = "$prev_sha" ]; then
  rm -f "$gdir/opencode.json"; note "removed the old V1 global config $gdir/opencode.json (written by an earlier seed)"
fi

# ---- 6. stage workspaces ------------------------------------------------------------------------------------------------------------------------------
say "6/7 topic workspaces under $ROOT"
if [ "${#topic_list[@]}" -eq 0 ]; then note "none requested (--topics none)"; fi
for t in "${topic_list[@]}"; do
  td="$repo/topics/$t"; slug="$(tk "$td" slug)"; dest="$ROOT/$TEAM_SEL-$slug"
  if [ -e "$dest" ] && [ "$RESTAGE" = 1 ]; then
    bak="$dest.bak-$(date +%Y%m%d-%H%M%S)"; do_ mv "$dest" "$bak"; note "moved existing $dest aside to $bak"
  fi
  sargs=(--topic "$t" --team "$TEAM_SEL" --org "$ORG" --model "$NAI_MODEL" --dest-root "$ROOT" --yes --format "$OC_FLAVOR")
  [ -z "$SEED_TAG" ] || sargs+=(--seed-tag "$SEED_TAG")
  [ "$DRY" = 1 ] && sargs+=(--dry-run)
  echo "  -- $t -> $dest"
  "$repo/start.sh" "${sargs[@]}" </dev/null 2>&1 | grep -vE '^(Next:|  (cd|export|opencode) |$)' | sed 's/^/     /' || true
done

# ---- 7. services -----------------------------------------------------------------------------------------------------------------------------------------------
say "7/7 services (OpenCode web, code-server)"
if [ "$MODE" = auto ]; then
  if command -v systemctl >/dev/null 2>&1 && systemctl --user show-environment >/dev/null 2>&1; then MODE=systemd-user; else MODE=process; fi
fi
note "service mode: $MODE"
rec_mode="$MODE"; if [ "$MODE" = none ]; then rec_mode="$(getv "$SEEDF" SERVICE_MODE)"; rec_mode="${rec_mode:-process}"; fi
emit_seed() {
  printf "SEED_VERSION='1'\nTEAM='%s'\nORG='%s'\nOC_VERSION='%s'\nOC_FLAVOR='%s'\nOC_HOST='%s'\nOC_PORT='%s'\n" "$TEAM_SEL" "$ORG" "$OC_VER" "$OC_FLAVOR" "$OC_HOST" "$OC_PORT"
  printf "CS_VERSION='%s'\nCS_HOST='%s'\nCS_PORT='%s'\nWORKSPACE_ROOT='%s'\nPRIMARY_DIR='%s'\nREPO_DIR='%s'\nSERVICE_MODE='%s'\nGLOBAL_CONFIG_SHA='%s'\nVSCODE_EXTENSION='%s'\n" "$CS_VER" "$CS_HOST" "$CS_PORT" "$ROOT" "$primary_dir" "$repo" "$rec_mode" "$want_sha" "$((1-NO_EXT))"
}
if [ "$DRY" = 1 ]; then
  note "[dry-run] would write $SEEDF, install $MODE units, start both services"
elif [ "$MODE" = none ]; then
  { write_secret "$SEEDF" emit_seed; }; chmod 644 "$SEEDF"; note "services not managed (--service-mode none); run vm-seed/run-opencode.sh and run-code-server.sh yourself"
else
  write_secret "$SEEDF" emit_seed; chmod 644 "$SEEDF"; before="$conf_before"; after="$(hash_conf)"
  case "$MODE" in systemd-user) loginctl enable-linger "$(id -un)" 2>/dev/null || note "NOTE: could not enable linger; services stop at logout. As admin: sudo loginctl enable-linger $(id -un)" ;; esac
  "$here/services.sh" install | sed 's/^/  /'
  if [ "$before" != "$after" ] && "$here/services.sh" status >/dev/null 2>&1; then "$here/services.sh" restart | sed 's/^/  /'; else "$here/services.sh" start | sed 's/^/  /'; fi
  sleep 3
fi

# ---- summary ---------------------------------------------------------------------------------------------------------------------------------------------------------
host="$PUBLIC_HOST"; [ -n "$host" ] || host="$(hostname -I 2>/dev/null | awk '{print $1}')"; [ -n "$host" ] || host="$(hostname -f 2>/dev/null || hostname)"
say "Done"
echo "  OpenCode (web):   http://$host:$OC_PORT/"
if [ "$OC_FLAVOR" = v2 ]; then
  echo "    Sign-in:        user 'opencode' + the team password (OpenCode 2.x always asks for one)."
  echo "    Show password:  $here/services.sh password"
  echo "    One-click link: $here/services.sh link"
elif [ -n "$OC_PW" ]; then echo "    Sign-in:        HTTP Basic auth, user 'opencode'; password: $here/services.sh password"
fi
echo "  VS Code (web):    http://$host:$CS_PORT/"
echo "  Workspace:        $primary_dir"
echo "  Services:         $MODE   (manage: vm-seed/services.sh status|restart|stop)"
echo "  Verify:           vm-seed/verify-vm.sh   (add --endpoint to test the inference endpoint)"
[ "${#placeholders[@]}" -eq 0 ] || echo "  !! endpoint settings still placeholders for: ${placeholders[*]} (see section 2 above)"
echo "  code-server is unauthenticated by design: use only on an isolated lab network."
