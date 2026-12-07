#!/usr/bin/env bash
# Facilitator readiness check for a seeded team VM. Read-only; never prints secret values.
#   vm-seed/verify-vm.sh [--endpoint]     --endpoint also calls GET $NAI_BASE_URL/models once (network + key check) and, for Claude Code,
#                                         sends one tiny POST <gateway>/v1/messages (the Nutanix guide's curl test) and one `claude -p` call
# Exit 0 = ready for attendees, 1 = at least one FAIL. WARN lines do not fail the check.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(dirname "$here")"
CONF="${WORKSHOP_CONFIG_DIR:-$HOME/.config/workshop}"
TEST_ENDPOINT=0; [ "${1:-}" = "--endpoint" ] && TEST_ENDPOINT=1
fail=0
ok()   { printf '  %-5s %s\n' "ok" "$1"; }
bad()  { printf '  %-5s %s\n' "FAIL" "$1"; fail=1; }
wrn()  { printf '  %-5s %s\n' "WARN" "$1"; }
getv() { sed -n "s/^$2='\\(.*\\)'\$/\\1/p" "$1" 2>/dev/null | head -1; }
ocpw() { local v; v="$(getv "$CONF/service.env" OPENCODE_PASSWORD)"; [ -n "$v" ] || v="$(getv "$CONF/service.env" OPENCODE_SERVER_PASSWORD)"; printf '%s' "$v"; }

echo "== seed settings"
if [ ! -f "$CONF/seed.conf" ]; then bad "$CONF/seed.conf missing: this VM has not been seeded (run vm-seed/seed-vm.sh)"; echo; echo "RESULT: NOT READY"; exit 1; fi
# shellcheck source=/dev/null
. "$CONF/seed.conf"
ok "seeded: team $TEAM, OpenCode $OC_VERSION ($OC_FLAVOR), code-server $CS_VERSION, service mode $SERVICE_MODE"
for f in endpoint.env service.env; do
  if [ -f "$CONF/$f" ]; then
    perm="$(stat -c %a "$CONF/$f")"; if [ "$perm" = 600 ]; then ok "$f exists, mode 600"; else bad "$f mode is $perm (must be 600)"; fi
  else bad "$f missing"; fi
done
for k in NAI_BASE_URL NAI_API_KEY NAI_MODEL; do
  v="$(getv "$CONF/endpoint.env" "$k")"
  if [ -z "$v" ] || [[ "$v" == *CHANGE_ME* ]]; then bad "$k is not set (still a placeholder)"; else ok "$k is set"; fi
done
case "$(stat -c %a "$HOME/.config/opencode/opencode."json* 2>/dev/null | head -1)" in 600|"") ;; *) wrn "global OpenCode config is not mode 600" ;; esac
if git -C "$repo" ls-files --error-unmatch ".env" >/dev/null 2>&1 || git -C "$repo" ls-files | grep -E '(^|/)(endpoint|service)\.env$' >/dev/null; then bad "a secrets file is tracked by git in $repo"; else ok "no secrets file tracked in the repo"; fi

echo "== binaries"
export PATH="$HOME/.local/bin:$HOME/.opencode/bin:$PATH"
v="$(opencode --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)"
if [ "$v" = "$OC_VERSION" ]; then ok "opencode $v"; else bad "opencode reports '${v:-nothing}', expected $OC_VERSION"; fi
cfg="$(mktemp -d)"; csv="$(XDG_CONFIG_HOME="$cfg" code-server --version 2>&1 | grep -oE '^[0-9]+\.[0-9]+\.[0-9]+' | head -1)"; rm -rf "$cfg"
if [ "$csv" = "$CS_VERSION" ]; then ok "code-server $csv"; else bad "code-server reports '${csv:-nothing}', expected $CS_VERSION"; fi

