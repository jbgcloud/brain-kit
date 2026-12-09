#!/usr/bin/env bash
# install-skill.sh — copy this kit into each agent's skills folder so it can be invoked by name.
set -eu
KIT="$(cd "$(dirname "$0")/.." && pwd)"
for d in "$HOME/.claude/skills" "$HOME/.codex/skills" "$HOME/.gemini/skills"; do   # only for agents that are installed
  [ -d "$(dirname "$d")" ] || continue
  mkdir -p "$d/brain-setup"; cp -r "$KIT/." "$d/brain-setup/"; rm -rf "$d/brain-setup/.git"
  echo "installed → $d/brain-setup"
done
# Gemini CLI: custom slash command /brain-setup (works whether or not its skills feature is enabled)
if [ -d "$HOME/.gemini" ]; then
  mkdir -p "$HOME/.gemini/commands"
  KITW="$HOME/.gemini/skills/brain-setup"; command -v cygpath >/dev/null && KITW=$(cygpath -m "$KITW")
  cat > "$HOME/.gemini/commands/brain-setup.toml" <<T
description = "Interactive setup of GitHub + GCP + the central brain, or hand off a project"
prompt = """
Read the file $KITW/SKILL.md completely and follow it step by step, one step at a time, asking before outward actions.
KIT = $KITW. User's extra request (may be empty): {{args}}
"""
T
  echo "installed → ~/.gemini/commands/brain-setup.toml (use /brain-setup in Gemini CLI)"
fi
