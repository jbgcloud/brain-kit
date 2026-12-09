#!/usr/bin/env bash
# wire-agents.sh [--check] [--force-all]
# Inserts/refreshes the brain rules block in each agent's GLOBAL instruction file, between markers.
# Makes a .bak copy before changing a file; never touches text outside the markers.
set -eu
KIT="$(cd "$(dirname "$0")/.." && pwd)"
RULES="$KIT/templates/BRAIN_RULES.md"
B='<!-- BRAIN:BEGIN (managed by brain-kit; edit templates/BRAIN_RULES.md, then re-run wire-agents.sh) -->'
E='<!-- BRAIN:END -->'
mode=wire; force=0
for a in "$@"; do case $a in --check) mode=check;; --force-all) force=1;; esac; done
PY=""; for c in python python3 py; do command -v $c >/dev/null 2>&1 && $c -c 1 >/dev/null 2>&1 && { PY=$c; break; }; done
upsert() {  # $1 file
  mkdir -p "$(dirname "$1")"; touch "$1"
  nb=$(grep -c 'BRAIN:BEGIN' "$1" || true); ne=$(grep -c 'BRAIN:END' "$1" || true)
  if [ "$nb" != "$ne" ] || [ "$nb" -gt 1 ]; then echo "! $1 has broken/duplicate BRAIN markers ($nb begin, $ne end): fix by hand (skipped)"; return 1; fi
  BAK=""; [ -s "$1" ] && { cp "$1" "$1.bak"; BAK=" (previous copy: $1.bak)"; }
  awk 'index($0,"BRAIN:BEGIN"){skip=1} !skip{buf[++n]=$0} index($0,"BRAIN:END"){skip=0}
       END{while(n>0&&buf[n]=="")n--; for(i=1;i<=n;i++)print buf[i]}' "$1" > "$1.tmp"
  { cat "$1.tmp"; [ -s "$1.tmp" ] && echo; echo "$B"; cat "$RULES"; echo "$E"; } > "$1"; rm -f "$1.tmp"
}
for pair in "claude:$HOME/.claude/CLAUDE.md" "codex:$HOME/.codex/AGENTS.md" "gemini:$HOME/.gemini/GEMINI.md"; do
  agent=${pair%%:*}; file=${pair#*:}; dir=$(dirname "$file")
  if [ $mode = check ]; then
    if [ "$(grep -c BRAIN:BEGIN "$file" 2>/dev/null)" != "$(grep -c BRAIN:END "$file" 2>/dev/null)" ]; then echo "! $agent: broken BRAIN markers in $file (fix by hand)"
    elif grep -q "BRAIN:BEGIN" "$file" 2>/dev/null; then
      cmp -s <(awk 'index($0,"BRAIN:BEGIN"){s=1;next} index($0,"BRAIN:END"){s=0} s' "$file") "$RULES" \
        && echo "✔ $agent wired ($file)" || echo "~ $agent wired but rules are outdated: re-run wire-agents.sh"
    elif [ -d "$dir" ]; then echo "✘ $agent installed but NOT wired ($file)"
    else echo "– $agent not installed ($dir missing)"; fi
    continue
  fi
  if [ -d "$dir" ] || [ $force = 1 ]; then upsert "$file" && echo "wired $agent → $file${BAK}"; else echo "skip $agent (not installed)"; fi
done
# Claude Code: point its auto-memory at the brain
S="$HOME/.claude/settings.json"
[ -d "$HOME/.claude" ] || exit 0
if [ -z "$PY" ]; then echo "! no working python: add \"autoMemoryDirectory\": \"~/brain\" to $S by hand"; exit 0; fi
[ -f "$S" ] || echo '{}' > "$S"
SW=$S; command -v cygpath >/dev/null && SW=$(cygpath -m "$S")
"$PY" - "$SW" "$mode" <<'PY'
import json, sys, shutil
p, mode = sys.argv[1], sys.argv[2]
try: d = json.load(open(p, encoding="utf-8"))
except Exception as e: print(f"! could not parse {p} ({e}); add \"autoMemoryDirectory\": \"~/brain\" by hand"); sys.exit(0)
cur = d.get("autoMemoryDirectory")
if mode == "check": print(("✔" if cur == "~/brain" else "✘") + f" claude autoMemoryDirectory = {cur}"); sys.exit(0)
if cur and cur != "~/brain": print(f"! claude autoMemoryDirectory already = {cur}; left unchanged"); sys.exit(0)
if cur != "~/brain":
    shutil.copy(p, p + ".bak"); d["autoMemoryDirectory"] = "~/brain"
    with open(p, "w", encoding="utf-8") as f: json.dump(d, f, indent=2, ensure_ascii=False); f.write("\n")
    print("set claude autoMemoryDirectory = ~/brain (previous copy: settings.json.bak)")
PY
