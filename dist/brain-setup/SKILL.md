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

---

## Appendix — embedded kit files (single-file edition)

Unpacked by Phase 0. Each block starts with `~~~~ file: <path>` and ends with `~~~~`. Do not edit by hand.

~~~~ file: .gitattributes
* text=auto eol=lf
~~~~

~~~~ file: AGENTS.md
# brain-kit

This folder is an interactive setup wizard for a central AI "brain" (GitHub + Google Cloud + shared memory).
When the user asks to set up the brain, wire an agent to it, restore it on a new machine, or hand off a project:
**read `SKILL.md` in this folder and follow it step by step**, one step at a time, asking before outward actions.
~~~~

~~~~ file: GEMINI.md
# brain-kit

This folder is an interactive setup wizard for a central AI "brain" (GitHub + Google Cloud + shared memory).
When the user asks to set up the brain, wire an agent to it, restore it on a new machine, or hand off a project:
**read `SKILL.md` in this folder and follow it step by step**, one step at a time, asking before outward actions.
~~~~

~~~~ file: LICENSE
MIT License

Copyright (c) 2026 brain-kit contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
~~~~

~~~~ file: scripts/doctor.sh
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
~~~~

~~~~ file: scripts/gcs-bucket.sh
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
~~~~

~~~~ file: scripts/init-brain.sh
#!/usr/bin/env bash
# init-brain.sh — create ~/brain from templates, or add missing pieces to an existing brain. Never overwrites.
set -eu
KIT="$(cd "$(dirname "$0")/.." && pwd)"
[ -f "$HOME/.brainrc" ] && . "$HOME/.brainrc"
BRAIN="${BRAIN:-$HOME/brain}"
new=0; [ -d "$BRAIN" ] || new=1
mkdir -p "$BRAIN/global" "$BRAIN/projects" "$BRAIN/_tools/project-template"
added=$( { cp -rnv "$KIT/templates/brain/." "$BRAIN/"; cp -nv "$KIT/templates/project/"*.md "$BRAIN/_tools/project-template/"; } 2>/dev/null | grep -vc skipped || true)
cp "$KIT/templates/BRAIN_RULES.md" "$BRAIN/_tools/BRAIN_RULES.md"   # rules file is kit-owned; always refresh
chmod +x "$BRAIN/_tools/"*.sh 2>/dev/null || true
# Upgrade: give existing project folders a HANDOFF.md / PROBLEMS.md if they lack them
for d in "$BRAIN"/projects/*/; do
  [ -d "$d" ] || continue; n=$(basename "$d")
  for f in HANDOFF.md PROBLEMS.md; do
    [ -e "$d/$f" ] || { sed -e "s|{{NAME}}|$n|g" -e "s|{{DATE}}|$(date +%F)|g" "$KIT/templates/project/$f" > "$d/$f"; added=$((added+1)); }
  done
done
grep -qF "global/PROBLEMS.md" "$BRAIN/MEMORY.md" || echo "- [Global problems log](global/PROBLEMS.md) — machine/tool problems already solved (search before debugging)" >> "$BRAIN/MEMORY.md"
cd "$BRAIN"
[ -d .git ] || { git init -q -b main; echo "git repo initialised"; }
git add -A && { git diff --cached --quiet || git commit -q -m "brain: setup/upgrade from brain-kit $(date +%F)"; }
[ $new = 1 ] && echo "Created brain at $BRAIN" || echo "Upgraded existing brain at $BRAIN"
echo "$added file(s) added; nothing existing was overwritten (except _tools/BRAIN_RULES.md)."
~~~~

~~~~ file: scripts/install-skill.sh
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
~~~~

~~~~ file: scripts/n8n-connect.sh
#!/usr/bin/env bash
# n8n-connect.sh [--check] — let your AI agents build and run n8n workflows.
#  1. checks the n8n API with the URL + key from ~/.credentials/n8n.env (the key is never copied anywhere else)
#  2. registers the n8n-mcp server (github.com/czlonkowski/n8n-mcp) in Claude Code, Codex and Gemini CLI,
#     through a small launcher (~/.n8n-mcp/run.sh) that reads the key from that file at start-up
#  3. installs the n8n skills (github.com/czlonkowski/n8n-skills) into each agent's skills folder
# Only agents that are installed are touched; config files are backed up (.bak) first. --check changes nothing.
set -u
CHECK=0; [ "${1:-}" = --check ] && CHECK=1
ENVF="$HOME/.credentials/n8n.env"; RUN="$HOME/.n8n-mcp/run.sh"
win=0; case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) win=1;; esac
wpath(){ if [ $win = 1 ]; then cygpath -m "$1"; else echo "$1"; fi; }
ok(){ echo "✔ $*"; }; no(){ echo "✘ $*"; }; did(){ echo "→ $*"; }
if [ $win = 1 ]; then BASHX="C:/Program Files/Git/bin/bash.exe"; else BASHX="$(command -v bash)"; fi
RUNW=$(wpath "$RUN")

echo "== n8n API"
if [ ! -f "$ENVF" ]; then
  no "$ENVF missing. Create it (chmod 600) with:  N8N_API_URL=https://<your-n8n>  and  N8N_API_KEY=<key from n8n Settings → n8n API>"
  exit 1
fi
N8N_API_URL=$(grep -E '^N8N_API_URL=' "$ENVF" | cut -d= -f2- | tr -d '"\r'); N8N_API_URL=${N8N_API_URL%/}
N8N_API_KEY=$(grep -E '^N8N_API_KEY=' "$ENVF" | cut -d= -f2- | tr -d '"\r')
[ -n "$N8N_API_URL" ] || { no "N8N_API_URL missing in $ENVF (add: N8N_API_URL=https://<your-n8n>)"; exit 1; }
[ -n "$N8N_API_KEY" ] || { no "N8N_API_KEY missing in $ENVF"; exit 1; }
code=$(curl -s -o /dev/null -m 15 -w '%{http_code}' -H "X-N8N-API-KEY: $N8N_API_KEY" "$N8N_API_URL/api/v1/workflows?limit=1")
case "$code" in 200) ok "API reachable: $N8N_API_URL";; 401) no "API key rejected (HTTP 401): create a new key in n8n";;
  000) no "n8n not reachable at $N8N_API_URL (server down, wrong URL, or DNS not pointing to it yet)";; *) no "API answered HTTP $code";; esac

echo "== launcher"
if [ -f "$RUN" ]; then ok "$RUN"
elif [ $CHECK = 1 ]; then no "$RUN missing"
else
  mkdir -p "$(dirname "$RUN")"
  cat > "$RUN" <<'L'
#!/usr/bin/env bash
# Starts the n8n-mcp server for AI agents. Reads N8N_API_URL / N8N_API_KEY from ~/.credentials/n8n.env.
set -a; . "$HOME/.credentials/n8n.env"; set +a
export MCP_MODE=stdio LOG_LEVEL=error DISABLE_CONSOLE_OUTPUT=true
exec npx -y n8n-mcp
L
  chmod +x "$RUN"; did "wrote $RUN"
fi

echo "== agents (MCP server \"n8n-mcp\")"
# Claude Code
if command -v claude >/dev/null 2>&1; then
  if claude mcp get n8n-mcp >/dev/null 2>&1; then ok "Claude Code: n8n-mcp registered"
  elif [ $CHECK = 1 ]; then no "Claude Code: n8n-mcp not registered"
  else claude mcp add n8n-mcp -s user -- "$BASHX" "$RUNW" >/dev/null && did "Claude Code: registered n8n-mcp (user scope)"; fi
else echo "– Claude Code not installed"; fi
# Codex
CX="$HOME/.codex/config.toml"
if [ -d "$HOME/.codex" ]; then
  if grep -q '^\[mcp_servers\.n8n-mcp\]' "$CX" 2>/dev/null; then ok "Codex: n8n-mcp in $CX"
  elif [ $CHECK = 1 ]; then no "Codex: n8n-mcp not in $CX"
  else
    [ -f "$CX" ] && cp "$CX" "$CX.bak"
    printf '\n[mcp_servers.n8n-mcp]\ncommand = "%s"\nargs = ["%s"]\nstartup_timeout_sec = 60\n' "$BASHX" "$RUNW" >> "$CX"
    did "Codex: added n8n-mcp to $CX"
  fi
else echo "– Codex not installed"; fi
# Gemini CLI
GS="$HOME/.gemini/settings.json"
if [ -d "$HOME/.gemini" ]; then
  if grep -q '"n8n-mcp"' "$GS" 2>/dev/null; then ok "Gemini CLI: n8n-mcp in $GS"
  elif [ $CHECK = 1 ]; then no "Gemini CLI: n8n-mcp not in $GS"
  else
    PY=""; for c in python python3 py; do command -v $c >/dev/null 2>&1 && $c -c 1 >/dev/null 2>&1 && PY=$c && break; done
    if [ -z "$PY" ]; then no "Gemini CLI: python missing; add n8n-mcp to $GS by hand (command \"$BASHX\", args [\"$RUNW\"])"
    else
      [ -f "$GS" ] && cp "$GS" "$GS.bak"
      $PY - "$(wpath "$GS")" "$BASHX" "$RUNW" <<'P' && did "Gemini CLI: added n8n-mcp to $GS"
import json, os, sys
p, cmd, run = sys.argv[1:4]
d = json.load(open(p, encoding="utf-8")) if os.path.exists(p) and os.path.getsize(p) else {}
d.setdefault("mcpServers", {})["n8n-mcp"] = {"command": cmd, "args": [run], "timeout": 60000}
json.dump(d, open(p, "w", encoding="utf-8"), indent=2)
P
    fi
  fi
else echo "– Gemini CLI not installed"; fi

echo "== n8n skills"
SK="n8n-code-javascript n8n-code-python n8n-expression-syntax n8n-mcp-tools-expert n8n-node-configuration n8n-validation-expert n8n-workflow-patterns"
TMP=""
for d in "$HOME/.claude/skills" "$HOME/.codex/skills" "$HOME/.gemini/skills"; do
  [ -d "$(dirname "$d")" ] || continue
  have=0; for s in $SK; do [ -d "$d/$s" ] && have=$((have+1)); done
  if [ $have = 7 ]; then ok "$d: 7/7 n8n skills"; continue; fi
  if [ $CHECK = 1 ]; then no "$d: $have/7 n8n skills"; continue; fi
  if [ -z "$TMP" ]; then
    TMP=$(mktemp -d)
    git clone -q --depth 1 https://github.com/czlonkowski/n8n-skills "$TMP/n8n-skills" || { no "could not download n8n-skills"; break; }
  fi
  mkdir -p "$d"
  for s in "$TMP"/n8n-skills/skills/*/; do n=$(basename "$s"); [ -d "$d/$n" ] || cp -r "$s" "$d/$n"; done
  did "$d: installed n8n skills"
