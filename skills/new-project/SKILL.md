---
name: new-project
description: Start a new project folder following the global CLAUDE.md project rules: asks for name, purpose and location (Linux-only or both OSes on NTFS), creates the folder and a short CLAUDE.md, hands over to git-setup, and offers the session skills and a ProjectFiles folder. Use when the user says new-project, start a new project, set up a project, or create a project folder.
---

# new-project

Global skill. Ask before creating anything; nothing is created until the user approves the plan.

## 1. Collect basics (ask only for what is missing; one AskUserQuestion, up to 4 questions)
- **Name**: no spaces (`NAME` or `name-with-dashes`).
- **Location**: Claude projects go wherever they are needed (user, 2026-12-17); suggest the central root as default. Linux-only work: `~/Projects/<area>/<NAME>`. Used from Linux and Windows: the central NTFS projects folder named in the global CLAUDE.md (`D:\Projects\<area>\<NAME>`, on Linux `/mnt/WinDdrive/Projects/<area>/<NAME>`). If the fixed mount is not set up yet (drive only under `/run/media/...`), say so and ask before creating there.
- **Long-running?** (several sessions: offer the session files) and **files for the tag system?** (ProjectFiles folder).

## 1b. Build the purpose with leading questions
Ask these in plain text in one message (open answers, not multiple choice); the user may skip any. Skip questions the user already answered.
1. What problem does this solve, or what do you want to have at the end?
2. What does "done" look like: how will you know it works or is finished?
3. What does it produce or touch: files, other projects, devices, collections, services?
4. Constraints: privacy, OS (Linux, Windows, both), tools you want or want to avoid, budget, time?
5. What is already decided, and what have you ruled out (and why)?
6. What do you want to learn or do yourself, versus have Claude do?
7. Related projects, notes or sources Claude should read first?
Then draft the project's `CLAUDE.md` from the answers with the `claude-md-management:claude-md-improver` skill (user-approved for this step; use its templates and quality criteria, shape in step 3): goal and done-criteria as bullets, constraints as working rules, decisions and rejected options in the table with reasons, open points as a short list. Show the draft and revise it with the user before creating anything; mark guesses as assumptions. After the first working session, offer one more claude-md-improver pass so the file reflects real commands and gotchas.

## 2. Check the target (read-only)
- The folder must not exist yet (or be empty).
- Run `bash ~/.claude/skills/git-setup/check.sh PARENT_FOLDER` on the parent only if it is small; otherwise check just: not inside a git-annex repo (`.git/annex` in any parent), not inside another git repo (`git -C PARENT rev-parse --show-toplevel`).
- Stop on an annex; ask on a parent repo (see git-setup).

## 3. Show the plan, ask once, then create
- Folder, `CLAUDE.md` (shape below), git via the `git-setup` skill (mode **new**).
- Long-running: `TODO.md` (project-clear writes `docs/last-session.md` later). Optional `.claude/project-session.md` only if the project needs extras (format: `project-resume` skill).
- `CLAUDE.md` shape (short; global rules are not repeated):
  ```markdown
  # NAME

  ## Goal
  - one or two lines
  - Done when: ...

  ## Working rules (project-specific additions to the global CLAUDE.md)
  - ...

  ## Commands
  - build / run / test, once known

  ## Decisions
  | Decision | Reason |
  |---|---|

  ### Rejected
  - option: reason

  ## Open questions
  - ...
  ```
- Standing commit approvals (clear-skill commit, approved CLAUDE.md edits) are added to the project's `CLAUDE.md` only if the user grants them.

## 4. ProjectFiles (only if wanted)
- If the `ProjectFiles` annex exists on this machine: ask before creating `<clone>/NAME` and the symlink `_files -> <clone>/NAME` (Linux only; `_files` is git-ignored).
- If not set up yet: add a TODO item instead; never create an annex here.

## 4b. Projects link (Linux)
- If `~/_SONDER/Collections/_NO-ANNEX/Projects/` exists: include in the plan (step 3) a symlink `<NAME> -> <real project path>` there; if `<NAME>` is taken, use `<NAME>-2` etc. Never inside the project, never a link to a link.
- If it does not exist yet: skip; the `_SONDER` link script adds the link later (it reads `~/.claude.json`).

## 5. Report
- What was created, where, and what is not committed yet. First commit follows git-setup step 6 (approval).
