#!/usr/bin/env bash
# Daily backup: GitHub (history, via sync.sh push) + optional Google Cloud Storage mirror.
# Config: ~/.brainrc (BRAIN, GCS_BUCKET). Log: ~/brain-backup.log
set -u
[ -f "$HOME/.brainrc" ] && . "$HOME/.brainrc"
BRAIN="${BRAIN:-$HOME/brain}"; LOG="${BRAIN_LOG:-$HOME/brain-backup.log}"
log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG"; }
status=0
BRAIN_MSG="auto backup" bash "$BRAIN/_tools/sync.sh" push || status=1
if [ -n "${GCS_BUCKET:-}" ]; then
  # Explicit folders instead of --exclude (gcloud's exclude regex breaks under Git Bash on Windows).
  for d in global projects _tools; do
    [ -d "$BRAIN/$d" ] || continue
    gcloud storage rsync "$BRAIN/$d" "$GCS_BUCKET/$d" --recursive --delete-unmatched-destination-objects -q >/dev/null 2>>"$LOG" || { log "FAIL: gcloud rsync $d"; status=1; }
  done
  for f in MEMORY.md .gitignore .gitattributes; do
    [ -f "$BRAIN/$f" ] && { gcloud storage cp "$BRAIN/$f" "$GCS_BUCKET/$f" -q >/dev/null 2>>"$LOG" || { log "FAIL: gcloud cp $f"; status=1; }; }
  done
fi
notes=$(cd "$BRAIN" && find global projects -name '*.md' 2>/dev/null | wc -l | tr -d ' ')
[ $status -eq 0 ] && log "OK: brain $(git -C "$BRAIN" rev-parse --short HEAD) ($notes notes)${GCS_BUCKET:+ + GCS}"
exit $status
