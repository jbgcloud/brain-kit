#!/usr/bin/env bash
# import-handoff.sh <handoff-file> [project-name]  — file a received handoff pack into this brain.
set -eu
[ -f "$HOME/.brainrc" ] && . "$HOME/.brainrc"
BRAIN="${BRAIN:-$HOME/brain}"
F="${1:?usage: import-handoff.sh <file> [project]}"; [ -f "$F" ] || { echo "File not found: $F" >&2; exit 1; }
P="${2:-$(head -1 "$F" | sed -n 's/^# Handoff pack: //p')}"; [ -n "$P" ] || { echo "Give the project name as 2nd arg" >&2; exit 1; }
bash "$BRAIN/_tools/new-project.sh" "$P" "Received via handoff $(date +%F)" "(not cloned on this machine yet)" >/dev/null
D="$BRAIN/projects/$P/received-handoff-$(date +%F).md"; cp "$F" "$D"
grep -qF "$(basename "$D")" "$BRAIN/projects/$P/MEMORY.md" || \
  echo "- [Received handoff $(date +%F)]($(basename "$D")) — full pack from previous owner; merge into HANDOFF/PROBLEMS/notes" >> "$BRAIN/projects/$P/MEMORY.md"
echo "Imported into $BRAIN/projects/$P/. Ask your agent to merge it into HANDOFF.md, PROBLEMS.md and notes, then run sync.sh push."
