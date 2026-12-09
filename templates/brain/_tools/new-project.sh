#!/usr/bin/env bash
# new-project.sh <folder-name> "<one-line description>" [project-path]
# Creates projects/<name>/ from the template (never overwrites) and adds a line to the top MEMORY.md.
set -eu
[ -f "$HOME/.brainrc" ] && . "$HOME/.brainrc"
BRAIN="${BRAIN:-$HOME/brain}"
NAME="${1:?usage: new-project.sh <folder-name> \"<description>\" [path]}"; DESC="${2:-TODO: describe}"
case "$NAME" in *[!A-Za-z0-9._-]*|.*) echo "Invalid project name '$NAME' (use letters, digits, . _ -)" >&2; exit 1;; esac
PPATH="${3:-$(pwd)}"; PPATH="${PPATH/#"$HOME"/"~"}"; DATE=$(date +%F)
REPO=$( [ -d "${3:-$(pwd)}" ] && git -C "${3:-$(pwd)}" remote get-url origin 2>/dev/null || echo "none yet")
REPO=$(printf '%s' "$REPO" | sed -E 's#://[^/@]+@#://#')   # strip credentials embedded in remote URLs
esc() { printf '%s' "$1" | sed -e 's/[\\&|]/\\&/g'; }
DIR="$BRAIN/projects/$NAME"; mkdir -p "$DIR"
for f in "$BRAIN/_tools/project-template/"*.md; do
  out="$DIR/$(basename "$f")"; [ -e "$out" ] && continue
  sed -e "s|{{NAME}}|$(esc "$NAME")|g" -e "s|{{DESC}}|$(esc "$DESC")|g" -e "s|{{PATH}}|$(esc "$PPATH")|g" \
      -e "s|{{REPO}}|$(esc "$REPO")|g" -e "s|{{DATE}}|$DATE|g" "$f" > "$out"
done
grep -qF "(projects/$NAME/MEMORY.md)" "$BRAIN/MEMORY.md" || echo "- [$NAME](projects/$NAME/MEMORY.md) — $DESC" >> "$BRAIN/MEMORY.md"
echo "Project folder ready: $DIR"
