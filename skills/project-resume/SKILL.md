---
name: project-resume
description: Resume any long-running project after /clear or in a new session. Runs one cheap read-only status script (last-session note, git state, drift since the note, open TODO items, project extras), summarizes, and proposes a next step. Use when the user says project-resume, resume, where were we, pick up where we left off, or starts a fresh session in a project that has docs/last-session.md or TODO.md.
---

# project-resume

Global skill. Reads exactly what `project-clear` writes. Works on Linux and in Git Bash on Windows.

## Per-project extension (optional)
- `.claude/project-session.md`: project-specific settings and instructions for both session skills. Format:
  ```markdown
  # Session settings (project-resume, project-clear)
  note: docs/last-session.md
  todo: TODO.md

  ## Resume
  - extra steps or things to report

  ## Clear
  - extra things to check, record or commit
  ```
  `note:` and `todo:` lines are optional (defaults shown). The sections are plain instructions; they add to the steps below and win where they conflict, but never loosen the global CLAUDE.md rules.
- `.claude/status.sh`: project-specific status lines (counts, mounts, services). Read-only, cheap, bash. Run automatically by the status script.
- No project skill may be named `project-resume` or `project-clear` (a personal skill hides a project skill of the same name). A project that needs truly different behavior keeps its own skill under another name and says so in the extension file.

## Steps
0. If the branch tracks `origin`, run `git pull --ff-only` first. Do the same whenever the user asks for a pull.
   - It fails: change nothing, report why, continue with step 1. If the branches diverged, follow "Merge request" in `project-clear`.
   - It changed `CLAUDE.md` or `.claude/`: say so and re-read them.
1. From the project folder, run this and nothing else to gather state:
   `bash ~/.claude/skills/project-resume/status.sh`
   If it reports an extension file, read that file (it is short) and follow its `## Resume` section.
   Never read raw results, logs or large files into the conversation.
2. Summarize in a few bullets: what was done last, what is left open (incl. running services, mounts, background jobs), the current milestone or goal.
   - If commits were made since the note, say so: the files and git history win over the note.
   - If there is no note and no TODO: say so, and offer to create them at the end of this session with `project-clear`.
3. Propose the single most sensible next step plus at most two alternatives, each with a rough token estimate (about 10k tokens = 1% of usage).
4. Act only after the user approves. The SOFA session question from the global CLAUDE.md still applies.
