#!/usr/bin/env bash
# prereqs.sh <module...>   modules: all github gcp brain agents backup projects handoff status
# Read-only. Prints ✔/✘ for each prerequisite the chosen modules need, with the install command for this OS.
# Exit code = number of missing REQUIRED items.
mods=" ${*:-all} "; has(){ case "$mods" in *" all "*|*" $1 "*) return 0;; esac; return 1; }
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) os=win;; Darwin) os=mac;; *) os=linux;; esac
# dependencies between modules
# (handoff is not here: a receiver may have no brain; exporting needs one, which doctor.sh shows)
has projects || has backup || has agents && mods="$mods brain "
has brain && mods="$mods github "
inst(){ case $os in win) echo "$1";; mac) echo "$2";; *) echo "$3";; esac; }
miss=0
req(){ # name cmd install-hint why
  if command -v "$2" >/dev/null 2>&1; then echo "✔ $1  ($("$2" --version 2>/dev/null | head -1))"
  else echo "✘ $1 — needed for: $4"; echo "    install: $3"; miss=$((miss+1)); fi; }
opt(){ command -v "$2" >/dev/null 2>&1 && echo "✔ $1" || { echo "– $1 not installed (optional: $4)"; echo "    install: $3"; }; }
echo "OS: $os   modules: $(echo $mods | tr ' ' '\n' | sort -u | tr '\n' ' ')"
echo "== required"
req git git "$(inst 'winget install Git.Git' 'brew install git' 'sudo apt install -y git')" "everything (the brain is a git repo)"
[ $os = win ] && { [ -x "/c/Program Files/Git/bin/bash.exe" ] && echo "✔ Git Bash (C:\\Program Files\\Git\\bin\\bash.exe)" || { echo "✘ Git Bash — needed for: running the .sh scripts"; echo "    install: winget install Git.Git"; miss=$((miss+1)); }; }
has github && req "GitHub CLI" gh "$(inst 'winget install GitHub.cli' 'brew install gh' 'sudo apt install -y gh')" "GitHub login + creating the private brain repo"
has gcp && req "Google Cloud CLI" gcloud "$(inst 'winget install Google.CloudSDK' 'brew install --cask google-cloud-sdk' 'https://cloud.google.com/sdk/docs/install')" "the Cloud Storage backup"
if has agents; then
  pyok=0; for c in python python3 py; do command -v $c >/dev/null 2>&1 && $c -c 1 >/dev/null 2>&1 && pyok=1 && break; done
  [ $pyok = 1 ] && echo "✔ python (edits Claude settings.json)" || { echo "– python missing: Claude's settings.json must then be edited by hand"; echo "    install: $(inst 'winget install Python.Python.3.12' 'brew install python' 'sudo apt install -y python3')"; }
  echo "== agents (connect the ones you use)"
  opt node node "$(inst 'winget install OpenJS.NodeJS.LTS' 'brew install node' 'sudo apt install -y nodejs npm')" "needed to install the agent CLIs below"
  opt "Claude Code" claude "npm install -g @anthropic-ai/claude-code" "Anthropic's agent"
  opt "Codex CLI" codex "npm install -g @openai/codex" "OpenAI's agent"
  opt "Gemini CLI" gemini "npm install -g @google/gemini-cli" "Google's agent"
fi
echo "== accounts (logins happen during the guided steps)"
if has github; then command -v gh >/dev/null && gh auth status >/dev/null 2>&1 && echo "✔ GitHub: logged in" || echo "• GitHub: login needed (a free account at github.com)"; fi
if has gcp; then command -v gcloud >/dev/null && [ -n "$(gcloud config get-value account 2>/dev/null)" ] && echo "✔ Google Cloud: logged in" || echo "• Google Cloud: login needed (Google account + a billing account linked; a notes backup costs about \$0)"; fi
echo "== result: $miss required item(s) missing"
[ $miss -gt 0 ] && echo "Newly installed tools appear only in a NEW terminal: restart the terminal/agent, then re-run this check."
exit $miss
