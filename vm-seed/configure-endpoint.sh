#!/usr/bin/env bash
# Set or update the lab inference endpoint on an already-seeded (or about-to-be-seeded) VM, without
# restaging workspaces. Safe to re-run. Values are never printed.
#
#   vm-seed/configure-endpoint.sh
#   vm-seed/services.sh endpoint     (the same command)
#
# Then OpenCode is restarted so the new URL and key take effect immediately (skip with --no-restart).
#
# Where each value comes from (first match wins, per key):
#   --base-url URL / --api-key KEY / --model NAME     (or env NAI_BASE_URL, NAI_API_KEY, NAI_MODEL)
#   --secrets-file FILE   KEY=VALUE lines (mode 0600 recommended)
#   the values already in ~/.config/workshop/endpoint.env
#   on a TTY, a prompt (the API key is hidden) for any value still missing
#
# The three values are required for a working deploy. With --allow-placeholders (used by seed-vm.sh)
# a missing value is written as CHANGE_ME_* and a loud warning is printed instead of failing or prompting.
#
# OpenCode web password (optional here): --oc-password PW or env WORKSHOP_OC_PASSWORD updates service.env.
# Otherwise the existing password is kept; if there is none and this is OpenCode 2.x, the lab default
# `opencode` is written. A re-run with no password flag never resets a password that is already set.
#
# Claude Code (CLI + VS Code extension) talks to the SAME Nutanix gateway natively, with no translator in between
# (guide: https://www.nutanix.dev/2026/11/05/configure-anthropic-claude-code-to-use-nutanix-agent-gateway/). This script
# also rewrites ~/.claude/settings.json (env + modelOverrides, mode 0600) and ~/.claude.json (skip onboarding):
#   gateway root   --claude-base-url URL / env NAI_ANTHROPIC_BASE_URL; default: derived from NAI_BASE_URL as
#                  <scheme>://<host>/enterpriseai/gateway (Claude Code adds /v1/messages itself)
#   endpoint name  --claude-model NAME / env NAI_CLAUDE_MODEL; default: NAI_MODEL. It must be a unified endpoint of
#                  task type Messages. Optional per-tier names: NAI_CLAUDE_OPUS_MODEL / _SONNET_MODEL / _HAIKU_MODEL
#   bearer token   --claude-api-key KEY / env NAI_CLAUDE_API_KEY; default: NAI_API_KEY
#   --claude-reset forget stored NAI_ANTHROPIC_BASE_URL / NAI_CLAUDE_* overrides (back to the defaults)
#   --no-claude    leave the Claude Code settings alone
#   --insecure-tls / NAI_INSECURE_TLS=1   the gateway certificate is self-signed or the name does not
#                  match the host. Writes NODE_TLS_REJECT_UNAUTHORIZED=0 into endpoint.env (OpenCode) and
#                  into ~/.claude/settings.json. Omit it when the VM already trusts the certificate.
#   NAI_MAX_OUTPUT_TOKENS (default 8192) and NAI_CONTEXT_TOKENS (default 131072) cap Claude Code so a
#                  request does not ask for more output than the lab model's context window.
#   The Claude picker is set to the unified endpoint name (NAI_CLAUDE_MODEL, else NAI_MODEL) so the
#   status line shows that name. modelOverrides still map the built-in Claude ids onto it.
#
# Other options: --dry-run   --no-restart   --no-bashrc
#                --allow-placeholders   (seed-vm.sh passes this; do not use it for a live rotate)
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
CONF="${WORKSHOP_CONFIG_DIR:-$HOME/.config/workshop}"
ENVF="$CONF/endpoint.env"; SVCF="$CONF/service.env"; SEEDF="$CONF/seed.conf"
# seed.conf records what the last seed chose; an explicit OC_FLAVOR / CLAUDE_CODE in the environment (seed-vm.sh sets them) wins over it
OC_FLAVOR_ENV="${OC_FLAVOR:-}"; CLAUDE_CODE_ENV="${CLAUDE_CODE:-}"
# shellcheck source=/dev/null
[ -f "$SEEDF" ] && . "$SEEDF"
OC_FLAVOR="${OC_FLAVOR_ENV:-${OC_FLAVOR:-v2}}"
CLAUDE_CODE="${CLAUDE_CODE_ENV:-${CLAUDE_CODE:-1}}"