echo "== services and ports"
if "$here/services.sh" status >/tmp/.vm-status.$$ 2>&1; then while read -r l; do ok "$l"; done < /tmp/.vm-status.$$; else while read -r l; do bad "$l"; done < /tmp/.vm-status.$$; fi
rm -f /tmp/.vm-status.$$
listening() { if command -v ss >/dev/null 2>&1; then ss -ltn 2>/dev/null | awk '{print $4}' | grep -E "[:.]$1\$" >/dev/null; else (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null; fi; }
http_code() {   # OpenCode 2.x requires HTTP Basic auth (user "opencode"); pass it via a config on stdin so it never shows in ps
  if [ "$OC_FLAVOR" = v2 ] && [ "${1#http://127.0.0.1:"$OC_PORT"}" != "$1" ]; then
    printf 'user = "opencode:%s"\n' "$(ocpw)" | curl -s -o /dev/null -w '%{http_code}' --max-time 5 -K - "$1" 2>/dev/null || true
  else curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$1" 2>/dev/null || true; fi
}
for _ in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15; do listening "$OC_PORT" && listening "$CS_PORT" && break; sleep 1; done   # just after a restart
if listening "$OC_PORT"; then ok "port $OC_PORT is listening (OpenCode)"; else bad "nothing listening on $OC_PORT (OpenCode)"; fi
if listening "$CS_PORT"; then ok "port $CS_PORT is listening (code-server)"; else bad "nothing listening on $CS_PORT (code-server)"; fi
if [ "$OC_FLAVOR" = v1 ]; then
  body="$(curl -s --max-time 5 "http://127.0.0.1:$OC_PORT/global/health" 2>/dev/null || true)"
  if grep '"healthy":true' <<<"$body" >/dev/null; then ok "OpenCode /global/health -> healthy"; else bad "OpenCode /global/health did not report healthy"; fi
else
  # OpenCode 2.x: /api/info is the health/version endpoint (it needs the Basic-auth password; /global/health does not exist in 2.x).
  c="$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "http://127.0.0.1:$OC_PORT/api/info" 2>/dev/null || true)"
  if [ "$c" = 401 ]; then ok "OpenCode 2.x API enforces Basic auth (401 without the password; there is no no-auth mode in 2.x)"; else bad "OpenCode 2.x /api/info without credentials -> ${c:-none} (expected 401)"; fi
  info="$(printf 'user = "opencode:%s"\n' "$(ocpw)" | curl -s --max-time 5 -K - "http://127.0.0.1:$OC_PORT/api/info" 2>/dev/null || true)"
  if grep -q "\"version\":\"$OC_VERSION\"" <<<"$info"; then ok "OpenCode 2.x /api/info with the service.env password -> healthy, version $OC_VERSION"; else bad "OpenCode 2.x /api/info with the service.env password did not report version $OC_VERSION"; fi
fi
c="$(http_code "http://127.0.0.1:$OC_PORT/")"; if [ "$c" = 200 ]; then ok "OpenCode web UI / -> 200"; else bad "OpenCode web UI / -> ${c:-none}"; fi
c="$(http_code "http://127.0.0.1:$CS_PORT/healthz")"; if [ "$c" = 200 ]; then ok "code-server /healthz -> 200"; else bad "code-server /healthz -> $c"; fi

echo "== OpenCode config loads (workspace: $PRIMARY_DIR)"
if [ -d "$PRIMARY_DIR" ]; then
  # shellcheck source=/dev/null
  if [ "$OC_FLAVOR" = v2 ]; then
    # 2.x: ask the running server which providers it loaded (the web UI uses exactly this, before anyone signs in)
    # the provider list is empty for the first second after a (re)start while the config loads, so retry briefly
    out=""; rc=0
    for _ in 1 2 3 4 5 6 7 8 9 10; do
      out="$(printf 'user = "opencode:%s"\n' "$(ocpw)" | curl -s --max-time 10 -K - "http://127.0.0.1:$OC_PORT/api/provider" 2>/dev/null || true)"
      grep -q '"nai"' <<<"$out" && break; sleep 1
    done
    [ -n "$out" ] || rc=1
  else
    out="$(cd "$PRIMARY_DIR" && ( set -a; . "$CONF/endpoint.env"; set +a; timeout 60 opencode debug config 2>&1 ) )"; rc=$?
  fi
  if [ "$rc" = 0 ] && grep -q '"nai"' <<<"$out"; then ok "OpenCode loaded the provider 'nai'"; else bad "OpenCode config check failed or provider 'nai' missing (exit $rc)"; fi
  if grep -q 'CHANGE_ME' <<<"$out"; then wrn "config resolves to placeholder endpoint values"; fi
else bad "workspace $PRIMARY_DIR does not exist"; fi

echo "== staged workspaces under $WORKSPACE_ROOT"
n=0
for m in "$WORKSPACE_ROOT"/*/.workshop-staged; do
  [ -f "$m" ] || continue; n=$((n+1)); d="$(dirname "$m")"
  if git -C "$d" rev-parse --git-dir >/dev/null 2>&1; then ok "$(basename "$d") ($(grep '^topic=' "$m" | cut -d= -f2), git repo)"; else bad "$(basename "$d") is not a git repo"; fi
done
[ "$n" -gt 0 ] || bad "no staged workspaces found"

if [ "$TEST_ENDPOINT" = 1 ]; then
  echo "== inference endpoint"
  u="$(getv "$CONF/endpoint.env" NAI_BASE_URL)"; k="$(getv "$CONF/endpoint.env" NAI_API_KEY)"
  if [[ -z "$u" || "$u$k" == *CHANGE_ME* ]]; then bad "endpoint settings are placeholders; skipping"
  else
    curl_tls=(); [ "$(getv "$CONF/endpoint.env" NAI_INSECURE_TLS)" = 1 ] && curl_tls=(-k)
    code="$(curl -sS "${curl_tls[@]}" -o /dev/null -w '%{http_code}' --max-time 10 -H "Authorization: Bearer $k" "${u%/}/models" 2>/dev/null || true)"
    case "${code:-000}" in 200) ok "GET /models -> 200" ;; 000|000000) bad "endpoint unreachable (network/DNS/TLS)" ;; 401|403) bad "endpoint reachable but rejected the key (HTTP $code)" ;; *) wrn "endpoint answered HTTP $code" ;; esac
  fi
fi

echo "== code-server extensions and settings (OpenCode instead of Copilot)"
if [ "${VSCODE_EXTENSION:-1}" = 0 ]; then wrn "skipped: this VM was seeded with --no-vscode-extension"; else
cs_data="${CODE_SERVER_DATA_DIR:-$HOME/.local/share/code-server}"
cfg="$(mktemp -d)"; exts="$(XDG_CONFIG_HOME="$cfg" code-server --user-data-dir "$cs_data" --list-extensions --show-versions 2>/dev/null || true)"; rm -rf "$cfg"
if grep -q '^sst-dev\.opencode@' <<<"$exts"; then ok "VS Code extension installed: $(grep '^sst-dev\.opencode@' <<<"$exts" | head -1)"; else bad "VS Code extension sst-dev.opencode is not installed (re-run vm-seed/install-code-server.sh)"; fi
if grep -qi 'copilot' <<<"$exts"; then bad "a Copilot extension is installed: $(grep -i copilot <<<"$exts" | tr '\n' ' ')"; else ok "no Copilot extension installed"; fi
if python3 - "$cs_data/User/settings.json" <<'PY' 2>/dev/null
import json, sys
d = json.load(open(sys.argv[1]))
sys.exit(0 if d.get("chat.disableAIFeatures") is True and d.get("github.copilot.enable") == {"*": False} else 1)
PY
then ok "user settings: chat.disableAIFeatures=true, github.copilot.enable off"; else bad "code-server user settings do not turn Copilot/Chat off ($cs_data/User/settings.json)"; fi
fi

echo "== Claude Code (CLI + VS Code extension, native Messages API at the Nutanix gateway)"
if [ "${CLAUDE_CODE:-1}" = 0 ]; then wrn "skipped: this VM was seeded with --no-claude"; else
want_cc="$(sed -n 's/^VERSION=\([0-9.]*\);.*/\1/p' "$here/install-claude.sh" | head -1)"
ccv="$(claude --version 2>/dev/null | grep -oE '^[0-9]+\.[0-9]+\.[0-9]+' | head -1)"
if [ "$ccv" = "$want_cc" ]; then ok "claude $ccv"; else bad "claude reports '${ccv:-nothing}', expected $want_cc (run vm-seed/install-claude.sh)"; fi
cc_set="$HOME/.claude/settings.json"
if [ -f "$cc_set" ]; then
  perm="$(stat -c %a "$cc_set")"; if [ "$perm" = 600 ]; then ok "$cc_set exists, mode 600"; else bad "$cc_set mode is $perm (must be 600)"; fi
  # prints only OK or a reason; never the token
  chk="$(python3 - "$cc_set" "$HOME/.claude.json" <<'PY' 2>&1
import json, sys
try:
    d = json.load(open(sys.argv[1])); e = d.get("env", {}); mo = d.get("modelOverrides", {})
    root = e.get("ANTHROPIC_BASE_URL", ""); tok = e.get("ANTHROPIC_AUTH_TOKEN", "")
    if not root or "CHANGE_ME" in root: print("ANTHROPIC_BASE_URL is not set (placeholder)")
    elif not tok or "CHANGE_ME" in tok: print("ANTHROPIC_AUTH_TOKEN is not set (placeholder)")
    elif not mo or any((not v) or "CHANGE_ME" in v for v in mo.values()): print("modelOverrides missing or placeholder (NAI_CLAUDE_MODEL / NAI_MODEL)")
    elif e.get("DISABLE_AUTOUPDATER") != "1" or e.get("DISABLE_TELEMETRY") != "1": print("telemetry/auto-update switches are not set")
    elif not str(e.get("CLAUDE_CODE_MAX_OUTPUT_TOKENS", "")).isdigit() or int(e["CLAUDE_CODE_MAX_OUTPUT_TOKENS"]) < 1: print("CLAUDE_CODE_MAX_OUTPUT_TOKENS is not set (the default output request does not fit a 131072-token model)")
    elif not str(e.get("CLAUDE_CODE_MAX_CONTEXT_TOKENS", "")).isdigit() or int(e["CLAUDE_CODE_MAX_CONTEXT_TOKENS"]) < 1: print("CLAUDE_CODE_MAX_CONTEXT_TOKENS is not set")
    else:
        endpoint = d.get("model", "")
        picker = d.get("modelPicker") or {}
        opts = picker.get("options") if isinstance(picker, dict) else None
        picked = bool(endpoint) and "CHANGE_ME" not in endpoint and isinstance(picker, dict) and picker.get("replaceBuiltInOptions") is True and any(isinstance(o, dict) and o.get("model") == endpoint for o in (opts or []))
        try: ob = json.load(open(sys.argv[2])).get("hasCompletedOnboarding") is True
        except Exception: ob = False
        if not ob: print("~/.claude.json does not have hasCompletedOnboarding=true (a first-run screen would appear)")
        elif not picked: print("model picker is not the unified endpoint name (the status line would show a built-in Claude model)")
        else: print("OK")
except Exception as ex:
    print("cannot read settings: %s" % type(ex).__name__)
PY
)"
  if [ "$chk" = OK ]; then ok "Claude settings: gateway URL, token, endpoint-name picker and output cap set; telemetry and auto-update off; onboarding skipped"; else bad "Claude settings: $chk (run vm-seed/configure-endpoint.sh)"; fi