done
[ -n "$TMP" ] && rm -rf "$TMP"
[ $CHECK = 0 ] && echo "Restart your agents (new terminal) so they load the n8n-mcp server. The first start downloads it with npx (can take a minute)."
exit 0
~~~~

~~~~ file: scripts/n8n-gcp.sh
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
~~~~

~~~~ file: scripts/prereqs.sh
#!/usr/bin/env bash
# prereqs.sh <module...>   modules: all github gcp brain agents backup projects handoff n8n n8n-selfhost n8n-local status
# Read-only. Prints ✔/✘ for each prerequisite the chosen modules need, with the install command for this OS.
# Exit code = number of missing REQUIRED items.
mods=" ${*:-all} "; has(){ case "$mods" in *" all "*|*" $1 "*) return 0;; esac; return 1; }
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) os=win;; Darwin) os=mac;; *) os=linux;; esac
# dependencies between modules
# (handoff is not here: a receiver may have no brain; exporting needs one, which doctor.sh shows)
has projects || has backup || has agents && mods="$mods brain "
has brain && mods="$mods github "
has n8n-selfhost && mods="$mods gcp n8n "   # self-hosted n8n runs on a Google Cloud VM
has n8n-local && mods="$mods n8n "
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
if has n8n; then
  req "Node.js (npx)" npx "$(inst 'winget install OpenJS.NodeJS.LTS' 'brew install node' 'sudo apt install -y nodejs npm')" "running the n8n-mcp server that lets agents use n8n"
  req curl curl "$(inst 'included with Git for Windows' 'included with macOS' 'sudo apt install -y curl')" "checking the n8n API"
