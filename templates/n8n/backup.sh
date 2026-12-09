#!/usr/bin/env bash
# backup.sh <gs://bucket/path> — runs ON the n8n server (cron, daily). Copies n8n's database AND its config file
# (which holds the encryption key: without it the saved credentials in a restored database cannot be decrypted)
# to Cloud Storage, after merging the WAL file and checking integrity. Log: ~/n8n/backup.log
set -u
DEST="${1:?usage: backup.sh gs://<bucket>/n8n}"
exec 9>/tmp/n8n-backup.lock; flock -n 9 || { echo "$(date '+%F %T') SKIP: previous backup still running"; exit 0; }
cd "$(dirname "$0")"
C=$(sudo docker compose ps -q n8n); [ -n "$C" ] || { echo "$(date '+%F %T') FAIL: n8n container not running"; exit 1; }
TS=$(date +%Y%m%d_%H%M%S); TMP=$(mktemp -d)
# n8n's SQLite runs in WAL mode: recent changes live in database.sqlite-wal, so copy it too and merge it into the copy
for f in database.sqlite database.sqlite-wal database.sqlite-shm; do sudo docker cp "$C:/home/node/.n8n/$f" "$TMP/$f" 2>/dev/null; done
sudo docker cp "$C:/home/node/.n8n/config" "$TMP/config" && sudo chown -R "$(id -u)" "$TMP" \
  && sqlite3 "$TMP/database.sqlite" "PRAGMA wal_checkpoint(TRUNCATE);" >/dev/null \
  && [ "$(sqlite3 "$TMP/database.sqlite" 'PRAGMA integrity_check;')" = ok ] \
  && rm -f "$TMP/database.sqlite-wal" "$TMP/database.sqlite-shm" \
  && tar -czf "$TMP/n8n-backup-$TS.tgz" -C "$TMP" database.sqlite config \
  && gcloud storage cp "$TMP/n8n-backup-$TS.tgz" "$DEST/" --quiet \
  && echo "$(date '+%F %T') OK: $DEST/n8n-backup-$TS.tgz ($(du -h "$TMP/n8n-backup-$TS.tgz" | cut -f1))" \
  || echo "$(date '+%F %T') FAIL: backup did not upload (check: gcloud auth list; VM needs the storage-rw scope)"
rm -rf "$TMP"
