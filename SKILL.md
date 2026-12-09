---
name: brain-setup
description: Interactive, step-by-step wizard that first asks what the user wants to set up, checks the prerequisites for those choices, then guides the setup of GitHub + Google Cloud + a central "brain" (shared memory folder) that every AI coding agent (Claude Code, Codex, Gemini CLI) reads at session start, so any terminal, machine or agent remembers every project, its past problems and fixes, and can hand a project off to another person's AI. Optionally sets up n8n (n8n Cloud, self-hosted on Google Cloud with HTTPS, or local) and connects the agents to it via n8n-mcp. Use when the user says "set up the brain", "brain setup", "set up github/gcp/memory", "wire codex/gemini to the brain", "hand off project X", "set up n8n" / "connect my agents to n8n", or runs this kit for the first time on a new machine.
---

# Brain Setup — interactive wizard

You are guiding the user through setting up a **central brain**: one git repo of markdown notes
(`~/brain`) that every AI agent reads at the start of each session and writes to as it works.
GitHub keeps history and syncs machines; Google Cloud Storage keeps an independent backup.

This file works for **any agent** (Claude Code, Codex, Gemini CLI, others). Wherever it says
"run", use your shell tool.

## Phase 0 — Locate or unpack the kit (silent, before anything else)
- If `scripts/prereqs.sh` exists next to this SKILL.md → `KIT` = this folder.
- Otherwise this is the **single-file edition**: every script is embedded in the *Appendix* at the end.
  Unpack it on the user's machine (no internet needed), with `KIT=~/.brain-kit`:
  1. Get an **exact** copy of this file at `~/.brain-kit/SKILL.md` (skip if it is already there):
     - Given a **link**: download the raw bytes, never through a web-reading/summarising tool (it would alter the
       embedded scripts): `curl -fsSL --create-dirs -o "$HOME/.brain-kit/SKILL.md" <raw-url>`
       (Windows PowerShell: `curl.exe`, not `curl`). Then **read that downloaded file** and continue from it.
     - Given the file itself: copy it there (exact text, LF line endings).
  2. Run (in Git Bash on Windows — see the Windows note below):
     ```bash
     cd ~/.brain-kit && awk '/^~~~~ file: /{if(f)close(f); f=$3; d=f; sub(/\/[^\/]*$/,"",d); if(d!=f) system("mkdir -p \"" d "\""); printf "" > f; next} /^~~~~$/{if(f)close(f); f=""; next} f{print >> f}' SKILL.md && chmod +x scripts/*.sh templates/brain/_tools/*.sh && ls scripts
     ```
  3. `KIT=~/.brain-kit`. Tell the user in one line: "Unpacked the setup scripts to ~/.brain-kit".
  - If that command fails (no awk, or you can't save SKILL.md): create each file yourself with your
    file-write tool. For every Appendix block, write the lines between `~~~~ file: <path>` and the next `~~~~`
    exactly as they are to `~/.brain-kit/<path>` (LF line endings), then run the `chmod` part.
  - Only the scripts are unpacked here. The brain's own tools (`~/brain/_tools/*.sh`) are copied later by
    `init-brain.sh` (Step 4) and then travel with the user's private brain repo to their other machines.

## How to run this wizard (rules for the agent)

1. **One step at a time.** Show the step title, say in one or two lines what it does and why, run the
   *check* first, then either skip ("already done ✔") or ask before acting. Never dump all steps at once.
2. **Detect, don't assume.** Every step starts with a read-only check. Re-running the wizard must be safe
   (idempotent): never overwrite an existing brain, note, settings file or bucket.
3. **Ask before outward or costly actions:** creating a GitHub repo, creating a GCP project/bucket,
   enabling billing, scheduling tasks, editing another agent's global instruction file.
4. **Interactive logins are the user's job.** `gh auth login` and `gcloud auth login` open a browser.
   If your shell can't do interactive prompts, tell the user exactly what to type in their own
   terminal (Claude Code: prefix with `! `), then wait and re-check.
5. **Never write secrets** (tokens, keys, passwords) into the brain or into chat logs. Record only
   *where* a secret lives (e.g. "in `~/.credentials/x.env`").
6. **Before fixing any error, search the brain first:** `grep -ri "<error text>" ~/brain` — and read
   the "Known problems" table at the bottom of this file. Once fixed, log it to `PROBLEMS.md` (Step 9 format).
7. **Do only what the user picked** in Phase A (plus its dependencies). Keep a running checklist of the plan
   and show it after each step.

Windows note: use **Git Bash** for the `.sh` scripts. If your shell tool is PowerShell or cmd (Gemini CLI and Codex on Windows),
plain `bash` is WSL's bash, which is wrong. Run `& 'C:\Program Files\Git\bin\bash.exe' -lc 'bash KIT/scripts/x.sh'` instead (use a `C:/...` path for KIT). Pass `C:/...` paths
(not `/c/...`) to Windows programs such as python, gcloud and schtasks.

---

The wizard always runs in three phases: **A. ask what to set up → B. check prerequisites → C. guide the setup.**

## Phase A — Ask what the user wants to set up
Greet in one line, then quietly run `bash KIT/scripts/doctor.sh` so you can mark what is already done
(✔) next to each choice. Then ask **one** question. Use your multi-select / ask-user tool if you have
one; otherwise print this numbered menu and let the user reply with numbers (e.g. "2 4 5"):

| # | Module | What it sets up | Guided steps |
|---|---|---|---|
| 1 | **Everything** | full setup on this machine (n8n is offered as an extra) | 2 → 9, 11 |
| 2 | GitHub | login, git identity (needed to sync the brain) | 2 |
| 3 | Google Cloud backup | private versioned bucket, second backup copy | 3 |
| 4 | Brain | create a new brain, clone yours to this machine, or upgrade an existing one | 4 |
| 5 | Connect AI agents | Claude Code / Codex / Gemini CLI read + write the brain every session | 5 |
| 6 | Daily automatic backup | scheduled push to GitHub (+ GCS) | 6 |
| 7 | Add my projects | register project folders, fill overview + HANDOFF | 7 |
| 8 | Hand off / receive a project | export a handoff pack, or import one someone sent you | 9 |
| 9 | n8n automation | n8n workflow server (cloud, self-hosted or local) that your agents can build and run workflows on | 10 |
| 10 | Just check my setup | status report only | doctor.sh, then stop |

Under the menu, add one line: *"Not sure? Reply `?` or `? 3` and I'll explain what a choice is for."*
If the user is unsure, asks what a choice means, or their goal doesn't match a menu line, use the guide
below: explain the matching choice in 2–3 lines (what it's for + one use case that fits them) and suggest a pick.
Don't paste the whole guide unless they ask for all of it.

### What each choice is for (use cases)
| # | Pick it when… | Typical use cases | Skip it when… |
|---|---|---|---|
| 1 **Everything** | You're starting from zero, or want the full setup on a new main machine in one go | First-time setup on your main PC; "I just want it all working"; setting it up for a friend or teammate from scratch | You only need one piece, or parts are already done (doctor.sh shows ✔) |
| 2 **GitHub** | The brain must sync between machines/agents and keep full history | First run of the kit; new laptop where `gh` isn't logged in; `git push` asks for a password or gives 403 | `gh auth status` is already fine and git name/email are set |
| 3 **Google Cloud backup** | You want a second copy that survives losing GitHub access (deleted repo, locked account) | Long-lived or business-critical notes; you already use GCP; you want 90 days of old versions of every note | You're fine with GitHub as the only copy, or don't want to link a billing account (even though cost is ≈ $0) |
| 4 **Brain** | You need the `~/brain` notes folder on this machine | **Create**: first machine ever. **Clone**: new laptop / VPS / reinstalled PC with a brain already on GitHub. **Upgrade**: an older brain is missing HANDOFF/PROBLEMS files or the new `_tools` scripts | `~/brain` exists and doctor.sh reports it up to date |
| 5 **Connect AI agents** | An agent "forgets" between sessions or doesn't know the other agents' notes | Just installed Codex or Gemini CLI; switching between Claude Code and Codex on the same project; an agent ignores the brain | All agents you use already show ✔ in `wire-agents.sh --check` |
| 6 **Daily automatic backup** | You don't want to rely on remembering to push | Machine you use every day; notes written by agents in long sessions; VPS that runs agents unattended | Short-lived test machine, or you push by hand at the end of every session |
| 7 **Add my projects** | Existing projects should get their own memory folder (overview, HANDOFF, PROBLEMS) | First setup with many existing repos; importing old per-agent memories (e.g. `~/.claude/projects/*/memory/`); a new project started without the brain | Brand-new empty brain with no projects yet (agents create folders as you work) |
| 8 **Hand off / receive a project** | A project moves to another person, AI or machine without sharing your whole brain | **Export**: giving a project to a colleague/freelancer; asking a different AI tool to continue; pausing a project and leaving a "how to resume" file. **Receive**: someone sent you a `*-handoff-*.md` pack | You're moving *all* your work to your own new machine: use 2 + 4 (clone) + 5 instead |
| 9 **n8n automation** | You want automations that run without you (schedules, webhooks, app-to-app), built and fixed by your agents | Auto-sync a site when you push to GitHub; daily reports or reminders; webhook → AI → email/Slack; agents create, validate and debug workflows for you through n8n-mcp | You don't use automations, or an existing n8n is already connected (doctor.sh shows ✔ under n8n) |
| 10 **Just check my setup** | You want a status report and nothing changed | Health check after a while; "is my backup still running?"; debugging why an agent doesn't remember; before handing off | You already know what you want to set up |

Common goals → which numbers to pick:
- "New laptop / VPS, my brain is already on GitHub" → **2, 4 (clone), 5, 6**
- "I installed a new agent (e.g. Gemini CLI)" → **5**
- "Give project X to someone else" → **8 (export)**
- "Someone sent me a handoff file" → **8 (receive)**
- "Make my notes safer" → **3, 6**
- "I want automations my agents can build" → **9** (n8n)
- "Something's off / an agent forgets things" → **10** first, then what it flags

Follow-up questions, only if relevant to what they picked:
- picked 1, 4: "Is this your **first** machine, or do you already have a brain on GitHub (new laptop / VPS)?" (→ create vs clone)
- picked 1, 5: "Which agents do you use? Claude Code / Codex / Gemini CLI / other"
- picked 1, 3, 6: "Do you want the Google Cloud backup as well as GitHub?"
- picked 1: "Do you also want n8n automation?" (→ add 9)
- picked 9: "Where should n8n run?" (show the three hosting options from Step 10 with one line each; recommend **self-hosted** for always-on use with webhooks, **cloud** if they don't want to run a server, **local** to try it out)

**Add dependencies automatically, and say so in one line**: Brain needs GitHub (sync). Connect
agents, Daily backup and Add projects need a Brain (if `~/brain` is missing, add module 4). Handoff:
*exporting* needs a Brain; *receiving* needs nothing (without a brain the pack is saved in the project root).
Daily backup with GCS needs module 3. **n8n self-hosted needs Google Cloud** (gcloud login + billing, the parts of module 3 up to the bucket); n8n cloud and local need neither. Drop modules doctor.sh already shows as done, unless the user wants to redo them.
Then confirm the plan, e.g. *"Plan: ✔ GitHub (already done) → Brain (clone) → Connect Codex + Gemini → Daily backup. Go?"*

## Phase B — Check prerequisites
Run the check for the chosen modules only (ids: `all github gcp brain agents backup projects handoff`, plus for n8n one of
`n8n` (cloud) / `n8n-selfhost` / `n8n-local`):
```bash
bash KIT/scripts/prereqs.sh <module ids>        # e.g. prereqs.sh brain agents backup
```
It prints ✔/✘ per tool with the install command for this OS, plus which accounts will need a login.
- All required items ✔ → say "All prerequisites installed ✔" and go to Phase C.
- Something ✘ → explain in one line what it is for, **ask**, then install one tool at a time with the
  printed command (winget / brew / apt / npm). Tell the user a new tool appears only in a **new terminal**
  (they may need to restart the terminal or agent and re-run the skill; selections are cheap to redo).
  Re-run `prereqs.sh` until it exits 0. If the user declines a tool, drop the modules that need it and say which.
- Missing accounts (no GitHub account, no Google billing) are not blockers for other modules:
  point to github.com/signup or console.cloud.google.com/billing and continue with what can be done.

## Phase C — Guided setup
Run **only the steps of the chosen modules**, in the numbered order below, one at a time.
Each step: check → skip if done → explain → ask → do → verify. Always finish with Step 8 (prove it
works) if a brain or agent changed, and Step 11 (summary). Show progress after each step, e.g.
`Plan: [x] GitHub  [>] Brain  [ ] Connect agents  [ ] Backup`.

## Step 2 — GitHub
Check: `gh auth status` and `git config --global user.name; git config --global user.email`
1. Not logged in → user runs `gh auth login` (GitHub.com → HTTPS → "Login with a web browser").
   Then `gh auth setup-git` so git pushes use the same login.
2. Missing identity → ask for name + email (suggest the GitHub *noreply* email from
   github.com/settings/emails for privacy), then `git config --global user.name/user.email`.
3. Set `git config --global init.defaultBranch main` and, on Windows, `git config --global core.autocrlf false`
   (`.gitattributes` handles line endings).

## Step 3 — Google Cloud (optional but recommended — second, independent backup)
Ask whether they want it. If no → skip to Step 4 and note "GCS backup: off".
Check: `gcloud auth list; gcloud config get-value project`
1. Not logged in → user runs `gcloud auth login`.
2. Pick or create a project: `gcloud projects list` → reuse, or
   `gcloud projects create <id>` (ids are global and lowercase; suggest `<user>-brain`).
   `gcloud config set project <id>`.
3. Billing: buckets require a billing account linked **even on the free tier**. Check
   `gcloud billing projects describe <id>`; if not enabled, send the user to
   console.cloud.google.com/billing to link one (their decision; costs ≈ $0 for a notes folder).
4. Create the bucket (ask for the name; must be globally unique, e.g. `<user>-brain-backup`):
   ```bash
   bash KIT/scripts/gcs-bucket.sh gs://<bucket>
   ```
   Uses `us-central1` (free-tier region), private, versioning on, old versions removed after 90 days.
5. Turn the mirror on: add or update the line `GCS_BUCKET="gs://<bucket>/brain"` in `~/.brainrc`
   (create the file if missing; it holds no secrets). backup.sh mirrors to GCS only when this is set.

## Step 4 — Create (or clone) the brain
The brain always lives at `~/brain` (the rules given to every agent use that path).
Check: `ls ~/brain` and `gh repo view <github-user>/brain` (`gh api user -q .login` gives the user name).
- **Already on this machine** → **upgrade**: `bash KIT/scripts/init-brain.sh` adds only missing pieces
  (_tools scripts, HANDOFF.md/PROBLEMS.md per project); nothing is overwritten. Then `sync.sh push`. Skip 4b if the profile is filled in.
- **On GitHub, not on this machine** (second laptop / VPS): `git clone https://github.com/<github-user>/brain ~/brain`,
  then `bash KIT/scripts/init-brain.sh` (upgrades an older brain), skip 4b.
- **Neither (first machine):**
  ```bash
  bash KIT/scripts/init-brain.sh            # copies templates into ~/brain, git init, first commit
  gh repo create brain --private --source ~/brain --push   # ask first; ALWAYS private
  ```
- **4b. Fill in the profile:** ask the user 5 short questions (name/handle, role, OS & machines,
  preferred languages/stacks, how they like the agent to behave) and write `~/brain/global/user_profile.md`.
- Make sure `~/.brainrc` exists (no secrets in it). It is per machine, not synced:
  ```bash
  GCS_BUCKET=""        # set in Step 3, e.g. "gs://<bucket>/brain"; empty = GitHub only
  ```

## Step 5 — Wire every agent to the brain
Check: `bash KIT/scripts/wire-agents.sh --check`
Explain: this adds a marked block (`<!-- BRAIN:BEGIN -->…<!-- BRAIN:END -->`) holding the brain
rules (`templates/BRAIN_RULES.md`) to each agent's **global** instruction file. Re-running replaces
only that block; nothing else in the file is touched.
| Agent | File it edits | Extra |
|---|---|---|
| Claude Code | `~/.claude/CLAUDE.md` | sets `"autoMemoryDirectory": "~/brain"` in `~/.claude/settings.json` |
| Codex | `~/.codex/AGENTS.md` | — |
| Gemini CLI | `~/.gemini/GEMINI.md` | — |
Ask, then run: `bash KIT/scripts/wire-agents.sh` (only agents whose folder exists are wired;
`--force-all` creates the files anyway). For other agents, show the user BRAIN_RULES.md and tell them
to paste it into that tool's "custom instructions".

Also install this wizard as a skill so the user can re-run it by name:
`bash KIT/scripts/install-skill.sh` (copies the kit into `~/.claude/skills/brain-setup`, `~/.codex/skills/brain-setup` and `~/.gemini/skills/brain-setup`,
and adds a Gemini CLI `/brain-setup` command in `~/.gemini/commands/`, for each agent that is installed).

## Step 6 — Sync and scheduled backup
Explain the two scripts the brain now carries in `~/brain/_tools/`:
- `sync.sh` — pull + secret-scan + commit + push. Agents run `sync.sh pull` at session start and `sync.sh push` after saving notes.
- `backup.sh` — `sync.sh push`, then mirrors to GCS (if `GCS_BUCKET` is set). Log: `~/brain-backup.log`.
Test: `bash ~/brain/_tools/backup.sh && tail -3 ~/brain-backup.log` — must end with `OK`.
Schedule daily (ask for a time, default 21:00):
```bash
bash KIT/scripts/schedule-backup.sh 21:00
```
(Windows → Task Scheduler task "Brain Backup"; macOS/Linux → crontab line.)

## Step 7 — Register existing projects
Ask: "Where do your projects live?" (e.g. `~`, `~/code`). List candidate folders (those with
`.git`, `package.json`, `pyproject.toml`, `README*`). For each project the user picks:
```bash
bash ~/brain/_tools/new-project.sh <folder-name> "<one-line description>"
```
Then **you** read the project's README, recent `git log --oneline -20`, and any existing notes
(CLAUDE.md, AGENTS.md, GEMINI.md, TODO files), and fill in `overview.md` and `HANDOFF.md`
(state, how to run, next steps). Keep each note short; link related notes with `[[filename]]`.
If the user has old per-agent memories (e.g. `~/.claude/projects/*/memory/`, Codex memories),
offer to merge them into the matching project folders.

## Step 8 — Prove it works (new terminal test)
Commit + push (`sync.sh push`). Then ask the user to open a **new terminal**, `cd` into one of the
registered projects, start any wired agent and ask: *"What do you remember about this project, and what problems did we hit before?"*
It must answer from `projects/<name>/`. If not, run `wire-agents.sh --check` and check the
agent actually loads its global file (Known problems table).

## Step 9 — Logging problems + handing off a project
**Problem log format** (append to `projects/<name>/PROBLEMS.md`, or `global/PROBLEMS.md` for
machine/tool issues):
```
## 2026-12-09 — <short symptom, include the exact error text>
- Cause: …
- Fix: … (exact commands)
- Prevent: … (rule for next time)  · by: <agent>
```
**Handoff to another person/AI** (exporting):
```bash
bash ~/brain/_tools/handoff.sh <project>          # → ~/brain-handoffs/<project>-handoff-<date>.md
```
One self-contained markdown file: a briefing prompt for the receiving AI + HANDOFF.md, overview,
all project notes, PROBLEMS.md and the global problems log. It **excludes** the user profile, replaces
this machine's home-folder paths with `~`, refuses to write if a secret-looking string is found, and
prints emails / IP addresses / user paths it still contains. **Go through that list and the file with the
user and remove anything private before they send it.**

**Receiving a handoff:** with a brain → `bash ~/brain/_tools/import-handoff.sh <file>` (files it under
`projects/<name>/`), then merge its content into HANDOFF.md / PROBLEMS.md / notes and `sync.sh push`.
Without a brain → save it in the project root as `HANDOFF-PACK.md` and read it before starting work.

## Step 10 — n8n automation (optional)
n8n runs workflows (schedules, webhooks, app integrations). This step gives the user a running n8n and lets every
wired agent build, validate and run workflows on it through the **n8n-mcp** server, plus 7 **n8n skills** that teach
agents n8n's node configuration, expressions and Code nodes.
Check: `bash KIT/scripts/n8n-connect.sh --check` (exits with a hint if `~/.credentials/n8n.env` is missing).

**10a. Choose where n8n runs** (ask; skip if they already have an n8n URL):
| Option | Good for | Cost | Webhooks from the internet |
|---|---|---|---|
| **Cloud** (n8n.io) | No server to look after | Paid plan after the trial | Yes |
| **Self-hosted on Google Cloud** | Always on, full control, own domain with HTTPS | ≈ $0 on the free-tier e2-micro (check the billing page after a week) | Yes |
| **Local** (this computer, Docker) | Trying n8n out, private tinkering | Free | No (only while the computer is on, and not reachable from outside) |

- **Cloud:** user signs up at n8n.io and opens their instance (`https://<name>.app.n8n.cloud`). Continue at 10b.
- **Self-hosted (needs Google Cloud, Step 3's login + billing):**
  1. Create the VM (ask first; it is a billable resource even if the free tier usually covers it):
     `bash KIT/scripts/n8n-gcp.sh create n8n-server us-central1-a`, which prints the static IP. Free-tier zones: us-central1, us-west1, us-east1.
  2. Domain: the user points a domain to that IP. Free option: log in at duckdns.org, create a subdomain, set its IP.
     Check with `nslookup <domain>` until it returns the IP. The DuckDNS token is a secret: keep it out of the brain.
  3. Optional backup bucket (recommended): `bash KIT/scripts/gcs-bucket.sh gs://<user>-n8n-backup`.
  4. Install: `bash KIT/scripts/n8n-gcp.sh install n8n-server us-central1-a <domain> <timezone, e.g. Europe/Berlin> gs://<user>-n8n-backup/n8n`.
     It adds 2 GB swap, installs Docker, starts n8n + Caddy (automatic HTTPS) and a nightly backup (database **and**
     the config file holding n8n's encryption key; without it, restored credentials can't be decrypted).
  5. The user opens `https://<domain>` and creates the owner account (first visit only).
  Later: `bash KIT/scripts/n8n-gcp.sh status n8n-server us-central1-a` shows containers, memory and the last backups.
- **Local:** Docker must be running, then:
  `docker run -d --name n8n --restart unless-stopped -p 5678:5678 -v n8n_data:/home/node/.n8n docker.n8n.io/n8nio/n8n`
  and open http://localhost:5678 to create the owner account. (`npx n8n` also works without Docker but stops with the terminal.)

**10b. API key (the user does this; never paste the key into chat):** in n8n → *Settings → n8n API → Create an API key*.
The user creates `~/.credentials/n8n.env` themselves, with these two lines, and restricts it (`chmod 600`):
```
N8N_API_URL=https://<your-n8n>        # local: http://localhost:5678
N8N_API_KEY=<the key>
```
**10c. Connect the agents:** explain, ask, then `bash KIT/scripts/n8n-connect.sh`. It checks the API, writes the launcher
`~/.n8n-mcp/run.sh` (reads the key from the file at start-up, so the key is in no agent config), registers the `n8n-mcp`
MCP server in Claude Code / Codex / Gemini CLI (configs backed up to `.bak`) and installs the n8n skills. Re-run `--check`.
The user restarts their agent, then tests it: *"List my n8n workflows"*. The first start downloads n8n-mcp (about a minute).

**10d. Remember it:** if there is a brain, write `global/reference_n8n.md`: hosting choice, URL, VM name/zone, backup bucket,
how to reach the server, and *where* the key lives (`~/.credentials/n8n.env`), never the key itself. Treat webhook URLs with
random suffixes as secrets too (anyone with the URL can trigger the workflow).

## Step 11 — Summary
If the wizard is not yet installed as a skill (first run from a link or a loose file), install it now so next time
the user only says "brain setup" (Gemini CLI: `/brain-setup`): `bash KIT/scripts/install-skill.sh`.
Show the final checklist, where everything lives, and the commands to remember (plus `n8n-connect.sh --check` if n8n was set up):
`sync.sh pull|push`, `handoff.sh <project>`, `doctor.sh`. Offer to save a note about this setup
to `global/reference_brain_setup.md`.

---

## Restore on a new machine (short path)
Pick modules 2, 4 (clone), 5, 6 in Phase A, or by hand: `prereqs.sh all` → `gh auth login` → `git clone https://github.com/<user>/brain ~/brain`
(GitHub gone? `gcloud storage rsync gs://<bucket>/brain ~/brain --recursive` restores the notes **without git history**;
then `git -C ~/brain init -b main`, create a new private repo and push) → write `~/.brainrc` →
Step 5 wire agents → Step 6 schedule. Secrets (`~/.credentials/` etc.) are moved by hand, never via the brain.

## Known problems (check here before debugging)
| Symptom | Cause | Fix |
|---|---|---|
| `gh`/`gcloud` "command not found" right after install | PATH only refreshes in new terminals | Open a new terminal (or restart the agent) |
| Agent can't run `gh auth login` / hangs | Login is interactive (browser) | User runs it in their own terminal; agent re-checks with `gh auth status` |
| `git push` asks for password / 403 | git isn't using gh's credentials | `gh auth setup-git` |
| Merge conflict in `MEMORY.md` when two machines/agents edit | Both appended index lines | `.gitattributes` sets `merge=union` for MEMORY.md/PROBLEMS.md; for other files `git status`, keep both sides |
| Backup log: "possible SECRET … NOT committed" | Secret scan caught a token-like string | `git -C ~/brain diff --cached`, remove the secret, store it in `~/.credentials/`, record only its location |
| `gcloud storage rsync --exclude` skips/mangles on Windows | Git Bash mangles `\ ^ \|` in the regex | Don't exclude; sync explicit folders (backup.sh does this) |
| gcloud fails with Python errors in Git Bash (Windows) | Picks up a wrong Python | Set user env var `CLOUDSDK_PYTHON` to gcloud's bundled python.exe |
| `UnicodeEncodeError` printing notes with emoji (Windows) | Console codepage | Set user env var `PYTHONUTF8=1` |
| Bucket create: "billing account … disabled" | No billing linked | Link billing in console; free-tier usage still costs ≈ $0 |
| Windows program gets wrong path `/c/Users/...` | Git Bash path conversion is skipped inside scripts | Use `C:/Users/...` or `cygpath -m` |
| Codex/Gemini ignore the brain | Global file not loaded, or the project has its own file that overrides it | `wire-agents.sh --check`; add a one-line "Follow the brain rules in ~/.codex/AGENTS.md" to the project's AGENTS.md/GEMINI.md |
| Scheduled backup never runs (Windows) | Task runs bash without login profile, so `gcloud` isn't on PATH | schedule-backup.sh uses `bash -lc`; check `~/brain-backup.log` |
| Script "not found" or HOME is `/home/...` when run from Gemini/Codex on Windows | `bash` in PowerShell is WSL's `C:\Windows\System32\bash.exe` | Call `C:\Program Files\Git\bin\bash.exe -lc '...'` explicitly |
| Gemini CLI asks before every shell command | Normal: its shell tool needs approval | Approve, or allow `bash.exe` in Gemini's `tools.allowed` settings |
| `wire-agents.sh`: "broken/duplicate BRAIN markers" | A BEGIN/END marker line was deleted or copied by hand | Open the file, remove the half block, re-run; the previous version is in `<file>.bak` |
| n8n VM freezes, SSH and the site stop responding | e2-micro has 1 GB RAM; n8n plus a backup job ran out of memory | install.sh adds 2 GB swap; backup.sh uses a lock so runs never overlap; if it hangs: `gcloud compute instances reset <vm> --zone=<zone>` |
| `gcloud compute ssh` times out on port 22 | Direct SSH blocked or unreliable | n8n-gcp.sh always uses `--tunnel-through-iap` (firewall rule `n8n-allow-iap-ssh` allows Google's IAP range) |
| n8n backup upload fails with 403 on the VM | VM created with read-only storage scope | `gcloud compute instances stop <vm>` → `set-service-account <vm> --scopes=default,storage-rw` → start (n8n-gcp.sh create sets it already) |
| Restored n8n is missing recent workflows/executions | Only `database.sqlite` was copied; n8n's recent changes sit in `database.sqlite-wal` | backup.sh copies the WAL too and merges it (`PRAGMA wal_checkpoint`) before uploading |
| Restored n8n opens but every credential fails | Only `database.sqlite` was backed up, not `config` (encryption key) | backup.sh saves both; when restoring put both back into `/home/node/.n8n/` |
| `https://<domain>` shows a certificate error or doesn't load | Domain doesn't point to the VM yet, or ports 80/443 closed | `nslookup <domain>` must return the static IP; firewall rule `n8n-allow-web`; then `sudo docker compose restart caddy` on the VM |
| Webhook URLs in n8n show `localhost:5678` | n8n doesn't know its public address | `WEBHOOK_URL` / `N8N_HOST` in the compose file (set from the domain by install.sh) |
| Agent has no n8n tools after connecting | Agent not restarted, or npx first download still running | New terminal; `n8n-connect.sh --check`; run `bash ~/.n8n-mcp/run.sh` by hand to see errors |
| n8n API answers 401 | Wrong or deleted API key | Create a new key in n8n Settings → n8n API and update `~/.credentials/n8n.env` |
| Notes duplicated across agents | Each agent made its own file | Rules say: search the folder first and update the existing note |
