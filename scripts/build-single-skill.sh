#!/usr/bin/env bash
# build-single-skill.sh [out-file]  — bundle SKILL.md + every kit file into ONE self-contained SKILL.md
# (the "single-file edition"). The receiving agent unpacks it with the awk command in Phase 0.
set -eu
KIT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$KIT/dist/brain-setup/SKILL.md}"; mkdir -p "$(dirname "$OUT")"
cd "$KIT"
FILES=$(git ls-files | grep -vE '^(SKILL\.md|README\.md|\.githooks/|dist/|scripts/build-single-skill\.sh|\.gitignore)')
for f in $FILES; do grep -q '^~~~~' "$f" && { echo "ERROR: $f contains a ~~~~ line (breaks the bundle)" >&2; exit 1; }; done
{
  cat SKILL.md
  echo
  echo "---"
  echo
  echo "## Appendix — embedded kit files (single-file edition)"
  echo
  echo "Unpacked by Phase 0. Each block starts with \`~~~~ file: <path>\` and ends with \`~~~~\`. Do not edit by hand."
  echo
  for f in $FILES; do echo "~~~~ file: $f"; cat "$f"; [ -n "$(tail -c1 "$f")" ] && echo; echo "~~~~"; echo; done
} > "$OUT"
echo "Built $OUT ($(wc -l < "$OUT") lines, $(echo "$FILES" | wc -l | tr -d ' ') embedded files)"