fi
has n8n-local && req Docker docker "$(inst 'winget install Docker.DockerDesktop' 'brew install --cask docker' 'https://docs.docker.com/engine/install/')" "running n8n on this computer"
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
if has n8n-selfhost; then echo "• Self-hosted n8n: a domain name pointing to the VM (a free subdomain at duckdns.org works)"; fi
if has n8n && ! has n8n-selfhost && ! has n8n-local; then echo "• n8n: an n8n Cloud account (n8n.io), or pick self-hosted/local"; fi
echo "== result: $miss required item(s) missing"
[ $miss -gt 0 ] && echo "Newly installed tools appear only in a NEW terminal: restart the terminal/agent, then re-run this check."
exit $miss
~~~~

~~~~ file: scripts/schedule-backup.sh
#!/usr/bin/env bash
# schedule-backup.sh [HH:MM] [--force]  — run ~/brain/_tools/backup.sh daily.
set -eu
T="${1:-21:00}"; force=0; [ "${2:-}" = --force ] && force=1
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    if MSYS_NO_PATHCONV=1 schtasks /query /tn "Brain Backup" >/dev/null 2>&1 && [ $force = 0 ]; then
      echo "Task 'Brain Backup' already exists (use --force to replace)"; exit 0; fi
    CMD="$HOME/brain-backup.cmd"; BASH_W=$(cygpath -w "$(command -v bash)")
    printf '@echo off\r\n"%s" -lc "bash ~/brain/_tools/backup.sh"\r\n' "$BASH_W" > "$CMD"
    MSYS_NO_PATHCONV=1 schtasks /create /f /sc daily /st "$T" /tn "Brain Backup" /tr "$(cygpath -w "$CMD")"
    echo "Scheduled 'Brain Backup' daily at $T (runs only while you are logged in; a missed run is skipped, not caught up)." ;;
  *)
    LINE="${T#*:} ${T%%:*} * * * bash -lc 'bash \$HOME/brain/_tools/backup.sh'"   # -l: login PATH so gcloud is found
    if crontab -l 2>/dev/null | grep -q "brain/_tools/backup.sh" && [ $force = 0 ]; then echo "cron entry already exists"; exit 0; fi
    ( crontab -l 2>/dev/null | grep -v "brain/_tools/backup.sh"; echo "$LINE" ) | crontab -
    echo "cron: $LINE" ;;
esac
~~~~