URL_IN=""; KEY_IN=""; MODEL_IN=""; OC_PW_IN="${WORKSHOP_OC_PASSWORD:-}"
SECRETS_FILE=""; DRY=0; RESTART=1; BASHRC=1; PLACEHOLDERS=0
CL_URL_IN=""; CL_MODEL_IN=""; CL_KEY_IN=""; CL_RESET=0; INSECURE_IN=""
while [ $# -gt 0 ]; do
  case "$1" in
    --base-url|--url) URL_IN="${2:?}"; shift 2 ;;
    --api-key|--key) KEY_IN="${2:?}"; shift 2 ;;
    --model) MODEL_IN="${2:?}"; shift 2 ;;
    --oc-password) OC_PW_IN="${2:?}"; shift 2 ;;
    --claude-base-url) CL_URL_IN="${2:?}"; shift 2 ;;
    --claude-model) CL_MODEL_IN="${2:?}"; shift 2 ;;
    --claude-api-key) CL_KEY_IN="${2:?}"; shift 2 ;;
    --claude-reset) CL_RESET=1; shift ;;
    --insecure-tls) INSECURE_IN=1; shift ;;
    --no-claude) CLAUDE_CODE=0; shift ;;
    --secrets-file) SECRETS_FILE="${2:?}"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    --no-restart) RESTART=0; shift ;;
    --no-bashrc) BASHRC=0; shift ;;
    --allow-placeholders) PLACEHOLDERS=1; shift ;;
    -h|--help) sed -n '2,42p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1 (see --help)" >&2; exit 2 ;;
  esac
done

say() { echo "  $*"; }
getv() { [ -f "$1" ] || return 0; sed -n "s/^$2='\\(.*\\)'\$/\\1/p" "$1" 2>/dev/null | head -1 || true; }
sf_get() { [ -n "$SECRETS_FILE" ] && [ -f "$SECRETS_FILE" ] && sed -E -n "s/^[[:space:]]*(export[[:space:]]+)?$1=['\"]?([^'\"]*)['\"]?[[:space:]]*\$/\\2/p" "$SECRETS_FILE" | head -1 || true; }
check_value() {
  case "$1" in *"'"*|*$'\n'*) echo "$2 contains a quote or newline, which is not supported." >&2; exit 2 ;; esac
}
# pick_val FLAG_OR_OVERRIDE KEY PLACEHOLDER -> value
pick_val() {
  local v="$1" k="$2" ph="$3"
  [ -n "$v" ] || v="${!k:-}"
  [ -n "$v" ] || v="$(sf_get "$k")"
  [ -n "$v" ] || v="$(getv "$ENVF" "$k")"
  if [ -z "$v" ] || [[ "$v" == *CHANGE_ME* ]]; then
    if [ "$PLACEHOLDERS" = 0 ] && [ -t 0 ]; then
      if [ "$k" = NAI_API_KEY ]; then
        IFS= read -r -s -p "  $k (hidden): " v; echo >&2
      else
        IFS= read -r -p "  $k: " v
      fi
    fi
  fi
  if [ -z "$v" ] || [[ "$v" == *CHANGE_ME* ]]; then
    if [ "$PLACEHOLDERS" = 1 ]; then v="$ph"
    else echo "Missing $k. Pass --base-url / --api-key / --model (or NAI_* env / --secrets-file), or run this on a terminal to be prompted." >&2; exit 2; fi
  fi
  check_value "$v" "$k"
  printf '%s' "$v"
}

NAI_BASE_URL="$(pick_val "$URL_IN" NAI_BASE_URL https://CHANGE_ME_ENDPOINT_HOST/enterpriseai/gateway/v1)"
NAI_API_KEY="$(pick_val "$KEY_IN" NAI_API_KEY CHANGE_ME_API_KEY)"
NAI_MODEL="$(pick_val "$MODEL_IN" NAI_MODEL CHANGE_ME_MODEL)"
placeholders=()
for k in NAI_BASE_URL NAI_API_KEY NAI_MODEL; do case "${!k}" in *CHANGE_ME*) placeholders+=("$k") ;; esac; done

