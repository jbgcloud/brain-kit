#!/usr/bin/env bash
# install.sh <domain> [timezone] [gs://bucket/n8n] — runs ON a fresh Debian/Ubuntu server (copied there by n8n-gcp.sh).
# Adds 2 GB swap (a 1 GB VM runs out of memory otherwise), installs Docker, starts n8n + Caddy (HTTPS),
# and with a bucket schedules a daily backup at 03:00. Safe to re-run: keeps existing data and .env.
set -eu
DOMAIN="${1:?usage: install.sh <domain> [timezone] [gs://bucket/n8n]}"; TZV="${2:-UTC}"; BUCKET="${3:-}"
cd "$(dirname "$0")"
if ! swapon --show | grep -q /swapfile; then
  sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile >/dev/null && sudo swapon /swapfile
  grep -q '^/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab >/dev/null
  echo "✔ 2 GB swap added"
fi
command -v sqlite3 >/dev/null || { sudo apt-get install -y -qq sqlite3 >/dev/null; echo "✔ sqlite3 installed (used by backup.sh)"; }
command -v docker >/dev/null || { curl -fsSL https://get.docker.com | sudo sh >/dev/null; echo "✔ Docker installed"; }
[ -f .env ] || printf 'N8N_HOST=%s\nTZ=%s\n' "$DOMAIN" "$TZV" > .env
chmod +x backup.sh
sudo docker compose up -d
echo "✔ n8n starting at https://$DOMAIN (the HTTPS certificate is issued on the first visit; the domain must already point to this server)"
if [ -n "$BUCKET" ]; then
  line="0 3 * * * $PWD/backup.sh $BUCKET >> $PWD/backup.log 2>&1"
  ( crontab -l 2>/dev/null | grep -v "$PWD/backup.sh"; echo "$line" ) | crontab -
  echo "✔ daily backup 03:00 → $BUCKET (log: $PWD/backup.log)"
fi
