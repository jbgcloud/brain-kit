#!/usr/bin/env bash
# init-brain.sh — create ~/brain from templates, or add missing pieces to an existing brain. Never overwrites.
set -eu
KIT="$(cd "$(dirname "$0")/.." && pwd)"
[ -f "$HOME/.brainrc" ] && . "$HOME/.brainrc"
BRAIN="${BRAIN:-$HOME/brain}"
new=0; [ -d "$BRAIN" ] || new=1
mkdir -p "$BRAIN/global" "$BRAIN/projects" "$BRAIN/_tools/project-template"
added=$( { cp -rnv "$KIT/templates/brain/." "$BRAIN/"; cp -nv "$KIT/templates/project/"*.md "$BRAIN/_tools/project-template/"; } 2>/dev/null | grep -vc skipped || true)
cp "$KIT/templates/BRAIN_RULES.md" "$BRAIN/_tools/BRAIN_RULES.md"   # rules file is kit-owned; always refresh
chmod +x "$BRAIN/_tools/"*.sh 2>/dev/null || true
# Upgrade: give existing project folders a HANDOFF.md / PROBLEMS.md if they lack them
for d in "$BRAIN"/projects/*/; do
  [ -d "$d" ] || continue; n=$(basename "$d")
  for f in HANDOFF.md PROBLEMS.md; do
    [ -e "$d/$f" ] || { sed -e "s|{{NAME}}|$n|g" -e "s|{{DATE}}|$(date +%F)|g" "$KIT/templates/project/$f" > "$d/$f"; added=$((added+1)); }
  done
done
grep -qF "global/PROBLEMS.md" "$BRAIN/MEMORY.md" || echo "- [Global problems log](global/PROBLEMS.md) — machine/tool problems already solved (search before debugging)" >> "$BRAIN/MEMORY.md"
cd "$BRAIN"
[ -d .git ] || { git init -q -b main; echo "git repo initialised"; }
git add -A && { git diff --cached --quiet || git commit -q -m "brain: setup/upgrade from brain-kit $(date +%F)"; }
[ $new = 1 ] && echo "Created brain at $BRAIN" || echo "Upgraded existing brain at $BRAIN"
echo "$added file(s) added; nothing existing was overwritten (except _tools/BRAIN_RULES.md)."
