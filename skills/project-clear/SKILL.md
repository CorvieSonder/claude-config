---
name: project-clear
description: End-of-session wrap-up for any long-running project so /clear loses nothing. Writes the last-session note, updates the TODO, commits only under the project's standing approval. Use when the user says project-clear, wrap up, end the session, save state, or is about to /clear.
---

# project-clear

Global skill. Writes exactly what `project-resume` reads. Works on Linux and in Git Bash on Windows.
If `.claude/project-session.md` exists, read it first: its `note:`/`todo:` paths replace the defaults (`docs/last-session.md`, `TODO.md`) and its `## Clear` section adds steps. Format: see the `project-resume` skill.
`{host}` in the `note:` path means this machine's name (`uname -n`).

## 1. Gather state (read-only)
- `git status --short` and `git log --oneline -10`.
- Anything this session started that is still running: background tasks, mounts (Linux: `findmnt -t fuse`), servers, systemd user units or timers, scheduled jobs. Note their log locations; logs belong in the project's `logs/` folder (git-ignored).

## 2. Write the note (overwrite)
Short, absolute dates (YYYY-MM-DD):

```markdown
# Last session: YYYY-MM-DD

## Done
- ...

## Left open
- ... (running services, mounts, background jobs and their log paths; "none" if none)

## Next step
- one concrete step
```

## 3. Update the TODO
- Delete finished items (git history keeps them).
- Add new open items under the right heading as `- [ ] ...`; keep the existing structure.
- Create the note or TODO file if missing; mention that they are new (untracked).

## 4. Commit
- Commit the note, the TODO and modified **tracked** files only if the project's `CLAUDE.md` grants a standing approval for the clear-skill commit; otherwise ask first.
- Untracked files, and anything that could hold a secret: always ask.
- Message: `Session wrap-up YYYY-MM-DD`, plus the attribution line.
- Push only if the project's `CLAUDE.md` grants a standing push approval, and only within its conditions (e.g. named remote, repo still private); otherwise **never push**.
- Not a git repo: skip, and say so.

### Merge request (push rejected, or branches diverged)
- Never force-push, rebase or merge on your own.
- `git fetch origin`, then dry-run: `git merge-tree --write-tree --name-only HEAD @{u}`.
- Show the user the incoming commits, the conflicting files and a proposed resolution for each.
- After approval: `git merge @{u}`, resolve as approved, run the project's checks, commit, then push under the project's push rules.

## 5. Report
- Tell the user it is safe to `/clear`.
- List services, mounts or jobs still running (or "none").