~~~~ file: scripts/wire-agents.sh
#!/usr/bin/env bash
# wire-agents.sh [--check] [--force-all]
# Inserts/refreshes the brain rules block in each agent's GLOBAL instruction file, between markers.
# Makes a .bak copy before changing a file; never touches text outside the markers.
set -eu
KIT="$(cd "$(dirname "$0")/.." && pwd)"
RULES="$KIT/templates/BRAIN_RULES.md"
B='<!-- BRAIN:BEGIN (managed by brain-kit; edit templates/BRAIN_RULES.md, then re-run wire-agents.sh) -->'
E='<!-- BRAIN:END -->'
mode=wire; force=0
for a in "$@"; do case $a in --check) mode=check;; --force-all) force=1;; esac; done
PY=""; for c in python python3 py; do command -v $c >/dev/null 2>&1 && $c -c 1 >/dev/null 2>&1 && { PY=$c; break; }; done
upsert() {  # $1 file
  mkdir -p "$(dirname "$1")"; touch "$1"
  nb=$(grep -c 'BRAIN:BEGIN' "$1" || true); ne=$(grep -c 'BRAIN:END' "$1" || true)
  if [ "$nb" != "$ne" ] || [ "$nb" -gt 1 ]; then echo "! $1 has broken/duplicate BRAIN markers ($nb begin, $ne end): fix by hand (skipped)"; return 1; fi
  BAK=""; [ -s "$1" ] && { cp "$1" "$1.bak"; BAK=" (previous copy: $1.bak)"; }
  awk 'index($0,"BRAIN:BEGIN"){skip=1} !skip{buf[++n]=$0} index($0,"BRAIN:END"){skip=0}
       END{while(n>0&&buf[n]=="")n--; for(i=1;i<=n;i++)print buf[i]}' "$1" > "$1.tmp"
  { cat "$1.tmp"; [ -s "$1.tmp" ] && echo; echo "$B"; cat "$RULES"; echo "$E"; } > "$1"; rm -f "$1.tmp"
}
for pair in "claude:$HOME/.claude/CLAUDE.md" "codex:$HOME/.codex/AGENTS.md" "gemini:$HOME/.gemini/GEMINI.md"; do
  agent=${pair%%:*}; file=${pair#*:}; dir=$(dirname "$file")
  if [ $mode = check ]; then
    if [ "$(grep -c BRAIN:BEGIN "$file" 2>/dev/null)" != "$(grep -c BRAIN:END "$file" 2>/dev/null)" ]; then echo "! $agent: broken BRAIN markers in $file (fix by hand)"
    elif grep -q "BRAIN:BEGIN" "$file" 2>/dev/null; then
      cmp -s <(awk 'index($0,"BRAIN:BEGIN"){s=1;next} index($0,"BRAIN:END"){s=0} s' "$file") "$RULES" \
        && echo "✔ $agent wired ($file)" || echo "~ $agent wired but rules are outdated: re-run wire-agents.sh"
    elif [ -d "$dir" ]; then echo "✘ $agent installed but NOT wired ($file)"
    else echo "– $agent not installed ($dir missing)"; fi
    continue
  fi
  if [ -d "$dir" ] || [ $force = 1 ]; then upsert "$file" && echo "wired $agent → $file${BAK}"; else echo "skip $agent (not installed)"; fi
done
# Claude Code: point its auto-memory at the brain
S="$HOME/.claude/settings.json"
[ -d "$HOME/.claude" ] || exit 0
if [ -z "$PY" ]; then echo "! no working python: add \"autoMemoryDirectory\": \"~/brain\" to $S by hand"; exit 0; fi
[ -f "$S" ] || echo '{}' > "$S"
SW=$S; command -v cygpath >/dev/null && SW=$(cygpath -m "$S")
"$PY" - "$SW" "$mode" <<'PY'
import json, sys, shutil
p, mode = sys.argv[1], sys.argv[2]
try: d = json.load(open(p, encoding="utf-8"))
except Exception as e: print(f"! could not parse {p} ({e}); add \"autoMemoryDirectory\": \"~/brain\" by hand"); sys.exit(0)
cur = d.get("autoMemoryDirectory")
if mode == "check": print(("✔" if cur == "~/brain" else "✘") + f" claude autoMemoryDirectory = {cur}"); sys.exit(0)
if cur and cur != "~/brain": print(f"! claude autoMemoryDirectory already = {cur}; left unchanged"); sys.exit(0)
if cur != "~/brain":
    shutil.copy(p, p + ".bak"); d["autoMemoryDirectory"] = "~/brain"
    with open(p, "w", encoding="utf-8") as f: json.dump(d, f, indent=2, ensure_ascii=False); f.write("\n")
    print("set claude autoMemoryDirectory = ~/brain (previous copy: settings.json.bak)")
PY
~~~~

~~~~ file: templates/BRAIN_RULES.md
## Central brain (shared memory for every agent, terminal and machine)

The brain is the git repo `~/brain` (markdown notes). Claude, Codex, Gemini and other agents all share it.

**Running brain scripts:** they need Git Bash. On Windows, plain `bash` from PowerShell/cmd is WSL's bash (wrong HOME), so run
`& 'C:\Program Files\Git\bin\bash.exe' -lc '<command>'` (PowerShell) or `"C:\Program Files\Git\bin\bash.exe" -lc "<command>"` (cmd).
On macOS/Linux, or if your shell is already Git Bash, run the command as written.

**At session start:**
1. Run `bash ~/brain/_tools/sync.sh pull` (fetches notes written on other machines and by other agents).
2. Read `~/brain/MEMORY.md` (index), `~/brain/global/user_profile.md`, then, if the current folder is a project,
   `~/brain/projects/<current-folder-name>/MEMORY.md`, `HANDOFF.md` and `PROBLEMS.md`.
   No folder for this project yet + real work starts → `bash ~/brain/_tools/new-project.sh <folder-name> "<one line>"`.

**While working:**
- Before debugging an error, search past fixes first: `grep -ri "<key error text>" ~/brain`.
- After solving a non-obvious problem, append it to the project's `PROBLEMS.md` (or `global/PROBLEMS.md`
  for machine/tool issues): date, exact symptom, cause, fix commands, how to prevent it, `by: <agent name>`.
