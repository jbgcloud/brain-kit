#!/usr/bin/env bash
# sync.sh pull  — fetch notes from other machines/agents (run at session start)
# sync.sh push  — secret-scan, commit, pull --rebase, push (run after saving notes)
set -u
[ -f "$HOME/.brainrc" ] && . "$HOME/.brainrc"
BRAIN="${BRAIN:-$HOME/brain}"; LOG="${BRAIN_LOG:-$HOME/brain-backup.log}"
log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" | tee -a "$LOG" >&2; }
cd "$BRAIN" || { log "FAIL: $BRAIN not found"; exit 1; }
git remote get-url origin >/dev/null 2>&1 || { [ "${1:-}" = pull ] && exit 0; }
case "${1:-push}" in
  pull)
    git diff --quiet && git diff --cached --quiet || { git stash -q && stashed=1; }
    git pull -q --rebase origin main 2>>"$LOG" || { git rebase --abort 2>/dev/null; log "WARN: pull failed (offline or conflict) — working from local copy"; }
    [ "${stashed:-0}" = 1 ] && { git stash pop -q || log "WARN: local edits conflict after pull — run 'git -C $BRAIN status'"; }
    exit 0 ;;
  push)
    git add -A
    if ! git diff --cached --quiet; then
      if ! bash "$BRAIN/_tools/secret-scan.sh"; then
        log "FAIL: possible SECRET in brain changes — NOT committed. Inspect: git -C $BRAIN diff --cached"
        git reset -q; exit 1
      fi
      git commit -q -m "brain: ${BRAIN_MSG:-update} $(date '+%Y-%m-%d %H:%M') from $(hostname)" || exit 1
    fi
    git remote get-url origin >/dev/null 2>&1 || exit 0
    git pull -q --rebase origin main 2>>"$LOG" || { git rebase --abort 2>/dev/null; log "FAIL: pull conflict — run 'git -C $BRAIN status'"; exit 1; }
    git push -q origin HEAD:main 2>>"$LOG" || { log "FAIL: git push"; exit 1; }
    exit 0 ;;
  *) echo "usage: sync.sh pull|push" >&2; exit 2 ;;
esac
