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
# Other options: --dry-run   --no-restart   --no-bashrc
#                --allow-placeholders   (seed-vm.sh passes this; do not use it for a live rotate)
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
CONF="${WORKSHOP_CONFIG_DIR:-$HOME/.config/workshop}"
ENVF="$CONF/endpoint.env"; SVCF="$CONF/service.env"; SEEDF="$CONF/seed.conf"
# shellcheck source=/dev/null
[ -f "$SEEDF" ] && . "$SEEDF"
OC_FLAVOR="${OC_FLAVOR:-v2}"

URL_IN=""; KEY_IN=""; MODEL_IN=""; OC_PW_IN="${WORKSHOP_OC_PASSWORD:-}"
SECRETS_FILE=""; DRY=0; RESTART=1; BASHRC=1; PLACEHOLDERS=0
while [ $# -gt 0 ]; do
  case "$1" in
    --base-url|--url) URL_IN="${2:?}"; shift 2 ;;
    --api-key|--key) KEY_IN="${2:?}"; shift 2 ;;
    --model) MODEL_IN="${2:?}"; shift 2 ;;
    --oc-password) OC_PW_IN="${2:?}"; shift 2 ;;
    --secrets-file) SECRETS_FILE="${2:?}"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    --no-restart) RESTART=0; shift ;;
    --no-bashrc) BASHRC=0; shift ;;
    --allow-placeholders) PLACEHOLDERS=1; shift ;;
    -h|--help) sed -n '2,24p' "$0"; exit 0 ;;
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

NAI_BASE_URL="$(pick_val "$URL_IN" NAI_BASE_URL https://CHANGE_ME_ENDPOINT_HOST/api/v1)"
NAI_API_KEY="$(pick_val "$KEY_IN" NAI_API_KEY CHANGE_ME_API_KEY)"
NAI_MODEL="$(pick_val "$MODEL_IN" NAI_MODEL CHANGE_ME_MODEL)"
placeholders=()
for k in NAI_BASE_URL NAI_API_KEY NAI_MODEL; do case "${!k}" in *CHANGE_ME*) placeholders+=("$k") ;; esac; done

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
  write_secret "$ENVF" <<EOF
NAI_BASE_URL='$NAI_BASE_URL'
NAI_API_KEY='$NAI_API_KEY'
NAI_MODEL='$NAI_MODEL'
EOF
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

if [ "${#placeholders[@]}" -gt 0 ]; then
  say "!! PLACEHOLDERS for: ${placeholders[*]}"
  say "   The three values NAI_BASE_URL, NAI_API_KEY and NAI_MODEL are required for a working deploy."
  say "   Set them with:  vm-seed/configure-endpoint.sh --secrets-file FILE"
  say "   or:  NAI_BASE_URL=... NAI_API_KEY=... NAI_MODEL=... vm-seed/configure-endpoint.sh"
  say "   or run  vm-seed/configure-endpoint.sh  on a terminal (it will prompt; the API key is hidden)."
fi

snippet_begin="# >>> workshop endpoint (managed by vm-seed/seed-vm.sh) >>>"
if [ "$BASHRC" = 0 ]; then
  :
elif [ -f "$HOME/.bashrc" ] && grep -qF "$snippet_begin" "$HOME/.bashrc"; then say "your .bashrc already loads the endpoint settings"
elif [ "$DRY" = 1 ]; then say "[dry-run] would add a guarded block to ~/.bashrc (loads endpoint.env, adds ~/.local/bin to PATH)"
else
  # shellcheck disable=SC2016
  { echo; echo "$snippet_begin"
    echo '[ -f "$HOME/.config/workshop/endpoint.env" ] && { set -a; . "$HOME/.config/workshop/endpoint.env"; set +a; }'
    echo 'case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac'
    echo "# <<< workshop endpoint <<<"; } >> "$HOME/.bashrc"
  say "added a guarded block to ~/.bashrc (terminals in OpenCode/code-server get NAI_* and PATH)"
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
