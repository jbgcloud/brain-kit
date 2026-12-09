#!/usr/bin/env bash
# n8n-connect.sh [--check] — let your AI agents build and run n8n workflows.
#  1. checks the n8n API with the URL + key from ~/.credentials/n8n.env (the key is never copied anywhere else)
#  2. registers the n8n-mcp server (github.com/czlonkowski/n8n-mcp) in Claude Code, Codex and Gemini CLI,
#     through a small launcher (~/.n8n-mcp/run.sh) that reads the key from that file at start-up
#  3. installs the n8n skills (github.com/czlonkowski/n8n-skills) into each agent's skills folder
# Only agents that are installed are touched; config files are backed up (.bak) first. --check changes nothing.
set -u
CHECK=0; [ "${1:-}" = --check ] && CHECK=1
ENVF="$HOME/.credentials/n8n.env"; RUN="$HOME/.n8n-mcp/run.sh"
win=0; case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) win=1;; esac
wpath(){ if [ $win = 1 ]; then cygpath -m "$1"; else echo "$1"; fi; }
ok(){ echo "✔ $*"; }; no(){ echo "✘ $*"; }; did(){ echo "→ $*"; }
if [ $win = 1 ]; then BASHX="C:/Program Files/Git/bin/bash.exe"; else BASHX="$(command -v bash)"; fi
RUNW=$(wpath "$RUN")

echo "== n8n API"
if [ ! -f "$ENVF" ]; then
  no "$ENVF missing. Create it (chmod 600) with:  N8N_API_URL=https://<your-n8n>  and  N8N_API_KEY=<key from n8n Settings → n8n API>"
  exit 1
fi
N8N_API_URL=$(grep -E '^N8N_API_URL=' "$ENVF" | cut -d= -f2- | tr -d '"\r'); N8N_API_URL=${N8N_API_URL%/}
N8N_API_KEY=$(grep -E '^N8N_API_KEY=' "$ENVF" | cut -d= -f2- | tr -d '"\r')
[ -n "$N8N_API_URL" ] || { no "N8N_API_URL missing in $ENVF (add: N8N_API_URL=https://<your-n8n>)"; exit 1; }
[ -n "$N8N_API_KEY" ] || { no "N8N_API_KEY missing in $ENVF"; exit 1; }
code=$(curl -s -o /dev/null -m 15 -w '%{http_code}' -H "X-N8N-API-KEY: $N8N_API_KEY" "$N8N_API_URL/api/v1/workflows?limit=1")
case "$code" in 200) ok "API reachable: $N8N_API_URL";; 401) no "API key rejected (HTTP 401): create a new key in n8n";;
  000) no "n8n not reachable at $N8N_API_URL (server down, wrong URL, or DNS not pointing to it yet)";; *) no "API answered HTTP $code";; esac

echo "== launcher"
if [ -f "$RUN" ]; then ok "$RUN"
elif [ $CHECK = 1 ]; then no "$RUN missing"
else
  mkdir -p "$(dirname "$RUN")"
  cat > "$RUN" <<'L'
#!/usr/bin/env bash
# Starts the n8n-mcp server for AI agents. Reads N8N_API_URL / N8N_API_KEY from ~/.credentials/n8n.env.
set -a; . "$HOME/.credentials/n8n.env"; set +a
export MCP_MODE=stdio LOG_LEVEL=error DISABLE_CONSOLE_OUTPUT=true
exec npx -y n8n-mcp
L
  chmod +x "$RUN"; did "wrote $RUN"
fi

echo "== agents (MCP server \"n8n-mcp\")"
# Claude Code
if command -v claude >/dev/null 2>&1; then
  if claude mcp get n8n-mcp >/dev/null 2>&1; then ok "Claude Code: n8n-mcp registered"
  elif [ $CHECK = 1 ]; then no "Claude Code: n8n-mcp not registered"
  else claude mcp add n8n-mcp -s user -- "$BASHX" "$RUNW" >/dev/null && did "Claude Code: registered n8n-mcp (user scope)"; fi
else echo "– Claude Code not installed"; fi
# Codex
CX="$HOME/.codex/config.toml"
if [ -d "$HOME/.codex" ]; then
  if grep -q '^\[mcp_servers\.n8n-mcp\]' "$CX" 2>/dev/null; then ok "Codex: n8n-mcp in $CX"
  elif [ $CHECK = 1 ]; then no "Codex: n8n-mcp not in $CX"
  else
    [ -f "$CX" ] && cp "$CX" "$CX.bak"
    printf '\n[mcp_servers.n8n-mcp]\ncommand = "%s"\nargs = ["%s"]\nstartup_timeout_sec = 60\n' "$BASHX" "$RUNW" >> "$CX"
    did "Codex: added n8n-mcp to $CX"
  fi
else echo "– Codex not installed"; fi
# Gemini CLI
GS="$HOME/.gemini/settings.json"
if [ -d "$HOME/.gemini" ]; then
  if grep -q '"n8n-mcp"' "$GS" 2>/dev/null; then ok "Gemini CLI: n8n-mcp in $GS"
  elif [ $CHECK = 1 ]; then no "Gemini CLI: n8n-mcp not in $GS"
  else
    PY=""; for c in python python3 py; do command -v $c >/dev/null 2>&1 && $c -c 1 >/dev/null 2>&1 && PY=$c && break; done
    if [ -z "$PY" ]; then no "Gemini CLI: python missing; add n8n-mcp to $GS by hand (command \"$BASHX\", args [\"$RUNW\"])"
    else
      [ -f "$GS" ] && cp "$GS" "$GS.bak"
      $PY - "$(wpath "$GS")" "$BASHX" "$RUNW" <<'P' && did "Gemini CLI: added n8n-mcp to $GS"
import json, os, sys
p, cmd, run = sys.argv[1:4]
d = json.load(open(p, encoding="utf-8")) if os.path.exists(p) and os.path.getsize(p) else {}
d.setdefault("mcpServers", {})["n8n-mcp"] = {"command": cmd, "args": [run], "timeout": 60000}
json.dump(d, open(p, "w", encoding="utf-8"), indent=2)
P
    fi
  fi
else echo "– Gemini CLI not installed"; fi

echo "== n8n skills"
SK="n8n-code-javascript n8n-code-python n8n-expression-syntax n8n-mcp-tools-expert n8n-node-configuration n8n-validation-expert n8n-workflow-patterns"
TMP=""
for d in "$HOME/.claude/skills" "$HOME/.codex/skills" "$HOME/.gemini/skills"; do
  [ -d "$(dirname "$d")" ] || continue
  have=0; for s in $SK; do [ -d "$d/$s" ] && have=$((have+1)); done
  if [ $have = 7 ]; then ok "$d: 7/7 n8n skills"; continue; fi
  if [ $CHECK = 1 ]; then no "$d: $have/7 n8n skills"; continue; fi
  if [ -z "$TMP" ]; then
    TMP=$(mktemp -d)
    git clone -q --depth 1 https://github.com/czlonkowski/n8n-skills "$TMP/n8n-skills" || { no "could not download n8n-skills"; break; }
  fi
  mkdir -p "$d"
  for s in "$TMP"/n8n-skills/skills/*/; do n=$(basename "$s"); [ -d "$d/$n" ] || cp -r "$s" "$d/$n"; done
  did "$d: installed n8n skills"
done
[ -n "$TMP" ] && rm -rf "$TMP"
[ $CHECK = 0 ] && echo "Restart your agents (new terminal) so they load the n8n-mcp server. The first start downloads it with npx (can take a minute)."
exit 0