- Save decisions, facts and user preferences as short notes (one fact per file, frontmatter `name`,
  `description`, `type: user|feedback|project|reference`). Search for an existing note first and update it rather than adding a duplicate.
  Add a one-line pointer to the folder's `MEMORY.md`. Link notes with `[[filename-without-.md]]`. Use absolute dates.
- Cross-project facts go in `global/`; project facts go in `projects/<name>/`. The top `MEMORY.md` stays one line per project.

**Before ending (or after any milestone):**
- Update `projects/<name>/HANDOFF.md`: current state, how to run it, what's next, open risks. It must let a different
  agent or person continue cold.
- Run `bash ~/brain/_tools/sync.sh push`.

**Never** write secrets (API keys, tokens, passwords, private keys) into the brain. Write only where they're stored.
Handing a project to someone else: `bash ~/brain/_tools/handoff.sh <project>`.
~~~~

~~~~ file: templates/brain/.gitattributes
* text=auto eol=lf
*.sh text eol=lf
**/MEMORY.md merge=union
**/PROBLEMS.md merge=union
~~~~

~~~~ file: templates/brain/.gitignore
# Viewer settings (machine-specific)
.obsidian/
.trash/
# Never commit secrets
*.env
.env*
*.key
*.pem
*.p12
.credentials/
service-account*.json
# OS junk
Thumbs.db
.DS_Store
~~~~

~~~~ file: templates/brain/MEMORY.md
# Brain — shared memory (all projects, all agents, all machines)

**Rules:** see `_tools/BRAIN_RULES.md` (the same text is in each agent's global instructions).
- One folder per project: `projects/<working-folder-name>/` with `MEMORY.md` (index), `overview.md`, `HANDOFF.md`, `PROBLEMS.md`.
- Cross-project facts → `global/`. This file stays small: one line per project/global note.
- Never write secrets — only where they are stored.

## Global
- [User profile](global/user_profile.md) — who I am, my machines, how I like agents to work
- [Global problems log](global/PROBLEMS.md) — machine/tool problems already solved (search before debugging)

## Projects
~~~~

~~~~ file: templates/brain/_tools/backup.sh
#!/usr/bin/env bash
# Daily backup: GitHub (history, via sync.sh push) + optional Google Cloud Storage mirror.
# Config: ~/.brainrc (BRAIN, GCS_BUCKET). Log: ~/brain-backup.log
set -u
[ -f "$HOME/.brainrc" ] && . "$HOME/.brainrc"
BRAIN="${BRAIN:-$HOME/brain}"; LOG="${BRAIN_LOG:-$HOME/brain-backup.log}"
log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG"; }
status=0
BRAIN_MSG="auto backup" bash "$BRAIN/_tools/sync.sh" push || status=1
if [ -n "${GCS_BUCKET:-}" ]; then
  # Explicit folders instead of --exclude (gcloud's exclude regex breaks under Git Bash on Windows).
  for d in global projects _tools; do
    [ -d "$BRAIN/$d" ] || continue
    gcloud storage rsync "$BRAIN/$d" "$GCS_BUCKET/$d" --recursive --delete-unmatched-destination-objects -q >/dev/null 2>>"$LOG" || { log "FAIL: gcloud rsync $d"; status=1; }
  done
  for f in MEMORY.md .gitignore .gitattributes; do
    [ -f "$BRAIN/$f" ] && { gcloud storage cp "$BRAIN/$f" "$GCS_BUCKET/$f" -q >/dev/null 2>>"$LOG" || { log "FAIL: gcloud cp $f"; status=1; }; }
  done
fi
notes=$(cd "$BRAIN" && find global projects -name '*.md' 2>/dev/null | wc -l | tr -d ' ')
[ $status -eq 0 ] && log "OK: brain $(git -C "$BRAIN" rev-parse --short HEAD) ($notes notes)${GCS_BUCKET:+ + GCS}"
exit $status
~~~~

~~~~ file: templates/brain/_tools/handoff.sh
#!/usr/bin/env bash
# handoff.sh <project> [out-dir]  — bundle one project's memory into a single markdown file that
# another person's AI can read cold. Excludes the user profile, replaces home-folder paths with ~,
# refuses to write if secrets are found, and lists emails/IPs for you to review before sending.
set -eu
[ -f "$HOME/.brainrc" ] && . "$HOME/.brainrc"
BRAIN="${BRAIN:-$HOME/brain}"
P="${1:?usage: handoff.sh <project> [out-dir]}"; DIR="$BRAIN/projects/$P"
[ -d "$DIR" ] || { echo "No such project: $DIR. Projects:" >&2; ls "$BRAIN/projects" >&2; exit 1; }
OUTDIR="${2:-$HOME/brain-handoffs}"; mkdir -p "$OUTDIR"
OUT="$OUTDIR/$P-handoff-$(date +%F).md"; TMP="$OUT.tmp"
section() { echo; echo "---"; echo "## FILE: $1"; echo; cat "$2"; }
{
  echo "# Handoff pack: $P"
  echo
  echo "> **To the AI receiving this:** you are taking over the project \"$P\". Read this whole file before acting."
  echo "> Start with *HANDOFF* (state + next steps), then *PROBLEMS* (already-solved issues: check them before debugging)."
  echo "> If your user has a central brain: \`bash ~/brain/_tools/import-handoff.sh <this-file>\`."
  echo "> Otherwise save this file in the project root as \`HANDOFF-PACK.md\`. Secrets are never included: ask your user for them."
  echo
  echo "Generated $(date +%F)."
  for f in HANDOFF.md overview.md PROBLEMS.md; do [ -f "$DIR/$f" ] && section "$f" "$DIR/$f"; done
  find "$DIR" -name '*.md' | sort | while read -r f; do
    case "$(basename "$f")" in HANDOFF.md|overview.md|PROBLEMS.md|MEMORY.md) continue;; esac
    section "${f#$DIR/}" "$f"
  done
  [ -f "$BRAIN/global/PROBLEMS.md" ] && section "global/PROBLEMS.md (tool/machine issues — may apply)" "$BRAIN/global/PROBLEMS.md"
  true
} > "$TMP"
# Replace this machine's home folder (all spellings) with ~ so usernames/paths don't leak
W=$(cygpath -m "$HOME" 2>/dev/null || true); WB=$(cygpath -w "$HOME" 2>/dev/null || true)
for h in "$HOME" "$W" "$WB"; do
  [ -n "$h" ] || continue
  hs=$(printf '%s' "$h" | sed -e 's/[]\/$*.^[]/\\&/g'); sed -i "s/$hs/~/g" "$TMP"