# Claude Code values: all optional (empty = use the default described in the header). Never prompted for.
# opt_val FLAG KEY -> value ; precedence: flag > env > secrets file > endpoint.env (unless --claude-reset)
opt_val() {
  local v="$1" k="$2"
  [ -n "$v" ] || v="${!k:-}"
  [ -n "$v" ] || v="$(sf_get "$k")"
  [ -n "$v" ] || { [ "$CL_RESET" = 1 ] || v="$(getv "$ENVF" "$k")"; }
  check_value "$v" "$k"
  printf '%s' "$v"
}
NAI_ANTHROPIC_BASE_URL="$(opt_val "$CL_URL_IN" NAI_ANTHROPIC_BASE_URL)"
NAI_CLAUDE_MODEL="$(opt_val "$CL_MODEL_IN" NAI_CLAUDE_MODEL)"
NAI_CLAUDE_API_KEY="$(opt_val "$CL_KEY_IN" NAI_CLAUDE_API_KEY)"
NAI_CLAUDE_OPUS_MODEL="$(opt_val "" NAI_CLAUDE_OPUS_MODEL)"
NAI_CLAUDE_SONNET_MODEL="$(opt_val "" NAI_CLAUDE_SONNET_MODEL)"
NAI_CLAUDE_HAIKU_MODEL="$(opt_val "" NAI_CLAUDE_HAIKU_MODEL)"
# Gateway root = what Claude Code gets as ANTHROPIC_BASE_URL; it appends /v1/messages. Strip a pasted /v1 or /v1/messages.
gateway_root() {
  local u="${1%/}" origin path
  u="${u%/messages}"; u="${u%/v1}"
  if [[ "$u" =~ ^(https?://[^/]+)(/.*)?$ ]]; then origin="${BASH_REMATCH[1]}"; path="${BASH_REMATCH[2]:-}"; else printf '%s' "$u"; return; fi
  case "$path" in
    */enterpriseai/gateway*) printf '%s%s/enterpriseai/gateway' "$origin" "${path%%/enterpriseai/gateway*}" ;;
    *) if [ "$2" = derive ]; then printf '%s/enterpriseai/gateway' "$origin"; else printf '%s' "$u"; fi ;;
  esac
}
if [ -n "$NAI_ANTHROPIC_BASE_URL" ]; then CL_ROOT="$(gateway_root "$NAI_ANTHROPIC_BASE_URL" explicit)"; CL_ROOT_SRC=explicit
else CL_ROOT="$(gateway_root "$NAI_BASE_URL" derive)"; CL_ROOT_SRC="derived from NAI_BASE_URL"; fi
CL_MODEL="${NAI_CLAUDE_MODEL:-$NAI_MODEL}"
CL_KEY="${NAI_CLAUDE_API_KEY:-$NAI_API_KEY}"; if [ -n "$NAI_CLAUDE_API_KEY" ]; then CL_KEY_SRC=NAI_CLAUDE_API_KEY; else CL_KEY_SRC=NAI_API_KEY; fi
NAI_INSECURE_TLS="$(opt_val "$INSECURE_IN" NAI_INSECURE_TLS)"
case "$NAI_INSECURE_TLS" in 1|true|yes|TRUE|YES) NAI_INSECURE_TLS=1 ;; *) NAI_INSECURE_TLS=0 ;; esac
NAI_MAX_OUTPUT_TOKENS="$(opt_val "" NAI_MAX_OUTPUT_TOKENS)"; NAI_MAX_OUTPUT_TOKENS="${NAI_MAX_OUTPUT_TOKENS:-8192}"
NAI_CONTEXT_TOKENS="$(opt_val "" NAI_CONTEXT_TOKENS)"; NAI_CONTEXT_TOKENS="${NAI_CONTEXT_TOKENS:-131072}"
case "$NAI_MAX_OUTPUT_TOKENS" in ''|*[!0-9]*) echo "NAI_MAX_OUTPUT_TOKENS must be a positive integer." >&2; exit 2 ;; esac
case "$NAI_CONTEXT_TOKENS" in ''|*[!0-9]*) echo "NAI_CONTEXT_TOKENS must be a positive integer." >&2; exit 2 ;; esac

