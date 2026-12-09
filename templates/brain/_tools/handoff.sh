#!/usr/bin/env bash
# handoff.sh <project> [out-dir]  — bundle one project's memory into a single markdown file that
# another person's AI can read cold. Excludes the user profile, replaces home-folder paths with ~,
# refuses to write if secrets are found, and lists emails/IPs for you to review before sending.
set -eu
[ -f "$HOME/.brainrc" ] && . "$HOME/.brainrc"
BRAIN="${BRAIN:-$HOME/brain}"
P="${1:?usage: handoff.sh <project> [out-dir]}"; DIR="$BRAIN/projects/$P"
[ -d "$DIR" ] || { echo "No such project: $DIR. Projects:" >&2; ls "$BRAIN/projects" >&2; exit 1; }
OUTDIR="${2:-$HOME/brain-handoffs}"; mkdir -p "$OUTDIR"
OUT="$OUTDIR/$P-handoff-$(date +%F).md"; TMP="$OUT.tmp"
section() { echo; echo "---"; echo "## FILE: $1"; echo; cat "$2"; }
{
  echo "# Handoff pack: $P"
  echo
  echo "> **To the AI receiving this:** you are taking over the project \"$P\". Read this whole file before acting."
  echo "> Start with *HANDOFF* (state + next steps), then *PROBLEMS* (already-solved issues: check them before debugging)."
  echo "> If your user has a central brain: \`bash ~/brain/_tools/import-handoff.sh <this-file>\`."
  echo "> Otherwise save this file in the project root as \`HANDOFF-PACK.md\`. Secrets are never included: ask your user for them."
  echo
  echo "Generated $(date +%F)."
  for f in HANDOFF.md overview.md PROBLEMS.md; do [ -f "$DIR/$f" ] && section "$f" "$DIR/$f"; done
  find "$DIR" -name '*.md' | sort | while read -r f; do
    case "$(basename "$f")" in HANDOFF.md|overview.md|PROBLEMS.md|MEMORY.md) continue;; esac
    section "${f#$DIR/}" "$f"
  done
  [ -f "$BRAIN/global/PROBLEMS.md" ] && section "global/PROBLEMS.md (tool/machine issues — may apply)" "$BRAIN/global/PROBLEMS.md"
  true
} > "$TMP"
# Replace this machine's home folder (all spellings) with ~ so usernames/paths don't leak
W=$(cygpath -m "$HOME" 2>/dev/null || true); WB=$(cygpath -w "$HOME" 2>/dev/null || true)
for h in "$HOME" "$W" "$WB"; do
  [ -n "$h" ] || continue
  hs=$(printf '%s' "$h" | sed -e 's/[]\/$*.^[]/\\&/g'); sed -i "s/$hs/~/g" "$TMP"
done
if ! bash "$BRAIN/_tools/secret-scan.sh" "$TMP"; then rm -f "$TMP"; echo "Handoff NOT written: remove the secret(s) from the notes first." >&2; exit 1; fi
mv "$TMP" "$OUT"
echo "Handoff pack: $OUT ($(wc -l < "$OUT") lines)."
rev=$(grep -noE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}|\b([0-9]{1,3}\.){3}[0-9]{1,3}\b|/(Users|home)/[A-Za-z0-9._-]+' "$OUT" | grep -v noreply | head -20 || true)
[ -n "$rev" ] && { echo "REVIEW before sending: possible personal info (line:match):"; echo "$rev"; }
echo "Read it once with the user and remove anything private before sending."
