#!/usr/bin/env bash
# n8n-gcp.sh — self-host n8n on a Google Cloud free-tier e2-micro VM, with HTTPS (Caddy) and backups.
#   n8n-gcp.sh create  <vm> [zone]                                 VM + static IP + firewall; prints the IP
#   n8n-gcp.sh install <vm> <zone> <domain> [timezone] [gs://bucket/n8n]   copy templates/n8n, start n8n
#   n8n-gcp.sh status  <vm> [zone]                                 containers + last backup lines
# Uses the active gcloud project. Free tier: e2-micro in us-central1 / us-west1 / us-east1 with a 30 GB standard disk.
# SSH goes through IAP (--tunnel-through-iap): plain SSH on port 22 often times out.
set -eu
KIT="$(cd "$(dirname "$0")/.." && pwd)"
cmd="${1:-}"; VM="${2:-}"; ZONE="${3:-us-central1-a}"
[ -n "$cmd" ] && [ -n "$VM" ] || { sed -n '2,7p' "$0"; exit 1; }
REGION="${ZONE%-*}"; TAG=n8n-web
ssh_vm(){ gcloud compute ssh "$VM" --zone="$ZONE" --tunnel-through-iap --command="$1"; }
case "$cmd" in
create)
  gcloud services enable compute.googleapis.com iap.googleapis.com
  gcloud compute addresses describe "$VM-ip" --region="$REGION" >/dev/null 2>&1 \
    || gcloud compute addresses create "$VM-ip" --region="$REGION"
  IP=$(gcloud compute addresses describe "$VM-ip" --region="$REGION" --format='value(address)')
  if gcloud compute instances describe "$VM" --zone="$ZONE" >/dev/null 2>&1; then echo "✔ VM $VM already exists"
  else
    gcloud compute instances create "$VM" --zone="$ZONE" --machine-type=e2-micro \
      --image-family=debian-12 --image-project=debian-cloud --boot-disk-size=30GB --boot-disk-type=pd-standard \
      --address="$IP" --tags="$TAG" --scopes=default,storage-rw
  fi
  gcloud compute firewall-rules describe n8n-allow-web >/dev/null 2>&1 \
    || gcloud compute firewall-rules create n8n-allow-web --allow=tcp:80,tcp:443 --target-tags="$TAG" --source-ranges=0.0.0.0/0
  gcloud compute firewall-rules describe n8n-allow-iap-ssh >/dev/null 2>&1 \
    || gcloud compute firewall-rules create n8n-allow-iap-ssh --allow=tcp:22 --target-tags="$TAG" --source-ranges=35.235.240.0/20
  echo "✔ VM $VM ready. Static IP: $IP"
  echo "Next: point your domain (e.g. a free https://duckdns.org subdomain) to $IP, then run:"
  echo "  bash $0 install $VM $ZONE <domain> [timezone] [gs://<bucket>/n8n]";;
install)
  DOMAIN="${4:?domain required}"; TZV="${5:-UTC}"; BUCKET="${6:-}"
  SRC="$KIT/templates/n8n"; command -v cygpath >/dev/null && SRC=$(cygpath -m "$SRC")   # gcloud is a Windows program there
  ssh_vm "mkdir -p ~/n8n"
  gcloud compute scp --zone="$ZONE" --tunnel-through-iap "$SRC/docker-compose.yml" "$SRC/Caddyfile" "$SRC/backup.sh" "$SRC/install.sh" "$VM:~/n8n/"
  ssh_vm "sed -i 's/\r\$//' ~/n8n/*.sh ~/n8n/Caddyfile ~/n8n/docker-compose.yml && bash ~/n8n/install.sh '$DOMAIN' '$TZV' '$BUCKET'"
  echo "Open https://$DOMAIN in your browser and create the owner account (first visit only).";;
status)
  ssh_vm "cd ~/n8n && sudo docker compose ps; free -h | head -2; tail -3 backup.log 2>/dev/null || echo 'no backup log yet'";;
*) sed -n '2,7p' "$0"; exit 1;;
esac