# Password: explicit override > existing service.env > lab default for 2.x > empty (1.x)
OC_PW="$OC_PW_IN"
if [ -n "$OC_PW" ]; then
  check_value "$OC_PW" "The OpenCode password"
  case "$OC_PW" in *[[:space:]]*) echo "The OpenCode password must not contain spaces." >&2; exit 2 ;; esac
  [ "${#OC_PW}" -ge 8 ] || { echo "The OpenCode password must be at least 8 characters." >&2; exit 2; }
fi
[ -n "$OC_PW" ] || OC_PW="$(getv "$SVCF" OPENCODE_PASSWORD)"
[ -n "$OC_PW" ] || OC_PW="$(getv "$SVCF" OPENCODE_SERVER_PASSWORD)"
if [ -z "$OC_PW" ] && [ "$OC_FLAVOR" = v2 ]; then OC_PW=opencode; fi
CS_PW="${CODE_SERVER_PASSWORD:-}"; [ -n "$CS_PW" ] || CS_PW="$(getv "$SVCF" CODE_SERVER_PASSWORD)"
check_value "$CS_PW" "The code-server password"

write_secret() {
  local f="$1" tmp; tmp="$(mktemp "$CONF/.tmp.XXXXXX")"; chmod 600 "$tmp"; cat > "$tmp"; mv -f "$tmp" "$f"; chmod 600 "$f"
}

if [ "$DRY" = 1 ]; then
  say "[dry-run] would write $ENVF and $SVCF (0600) in $CONF (0700)"
else
  mkdir -p "$CONF"; chmod 700 "$CONF"
  {
    printf "NAI_BASE_URL='%s'\nNAI_API_KEY='%s'\nNAI_MODEL='%s'\n" "$NAI_BASE_URL" "$NAI_API_KEY" "$NAI_MODEL"
    # optional Claude Code overrides: written only when set, so the defaults keep following NAI_BASE_URL / NAI_MODEL / NAI_API_KEY
    for k in NAI_ANTHROPIC_BASE_URL NAI_CLAUDE_MODEL NAI_CLAUDE_API_KEY NAI_CLAUDE_OPUS_MODEL NAI_CLAUDE_SONNET_MODEL NAI_CLAUDE_HAIKU_MODEL; do
      [ -z "${!k}" ] || printf "%s='%s'\n" "$k" "${!k}"
    done
    # OpenCode's server and code-server terminals source this file. The TLS bypass has to be here, not only in the shell that ran the seed.
    if [ "$NAI_INSECURE_TLS" = 1 ]; then printf "NAI_INSECURE_TLS='1'\nNODE_TLS_REJECT_UNAUTHORIZED='0'\n"; fi
    printf "NAI_MAX_OUTPUT_TOKENS='%s'\nNAI_CONTEXT_TOKENS='%s'\n" "$NAI_MAX_OUTPUT_TOKENS" "$NAI_CONTEXT_TOKENS"
  } | write_secret "$ENVF"
  if [ "$OC_FLAVOR" = v2 ]; then
    write_secret "$SVCF" <<EOF
OPENCODE_PASSWORD='$OC_PW'
CODE_SERVER_PASSWORD='$CS_PW'
EOF
  else
    write_secret "$SVCF" <<EOF
OPENCODE_SERVER_PASSWORD='$OC_PW'
CODE_SERVER_PASSWORD='$CS_PW'
EOF
  fi
  say "wrote $ENVF and $SVCF (mode $(stat -c %a "$ENVF"), values hidden)"
fi

# ---- Claude Code: ~/.claude/settings.json (env + modelOverrides) and ~/.claude.json (skip onboarding) ----------------------------------------
if [ "$CLAUDE_CODE" = 0 ]; then
  say "Claude Code settings left alone (--no-claude / seeded without Claude Code)"