else bad "$cc_set missing (run vm-seed/configure-endpoint.sh)"; fi
cs_data="${CODE_SERVER_DATA_DIR:-$HOME/.local/share/code-server}"
cfg="$(mktemp -d)"; exts="$(XDG_CONFIG_HOME="$cfg" code-server --user-data-dir "$cs_data" --list-extensions --show-versions 2>/dev/null || true)"; rm -rf "$cfg"
if grep -qi '^anthropic\.claude-code@' <<<"$exts"; then ok "VS Code extension installed: $(grep -i '^anthropic\.claude-code@' <<<"$exts" | head -1)"; else bad "VS Code extension Anthropic.claude-code is not installed (run vm-seed/install-claude.sh)"; fi
if python3 - "$cs_data/User/settings.json" <<'PY' 2>/dev/null
import json, sys
d = json.load(open(sys.argv[1]))
sys.exit(0 if d.get("claudeCode.useTerminal") is True else 1)
PY
then ok "editor button opens claude in a terminal"; else bad "claudeCode.useTerminal is not set ($cs_data/User/settings.json; run vm-seed/install-claude.sh)"; fi
if [ "$TEST_ENDPOINT" = 1 ]; then
  # The Nutanix guide's smoke test: POST <gateway>/v1/messages with a Bearer token and the unified endpoint name as the model.
  # The curl config goes in on stdin so the token never shows in ps; only the HTTP status (and the gateway's short error text) is printed.
  tmpb="$(mktemp)"
  code="$(python3 - "$cc_set" <<'PY' 2>/dev/null | curl -sS -K - -o "$tmpb" -w '%{http_code}' --max-time 60 2>/dev/null || true
