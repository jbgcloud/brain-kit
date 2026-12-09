#!/usr/bin/env bash
# gcs-bucket.sh gs://<bucket> [region]  — private, versioned backup bucket; old versions expire after 90 days.
set -eu
BK="${1:?usage: gcs-bucket.sh gs://<bucket> [region]}"; REGION="${2:-us-central1}"
if gcloud storage buckets describe "$BK" >/dev/null 2>&1; then echo "Bucket exists: $BK (not changed)"; exit 0; fi
gcloud storage buckets create "$BK" --location="$REGION" --default-storage-class=STANDARD \
  --uniform-bucket-level-access --public-access-prevention
gcloud storage buckets update "$BK" --versioning
LC="${TMPDIR:-/tmp}/brain-lc.json"
cat > "$LC" <<'J'
{"rule":[{"action":{"type":"Delete"},"condition":{"daysSinceNoncurrentTime":90}},
         {"action":{"type":"Delete"},"condition":{"numNewerVersions":10,"isLive":false}}]}
J
LCW=$LC; command -v cygpath >/dev/null && LCW=$(cygpath -m "$LC")
gcloud storage buckets update "$BK" --lifecycle-file="$LCW"; rm -f "$LC"
echo "Created $BK ($REGION, private, versioned, 90-day version expiry). Put GCS_BUCKET=\"$BK/brain\" in ~/.brainrc"