else
  say "Claude Code -> $CL_ROOT ($CL_ROOT_SRC), endpoint name '$CL_MODEL', output cap $NAI_MAX_OUTPUT_TOKENS, insecure TLS $([ "$NAI_INSECURE_TLS" = 1 ] && echo on || echo off), bearer token from $CL_KEY_SRC (hidden)"
  case "$CL_ROOT $CL_MODEL" in *CHANGE_ME*) say "!! Claude Code settings contain placeholders until NAI_BASE_URL/NAI_MODEL are set" ;; esac
  if [ "$DRY" = 1 ]; then say "[dry-run] would write ~/.claude/settings.json and ~/.claude.json (0600)"
  else
    CC_ROOT="$CL_ROOT" CC_KEY="$CL_KEY" CC_MODEL="$CL_MODEL" CC_OPUS="${NAI_CLAUDE_OPUS_MODEL:-$CL_MODEL}" CC_SONNET="${NAI_CLAUDE_SONNET_MODEL:-$CL_MODEL}" CC_HAIKU="${NAI_CLAUDE_HAIKU_MODEL:-$CL_MODEL}" \
    CC_INSECURE="$NAI_INSECURE_TLS" CC_MAX_OUT="$NAI_MAX_OUTPUT_TOKENS" CC_MAX_CTX="$NAI_CONTEXT_TOKENS" OC_MODEL="$NAI_MODEL" \
    python3 - <<'PY'
import json, os, sys
home = os.path.expanduser("~")
def load(path):
    if not os.path.exists(path):
        return {}
    try:
        with open(path) as f:
            d = json.load(f)
        if not isinstance(d, dict):
            raise ValueError("not an object")
        return d
    except Exception as e:
        sys.exit("ERROR: %s is not plain JSON (%s); not touching it. Fix or remove it and re-run." % (path, e))
def save(path, d):
    os.makedirs(os.path.dirname(path), mode=0o700, exist_ok=True)
    tmp = path + ".tmp"
    fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "w") as f:
        json.dump(d, f, indent=2); f.write("\n")
    os.chmod(tmp, 0o600)
    os.replace(tmp, path)

# settings.json: same shape as the Nutanix guide (env + modelOverrides), merged into whatever is there already
sp = os.path.join(home, ".claude", "settings.json")
d = load(sp)
env = d.setdefault("env", {})
env.update({
    "ANTHROPIC_BASE_URL": os.environ["CC_ROOT"],          # gateway root; Claude Code appends /v1/messages
    "ANTHROPIC_AUTH_TOKEN": os.environ["CC_KEY"],         # sent as Authorization: Bearer (the gateway ignores x-api-key)
    "DISABLE_TELEMETRY": "1",
    "DISABLE_AUTOUPDATER": "1",                           # the version is pinned by vm-seed/install-claude.sh
    "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1",
    # Claude Code asks for ~128000 output tokens by default. A 131072-token lab model rejects that once the prompt is counted.
    "CLAUDE_CODE_MAX_OUTPUT_TOKENS": os.environ["CC_MAX_OUT"],
    "CLAUDE_CODE_MAX_CONTEXT_TOKENS": os.environ["CC_MAX_CTX"],
})
if os.environ.get("CC_INSECURE") == "1":
    env["NODE_TLS_REJECT_UNAUTHORIZED"] = "0"             # self-signed or name-mismatched lab gateway certificate
else:
    env.pop("NODE_TLS_REJECT_UNAUTHORIZED", None)
env.pop("ANTHROPIC_API_KEY", None)                        # x-api-key would be ignored by the gateway and can shadow the token
d["skipWebFetchPreflight"] = True                         # from the guide: stops the WebFetch tool checking api.anthropic.com on a fenced lab network
model = os.environ["CC_MODEL"]
mo = d.setdefault("modelOverrides", {})
mo.update({
    "claude-opus-5-5": os.environ["CC_OPUS"],             # Claude model ID -> NAI unified endpoint name (task type: Messages)
    "claude-sonnet-5-5": os.environ["CC_SONNET"],
    "claude-haiku-5-5": os.environ["CC_HAIKU"],
})
# Show the unified endpoint name in the header and /model picker. Built-in Opus/Sonnet/Haiku rows stay mapped by modelOverrides.
if "CHANGE_ME" not in model:
    d["model"] = model
    d["modelPicker"] = {
        "replaceBuiltInOptions": True,
        "options": [{
            "model": model,
            "label": model,
            "description": "NAI unified endpoint",
        }],
    }
save(sp, d)

