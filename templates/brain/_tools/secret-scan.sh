#!/usr/bin/env bash
# secret-scan.sh [file]  — exit 1 if staged changes (or the given file) contain something that looks like a secret.
PATTERN='(sk-ant-[A-Za-z0-9_-]{10,}|sk-[A-Za-z0-9]{20,}|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|AIza[0-9A-Za-z_-]{30,}|ya29\.[0-9A-Za-z_-]{20,}|xox[bpa]-[0-9][A-Za-z0-9-]{10,}|eyJ[A-Za-z0-9_-]{30,}\.|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY|[0-9]{8,10}:AA[A-Za-z0-9_-]{30,}|"private_key":|(password|passwd|pwd|secret|api[_-]?key|access[_-]?key|auth[_-]?token|token)["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"']?[A-Za-z0-9_./+=-]{8,})'
if [ -n "${1:-}" ]; then src=$(cat "$1"); else src=$(git diff --cached -U0 | grep '^+'); fi
hits=$(printf '%s' "$src" | grep -ioE "$PATTERN" | sed -E 's/(.{6}).*/\1…/' | sort -u | tr '\n' ' ')
if [ -n "$hits" ]; then echo "secret-scan: possible secret(s): $hits" >&2; exit 1; fi
exit 0