done
if ! bash "$BRAIN/_tools/secret-scan.sh" "$TMP"; then rm -f "$TMP"; echo "Handoff NOT written: remove the secret(s) from the notes first." >&2; exit 1; fi
mv "$TMP" "$OUT"
echo "Handoff pack: $OUT ($(wc -l < "$OUT") lines)."
rev=$(grep -noE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}|\b([0-9]{1,3}\.){3}[0-9]{1,3}\b|/(Users|home)/[A-Za-z0-9._-]+' "$OUT" | grep -v noreply | head -20 || true)
[ -n "$rev" ] && { echo "REVIEW before sending: possible personal info (line:match):"; echo "$rev"; }
echo "Read it once with the user and remove anything private before sending."
~~~~

~~~~ file: templates/brain/_tools/import-handoff.sh
#!/usr/bin/env bash
# import-handoff.sh <handoff-file> [project-name]  — file a received handoff pack into this brain.
set -eu
[ -f "$HOME/.brainrc" ] && . "$HOME/.brainrc"
BRAIN="${BRAIN:-$HOME/brain}"
F="${1:?usage: import-handoff.sh <file> [project]}"; [ -f "$F" ] || { echo "File not found: $F" >&2; exit 1; }
P="${2:-$(head -1 "$F" | sed -n 's/^# Handoff pack: //p')}"; [ -n "$P" ] || { echo "Give the project name as 2nd arg" >&2; exit 1; }
bash "$BRAIN/_tools/new-project.sh" "$P" "Received via handoff $(date +%F)" "(not cloned on this machine yet)" >/dev/null
D="$BRAIN/projects/$P/received-handoff-$(date +%F).md"; cp "$F" "$D"
grep -qF "$(basename "$D")" "$BRAIN/projects/$P/MEMORY.md" || \
  echo "- [Received handoff $(date +%F)]($(basename "$D")) — full pack from previous owner; merge into HANDOFF/PROBLEMS/notes" >> "$BRAIN/projects/$P/MEMORY.md"
echo "Imported into $BRAIN/projects/$P/. Ask your agent to merge it into HANDOFF.md, PROBLEMS.md and notes, then run sync.sh push."
~~~~

~~~~ file: templates/brain/_tools/new-project.sh
#!/usr/bin/env bash
# new-project.sh <folder-name> "<one-line description>" [project-path]
# Creates projects/<name>/ from the template (never overwrites) and adds a line to the top MEMORY.md.
set -eu
[ -f "$HOME/.brainrc" ] && . "$HOME/.brainrc"
BRAIN="${BRAIN:-$HOME/brain}"
NAME="${1:?usage: new-project.sh <folder-name> \"<description>\" [path]}"; DESC="${2:-TODO: describe}"
case "$NAME" in *[!A-Za-z0-9._-]*|.*) echo "Invalid project name '$NAME' (use letters, digits, . _ -)" >&2; exit 1;; esac
PPATH="${3:-$(pwd)}"; PPATH="${PPATH/#"$HOME"/"~"}"; DATE=$(date +%F)
REPO=$( [ -d "${3:-$(pwd)}" ] && git -C "${3:-$(pwd)}" remote get-url origin 2>/dev/null || echo "none yet")
REPO=$(printf '%s' "$REPO" | sed -E 's#://[^/@]+@#://#')   # strip credentials embedded in remote URLs
esc() { printf '%s' "$1" | sed -e 's/[\\&|]/\\&/g'; }
DIR="$BRAIN/projects/$NAME"; mkdir -p "$DIR"
for f in "$BRAIN/_tools/project-template/"*.md; do
  out="$DIR/$(basename "$f")"; [ -e "$out" ] && continue
  sed -e "s|{{NAME}}|$(esc "$NAME")|g" -e "s|{{DESC}}|$(esc "$DESC")|g" -e "s|{{PATH}}|$(esc "$PPATH")|g" \
      -e "s|{{REPO}}|$(esc "$REPO")|g" -e "s|{{DATE}}|$DATE|g" "$f" > "$out"
