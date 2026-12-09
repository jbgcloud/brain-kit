#!/usr/bin/env bash
# schedule-backup.sh [HH:MM] [--force]  — run ~/brain/_tools/backup.sh daily.
set -eu
T="${1:-21:00}"; force=0; [ "${2:-}" = --force ] && force=1
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    if MSYS_NO_PATHCONV=1 schtasks /query /tn "Brain Backup" >/dev/null 2>&1 && [ $force = 0 ]; then
      echo "Task 'Brain Backup' already exists (use --force to replace)"; exit 0; fi
    CMD="$HOME/brain-backup.cmd"; BASH_W=$(cygpath -w "$(command -v bash)")
    printf '@echo off\r\n"%s" -lc "bash ~/brain/_tools/backup.sh"\r\n' "$BASH_W" > "$CMD"
    MSYS_NO_PATHCONV=1 schtasks /create /f /sc daily /st "$T" /tn "Brain Backup" /tr "$(cygpath -w "$CMD")"
    echo "Scheduled 'Brain Backup' daily at $T (runs only while you are logged in; a missed run is skipped, not caught up)." ;;
  *)
    LINE="${T#*:} ${T%%:*} * * * bash -lc 'bash \$HOME/brain/_tools/backup.sh'"   # -l: login PATH so gcloud is found
    if crontab -l 2>/dev/null | grep -q "brain/_tools/backup.sh" && [ $force = 0 ]; then echo "cron entry already exists"; exit 0; fi
    ( crontab -l 2>/dev/null | grep -v "brain/_tools/backup.sh"; echo "$LINE" ) | crontab -
    echo "cron: $LINE" ;;
esac