import json, sys
d = json.load(open(sys.argv[1])); e = d["env"]; m = sorted(d["modelOverrides"].values())[0]
print('url = "%s/v1/messages"' % e["ANTHROPIC_BASE_URL"].rstrip("/"))
print('header = "Authorization: Bearer %s"' % e["ANTHROPIC_AUTH_TOKEN"])
print('header = "anthropic-version: 2023-06-01"')
print('header = "content-type: application/json"')
if e.get("NODE_TLS_REJECT_UNAUTHORIZED") == "0": print("insecure")
print('data = ' + json.dumps(json.dumps({"model": m, "max_tokens": 64, "messages": [{"role": "user", "content": "Say ok"}]})))
PY
)"
  case "${code:-000}" in
    200) if grep -q '"content"' "$tmpb"; then ok "Messages API: POST <gateway>/v1/messages -> 200 with a message"; else wrn "Messages API answered 200 but without message content"; fi ;;
    000|000000) bad "Messages API unreachable (network/DNS/TLS) at the Claude gateway URL" ;;
    401|403) bad "Messages API rejected the request (HTTP $code): the bearer token is wrong, or the endpoint name (NAI_CLAUDE_MODEL) is not a unified endpoint that key is attached to (the guide: 'failed to validate API Key against multi-endpoint types')" ;;
    404) bad "Messages API HTTP 404: wrong gateway URL (expect https://<NAI host>/enterpriseai/gateway) or no Messages-type unified endpoint named like NAI_CLAUDE_MODEL" ;;
    400) bad "Messages API HTTP 400: check the endpoint name (NAI_CLAUDE_MODEL) is a unified endpoint of task type Messages; if the gateway rejects beta features, add CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1 to env in ~/.claude/settings.json" ;;
    *) wrn "Messages API answered HTTP $code" ;;
  esac
  [ "${code:-000}" = 200 ] || python3 - "$tmpb" <<'PY' 2>/dev/null | sed 's/^/        gateway said: /' || true
import json, sys
try: print(str(json.load(open(sys.argv[1])).get("error", {}).get("message", ""))[:160])
except Exception: pass
PY
  rm -f "$tmpb"
  ans="$(cd "$HOME" && timeout 60 claude -p "Reply with the single word PONG." 2>/dev/null | head -c 200 || true)"
  if [ -n "$ans" ]; then ok "claude -p works end to end (reply: $(tr -d '\n' <<<"$ans" | cut -c1-40))"; else bad "claude -p returned nothing (see the Messages API result above)"; fi
fi
fi

echo "== scanners (optional)"
"$repo/agents/tools/check-vm-tools.sh" 2>&1 | grep -E 'MISSING|DIFFERENT' | sed 's/^/  WARN  /' || true
echo
if [ "$fail" = 0 ]; then echo "RESULT: READY"; else echo "RESULT: NOT READY - fix the FAIL lines"; fi
exit "$fail"
