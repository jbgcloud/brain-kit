#!/usr/bin/env bash
# doctor.sh — read-only status of the whole setup.
KIT="$(cd "$(dirname "$0")/.." && pwd)"
[ -f "$HOME/.brainrc" ] && . "$HOME/.brainrc"; BRAIN="${BRAIN:-$HOME/brain}"
ok(){ echo "✔ $*"; }; no(){ echo "✘ $*"; }
echo "== tools"; for t in git gh gcloud claude codex gemini; do command -v $t >/dev/null && ok "$t" || no "$t not found"; done
echo "== github"; gh auth status >/dev/null 2>&1 && ok "gh logged in" || no "gh not logged in (run: gh auth login)"
[ -n "$(git config --global user.email)" ] && ok "git identity $(git config --global user.name)" || no "git user.name/email not set"
echo "== gcp"; acct=$(gcloud config get-value account 2>/dev/null); [ -n "$acct" ] && ok "gcloud account set, project $(gcloud config get-value project 2>/dev/null)" || no "gcloud not logged in (optional)"
[ -f "$HOME/.brainrc" ] && ok "~/.brainrc (GCS_BUCKET=${GCS_BUCKET:-off})" || no "~/.brainrc missing"
echo "== brain"
if [ -d "$BRAIN/.git" ]; then
  ok "$BRAIN ($(find "$BRAIN/projects" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ') projects, $(find "$BRAIN/global" "$BRAIN/projects" -name '*.md' | wc -l | tr -d ' ') notes)"
  git -C "$BRAIN" remote get-url origin >/dev/null 2>&1 && ok "remote $(git -C "$BRAIN" remote get-url origin)" || no "no GitHub remote"
  for f in sync.sh backup.sh new-project.sh handoff.sh secret-scan.sh BRAIN_RULES.md; do [ -f "$BRAIN/_tools/$f" ] || no "_tools/$f missing (run init-brain.sh)"; done
  miss=$(for d in "$BRAIN"/projects/*/; do [ -f "$d/HANDOFF.md" ] || echo x; done | wc -l | tr -d ' '); [ "$miss" = 0 ] && ok "all projects have HANDOFF.md" || no "$miss project(s) without HANDOFF.md"
else no "no brain at $BRAIN"; fi
echo "== agents"; bash "$KIT/scripts/wire-agents.sh" --check
echo "== n8n"
if [ -f "$HOME/.credentials/n8n.env" ]; then bash "$KIT/scripts/n8n-connect.sh" --check | grep -v '^=='; else echo "– not set up (optional; ~/.credentials/n8n.env missing)"; fi
echo "== backup"; [ -f "$HOME/brain-backup.log" ] && echo "last: $(tail -1 "$HOME/brain-backup.log")" || no "no backup log yet"