# OpenCode sends modelID from the global provider file, not the live NAI_MODEL env var. Keep that field on the chat endpoint name.
import re
oc = os.path.join(home, ".config", "opencode", "opencode.jsonc")
oc_model = os.environ["OC_MODEL"]
if "CHANGE_ME" not in oc_model and os.path.isfile(oc):
    raw = open(oc).read()
    new, n = re.subn(r'("modelID"\s*:\s*")[^"]*"', lambda m: m.group(1) + oc_model + '"', raw)
    if n and new != raw:
        fd = os.open(oc + ".tmp", os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
        with os.fdopen(fd, "w") as f:
            f.write(new)
        os.replace(oc + ".tmp", oc)
        print("updated modelID in " + oc)

# ~/.claude.json: mark onboarding done so no first-run wizard / login screen appears
cp = os.path.join(home, ".claude.json")
c = load(cp)
c["hasCompletedOnboarding"] = True
save(cp, c)
PY
    say "wrote ~/.claude/settings.json and ~/.claude.json (mode $(stat -c %a "$HOME/.claude/settings.json"), token hidden)"
  fi
fi

if [ "${#placeholders[@]}" -gt 0 ]; then
  say "!! PLACEHOLDERS for: ${placeholders[*]}"
  say "   The three values NAI_BASE_URL, NAI_API_KEY and NAI_MODEL are required for a working deploy."
  say "   Set them with:  vm-seed/configure-endpoint.sh --secrets-file FILE"
  say "   or:  NAI_BASE_URL=... NAI_API_KEY=... NAI_MODEL=... vm-seed/configure-endpoint.sh"
  say "   or run  vm-seed/configure-endpoint.sh  on a terminal (it will prompt; the API key is hidden)."
fi

snippet_begin="# >>> workshop endpoint (managed by vm-seed/seed-vm.sh) >>>"
snippet_end="# <<< workshop endpoint <<<"
# shellcheck disable=SC2016
workshop_snippet() {
  printf '%s\n' \
    "$snippet_begin" \
    '[ -f "$HOME/.config/workshop/endpoint.env" ] && { set -a; . "$HOME/.config/workshop/endpoint.env"; set +a; }' \
    'if [ -f "$HOME/.config/workshop/seed.conf" ]; then GRP="$(sed -n "s/^TEAM='\''\\(.*\\)'\''\$/\\1/p" "$HOME/.config/workshop/seed.conf")"; [ -n "$GRP" ] && export GRP; fi' \
    'case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac' \
    "$snippet_end"
}
if [ "$BASHRC" = 0 ]; then
  :
elif [ "$DRY" = 1 ]; then say "[dry-run] would write the workshop block in ~/.bashrc (endpoint.env, GRP from seed.conf, ~/.local/bin on PATH)"
elif [ -f "$HOME/.bashrc" ] && grep -qF "$snippet_begin" "$HOME/.bashrc"; then
  python3 - "$HOME/.bashrc" "$snippet_begin" "$snippet_end" <<'PY'
import pathlib, sys
path, begin, end = sys.argv[1:]
lines = pathlib.Path(path).read_text().splitlines()
out, skip = [], False
for line in lines:
    if line == begin:
        skip = True
        continue
    if skip and line == end:
        skip = False
        continue
    if not skip:
        out.append(line)
pathlib.Path(path).write_text("\n".join(out).rstrip("\n") + "\n")
PY
  { echo; workshop_snippet; } >> "$HOME/.bashrc"
  say "refreshed the workshop block in ~/.bashrc (terminals get NAI_*, GRP and PATH)"
else
  { echo; workshop_snippet; } >> "$HOME/.bashrc"
  say "added a guarded block to ~/.bashrc (terminals in OpenCode/code-server get NAI_*, GRP and PATH)"
fi

if [ "$RESTART" = 1 ] && [ "$DRY" = 0 ]; then
  if [ -f "$SEEDF" ] && [ -x "$here/services.sh" ]; then
    "$here/services.sh" restart 2>&1 | sed 's/^/  /'
  else
    say "NOTE: this VM does not look seeded yet (no $SEEDF); not restarting services. Run vm-seed/seed-vm.sh, or start them with vm-seed/services.sh start after seeding."
  fi
elif [ "$RESTART" = 1 ] && [ "$DRY" = 1 ]; then
  say "[dry-run] would restart the OpenCode (and code-server) services"
fi
