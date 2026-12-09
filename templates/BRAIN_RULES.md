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