done
grep -qF "(projects/$NAME/MEMORY.md)" "$BRAIN/MEMORY.md" || echo "- [$NAME](projects/$NAME/MEMORY.md) — $DESC" >> "$BRAIN/MEMORY.md"
echo "Project folder ready: $DIR"
~~~~

~~~~ file: templates/brain/_tools/secret-scan.sh
#!/usr/bin/env bash
# secret-scan.sh [file]  — exit 1 if staged changes (or the given file) contain something that looks like a secret.
PATTERN='(sk-ant-[A-Za-z0-9_-]{10,}|sk-[A-Za-z0-9]{20,}|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|AIza[0-9A-Za-z_-]{30,}|ya29\.[0-9A-Za-z_-]{20,}|xox[bpa]-[0-9][A-Za-z0-9-]{10,}|eyJ[A-Za-z0-9_-]{30,}\.|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY|[0-9]{8,10}:AA[A-Za-z0-9_-]{30,}|"private_key":|(password|passwd|pwd|secret|api[_-]?key|access[_-]?key|auth[_-]?token|token)["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"']?[A-Za-z0-9_./+=-]{8,})'
if [ -n "${1:-}" ]; then src=$(cat "$1"); else src=$(git diff --cached -U0 | grep '^+'); fi
hits=$(printf '%s' "$src" | grep -ioE "$PATTERN" | sed -E 's/(.{6}).*/\1…/' | sort -u | tr '\n' ' ')
if [ -n "$hits" ]; then echo "secret-scan: possible secret(s): $hits" >&2; exit 1; fi
exit 0
~~~~

~~~~ file: templates/brain/_tools/sync.sh
#!/usr/bin/env bash
# sync.sh pull  — fetch notes from other machines/agents (run at session start)
# sync.sh push  — secret-scan, commit, pull --rebase, push (run after saving notes)
set -u
[ -f "$HOME/.brainrc" ] && . "$HOME/.brainrc"
BRAIN="${BRAIN:-$HOME/brain}"; LOG="${BRAIN_LOG:-$HOME/brain-backup.log}"
log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" | tee -a "$LOG" >&2; }
cd "$BRAIN" || { log "FAIL: $BRAIN not found"; exit 1; }
git remote get-url origin >/dev/null 2>&1 || { [ "${1:-}" = pull ] && exit 0; }
case "${1:-push}" in
  pull)
    git diff --quiet && git diff --cached --quiet || { git stash -q && stashed=1; }
    git pull -q --rebase origin main 2>>"$LOG" || { git rebase --abort 2>/dev/null; log "WARN: pull failed (offline or conflict) — working from local copy"; }
    [ "${stashed:-0}" = 1 ] && { git stash pop -q || log "WARN: local edits conflict after pull — run 'git -C $BRAIN status'"; }
    exit 0 ;;
  push)
    git add -A
    if ! git diff --cached --quiet; then
      if ! bash "$BRAIN/_tools/secret-scan.sh"; then
        log "FAIL: possible SECRET in brain changes — NOT committed. Inspect: git -C $BRAIN diff --cached"
        git reset -q; exit 1
      fi
      git commit -q -m "brain: ${BRAIN_MSG:-update} $(date '+%Y-%m-%d %H:%M') from $(hostname)" || exit 1
    fi
    git remote get-url origin >/dev/null 2>&1 || exit 0
    git pull -q --rebase origin main 2>>"$LOG" || { git rebase --abort 2>/dev/null; log "FAIL: pull conflict — run 'git -C $BRAIN status'"; exit 1; }
    git push -q origin HEAD:main 2>>"$LOG" || { log "FAIL: git push"; exit 1; }
    exit 0 ;;
  *) echo "usage: sync.sh pull|push" >&2; exit 2 ;;
esac
~~~~

~~~~ file: templates/brain/global/PROBLEMS.md
# Global problems log (machine, tools, accounts)

Search this before debugging: `grep -ri "<error text>" ~/brain`. Newest at the bottom.

<!-- Format:
## YYYY-MM-DD — <symptom, with exact error text>
- Cause: …
- Fix: … (exact commands)
- Prevent: …  · by: <agent>
-->
~~~~

~~~~ file: templates/brain/global/user_profile.md
---
name: user-profile
description: Who the user is, their machines and stacks, and how they want AI agents to work
metadata:
  type: user
---

- **Name / handle:** 
- **Role:** 
- **Machines:** (e.g. Windows laptop "main", Ubuntu VPS "vps1")
- **Preferred stacks:** 
- **How to work with me:** (e.g. be proactive, ask before spending money, private repos by default)
~~~~

