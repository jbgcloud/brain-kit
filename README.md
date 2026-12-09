# brain-kit — one memory for every AI agent, terminal and machine

An interactive, step-by-step wizard that any AI coding agent (Claude Code, Codex, Gemini CLI, …) can run to set up:

- **GitHub**: login, git identity, a *private* `brain` repo (history + sync between machines)
- **Google Cloud** (optional): a private, versioned Cloud Storage bucket as an independent backup
- **The brain**: `~/brain`, a folder of markdown notes that every agent reads at session start and writes to as it works.
  Each project gets `overview.md`, `HANDOFF.md` (state + next steps), and `PROBLEMS.md` (errors hit + exact fixes).
- **Handoff packs**: one command bundles a project's memory into a file that another person's AI can pick up cold.

## Quick start (nothing to install first)
Paste this into Claude Code, Codex or Gemini CLI:

> Download https://raw.githubusercontent.com/jbgcloud/brain-kit/main/dist/brain-setup/SKILL.md with curl (exact bytes, not a web-summary tool) to ~/.brain-kit/SKILL.md, then read that file and follow it step by step.

The agent unpacks the scripts, asks what you want to set up, checks prerequisites, guides you, and installs itself as the `brain-setup` skill.

## Which option should I pick?
The wizard starts with a menu. Common goals:

| Goal | Pick |
|---|---|
| First time, set up everything | 1 Everything |
| New laptop / VPS, brain already on GitHub | 2 GitHub, 4 Brain (clone), 5 Connect agents, 6 Daily backup |
| Just installed Codex or Gemini CLI | 5 Connect agents |
| Extra backup copy outside GitHub | 3 Google Cloud backup (+ 6) |
| Give a project to someone else / another AI | 8 Hand off (export) |
| Someone sent you a handoff file | 8 Hand off (receive) |
| Automations your agents can build and run (cloud, self-hosted on Google Cloud, or local) | 9 n8n automation |
| Something's off, or an agent forgets things | 10 Just check my setup |

Not sure? Reply `?` at the menu and the agent explains each choice with use cases.

## Install (full repo, optional)
Needs only `git` to download (the wizard installs anything else it needs, such as the GitHub CLI):
```bash
git clone https://github.com/jbgcloud/brain-kit ~/brain-kit
```
No git yet? Use **Code → Download ZIP** on the repo page and unzip it to `~/brain-kit`.
Windows: install Git for Windows first (`winget install Git.Git`); the scripts run in Git Bash.

## Use it
Open a terminal in the `brain-kit` folder, start your agent, and say:

> Read SKILL.md and walk me through setting up the brain.

(Claude Code / Codex after `scripts/install-skill.sh`: just say *"brain setup"*.)

## Layout
```
SKILL.md                 the wizard (agent instructions); AGENTS.md / GEMINI.md point to it
templates/BRAIN_RULES.md rules inserted into each agent's global instructions
templates/brain/         skeleton of ~/brain, incl. _tools/ (sync, backup, new-project, handoff, import, secret-scan)
templates/project/       per-project files: MEMORY, overview, HANDOFF, PROBLEMS
templates/n8n/           n8n + Caddy (HTTPS) compose file, server install + backup scripts
scripts/                 prereqs, doctor, init-brain, wire-agents, gcs-bucket, schedule-backup, install-skill, n8n-gcp, n8n-connect
```

## Everyday commands
| | |
|---|---|
| `bash ~/brain/_tools/sync.sh pull` / `push` | get / publish notes (agents do this themselves) |
| `bash ~/brain/_tools/new-project.sh <name> "<desc>"` | register a project |
| `bash ~/brain/_tools/handoff.sh <name>` | export a handoff pack to `~/brain-handoffs/` |
| `bash ~/brain/_tools/import-handoff.sh <file>` | receive someone's handoff pack |
| `bash scripts/doctor.sh` | check what's set up |

Requirements: git (+ Git Bash on Windows); python only for editing Claude's settings.json.

## Privacy
Your brain is **your own private repo**. Nothing is sent to this repo or its author. Secrets never go in the brain:
every brain commit and every handoff pack is secret-scanned, and handoff packs list emails/IPs for you to review.
To get kit updates later: `git -C ~/brain-kit pull`, then re-run `scripts/install-skill.sh` and `scripts/wire-agents.sh`.

## License
MIT. See [LICENSE](LICENSE).
