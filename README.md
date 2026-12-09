# brain-kit — one memory for every AI agent, terminal and machine

An interactive, step-by-step wizard that any AI coding agent (Claude Code, Codex, Gemini CLI, …) can run to set up:

- **GitHub**: login, git identity, a *private* `brain` repo (history + sync between machines)
- **Google Cloud** (optional): a private, versioned Cloud Storage bucket as an independent backup
- **The brain**: `~/brain`, a folder of markdown notes that every agent reads at session start and writes to as it works.
  Each project gets `overview.md`, `HANDOFF.md` (state + next steps), and `PROBLEMS.md` (errors hit + exact fixes).
- **Handoff packs**: one command bundles a project's memory into a file that another person's AI can pick up cold.

## Use it
Open a terminal in this folder, start your agent, and say:

> Read SKILL.md and walk me through setting up the brain.

(Claude Code / Codex after `scripts/install-skill.sh`: just say *"brain setup"*.)

## Layout
```
SKILL.md                 the wizard (agent instructions); AGENTS.md / GEMINI.md point to it
templates/BRAIN_RULES.md rules inserted into each agent's global instructions
templates/brain/         skeleton of ~/brain, incl. _tools/ (sync, backup, new-project, handoff, import, secret-scan)
templates/project/       per-project files: MEMORY, overview, HANDOFF, PROBLEMS
scripts/                 prereqs, doctor, init-brain, wire-agents, gcs-bucket, schedule-backup, install-skill
```

## Everyday commands
| | |
|---|---|
| `bash ~/brain/_tools/sync.sh pull` / `push` | get / publish notes (agents do this themselves) |
| `bash ~/brain/_tools/new-project.sh <name> "<desc>"` | register a project |
| `bash ~/brain/_tools/handoff.sh <name>` | export a handoff pack to `~/brain-handoffs/` |
| `bash ~/brain/_tools/import-handoff.sh <file>` | receive someone's handoff pack |
| `bash scripts/doctor.sh` | check what's set up |

Requirements: git + Git Bash on Windows; python (only for editing Claude's settings.json). Secrets never go in the brain.