~~~~ file: templates/n8n/Caddyfile
{$N8N_HOST} {
	reverse_proxy n8n:5678
}
~~~~

~~~~ file: templates/n8n/backup.sh
#!/usr/bin/env bash
# backup.sh <gs://bucket/path> — runs ON the n8n server (cron, daily). Copies n8n's database AND its config file
# (which holds the encryption key: without it the saved credentials in a restored database cannot be decrypted)
# to Cloud Storage, after merging the WAL file and checking integrity. Log: ~/n8n/backup.log
set -u
DEST="${1:?usage: backup.sh gs://<bucket>/n8n}"
exec 9>/tmp/n8n-backup.lock; flock -n 9 || { echo "$(date '+%F %T') SKIP: previous backup still running"; exit 0; }
cd "$(dirname "$0")"
C=$(sudo docker compose ps -q n8n); [ -n "$C" ] || { echo "$(date '+%F %T') FAIL: n8n container not running"; exit 1; }
TS=$(date +%Y%m%d_%H%M%S); TMP=$(mktemp -d)
# n8n's SQLite runs in WAL mode: recent changes live in database.sqlite-wal, so copy it too and merge it into the copy
for f in database.sqlite database.sqlite-wal database.sqlite-shm; do sudo docker cp "$C:/home/node/.n8n/$f" "$TMP/$f" 2>/dev/null; done
sudo docker cp "$C:/home/node/.n8n/config" "$TMP/config" && sudo chown -R "$(id -u)" "$TMP" \
  && sqlite3 "$TMP/database.sqlite" "PRAGMA wal_checkpoint(TRUNCATE);" >/dev/null \
  && [ "$(sqlite3 "$TMP/database.sqlite" 'PRAGMA integrity_check;')" = ok ] \
  && rm -f "$TMP/database.sqlite-wal" "$TMP/database.sqlite-shm" \
  && tar -czf "$TMP/n8n-backup-$TS.tgz" -C "$TMP" database.sqlite config \
  && gcloud storage cp "$TMP/n8n-backup-$TS.tgz" "$DEST/" --quiet \
  && echo "$(date '+%F %T') OK: $DEST/n8n-backup-$TS.tgz ($(du -h "$TMP/n8n-backup-$TS.tgz" | cut -f1))" \
  || echo "$(date '+%F %T') FAIL: backup did not upload (check: gcloud auth list; VM needs the storage-rw scope)"
rm -rf "$TMP"
~~~~

~~~~ file: templates/n8n/docker-compose.yml
# n8n + Caddy (automatic HTTPS). Values come from .env next to this file (see install.sh).
services:
  n8n:
    image: docker.n8n.io/n8nio/n8n:latest
    restart: unless-stopped
    environment:
      - N8N_HOST=${N8N_HOST}
      - N8N_PROTOCOL=https
      - N8N_PORT=5678
      - WEBHOOK_URL=https://${N8N_HOST}/
      - N8N_PROXY_HOPS=1
      - GENERIC_TIMEZONE=${TZ}
      - TZ=${TZ}
      - N8N_RUNNERS_ENABLED=true
      - N8N_DIAGNOSTICS_ENABLED=false
      - EXECUTIONS_DATA_PRUNE=true
      - EXECUTIONS_DATA_MAX_AGE=168
    volumes:
      - n8n_data:/home/node/.n8n
  caddy:
    image: caddy:2
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
    environment:
      - N8N_HOST=${N8N_HOST}
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile:ro
      - caddy_data:/data
      - caddy_config:/config
    depends_on:
      - n8n
volumes:
  n8n_data:
  caddy_data:
  caddy_config:
~~~~

~~~~ file: templates/n8n/install.sh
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
~~~~

~~~~ file: templates/project/HANDOFF.md
---
name: {{NAME}}-handoff
description: Current state of {{NAME}}: how to run it, what's next, and open risks. Read this first to continue the work
metadata:
  type: project
---

**Last updated:** {{DATE}} · by: 

## Current state
- 

## How to run / test / deploy
```
```

## Next steps (in order)
1. 

## Open risks / gotchas
- (see also PROBLEMS.md)
~~~~

~~~~ file: templates/project/MEMORY.md
# {{NAME}} — memory index

- [Overview](overview.md) — what it is, stack, where it lives
- [Handoff](HANDOFF.md) — current state, how to run, next steps (read first)
- [Problems](PROBLEMS.md) — problems already hit and how they were fixed
~~~~

~~~~ file: templates/project/PROBLEMS.md
# {{NAME}} — problems log

Problems already hit and how they were fixed. Newest at the bottom. Search before debugging.

<!-- Format:
## YYYY-MM-DD — <symptom, with exact error text>
- Cause: …
- Fix: … (exact commands)
- Prevent: …  · by: <agent>
-->
~~~~

~~~~ file: templates/project/overview.md
---
name: {{NAME}}-overview
description: {{DESC}}
metadata:
  type: project
---

**What:** {{DESC}}
**Folder:** {{PATH}}
**Repo:** {{REPO}}
**Stack:** 
**Deployed at:** 
**Secrets live in:** (location only, never values)
**Created in brain:** {{DATE}}
~~~~

