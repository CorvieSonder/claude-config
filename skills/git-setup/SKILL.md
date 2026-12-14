---
name: git-setup
description: Put a new or existing folder under git the safe way, or check an existing repo, following the global CLAUDE.md project rules: refuses inside a git-annex repo, handles nested repos, proposes .gitignore and .gitattributes, applies the NTFS settings for projects used from Linux and Windows, flags large files, secrets and Windows-unsafe names. Use when the user says git-setup, start git, put this under git, init a repo, check this repo, or when new-project hands over.
---

# git-setup

Global skill. Works on Linux and in Git Bash on Windows. Modes: **new** (empty folder from `new-project`), **adopt** (existing folder without git), **check** (existing repo: report and propose fixes only).

## 1. Report (read-only)
Run: `bash ~/.claude/skills/git-setup/check.sh FOLDER`
Do not run it on huge media folders or a whole drive; ask first if the folder may hold many thousands of files.
For a folder that will be used from Windows but is checked on Linux before moving, set `GIT_SETUP_CHECK_WINDOWS=1`.

## 2. Stop conditions
- `STOP: inside a git-annex repo`: refuse; projects never live inside an annex (global CLAUDE.md). Suggest a location outside.
- Inside another git repo and **not ignored** there: ask whether to add it to the parent's `.gitignore` (that is a change in the parent repo: approval needed) or choose another location. No submodules unless the user asks.
- Automounter path (`/run/media/...`): say so; the project's Claude memory and any absolute paths will break when the mount path changes.

## 3. Propose one plan, ask once
- `.gitignore`: start from `templates/gitignore`, add entries for the detected stack (build output, caches). Existing file: merge, never remove a user's entry.
- `.gitattributes`: start from `templates/gitattributes`. Existing file: merge; show changed lines.
- NTFS (`NTFS rules apply: yes`), repo config: `core.autocrlf=false`, `core.fileMode=false`, `core.ignorecase=true`, `core.symlinks=false`. Both OSes read the same `.git/config`, so set them once.
- Large files: per file, either ignore (stays in the project) or move to the project's `ProjectFiles` folder (only for files the tag system should reach; global CLAUDE.md). Never move files without approval.
- Secret-like files: ignore them. If already committed (check mode), say so plainly and stop; removing them from history needs the user.
- Windows-unsafe names, case collisions, long paths (NTFS projects): list them with proposed new names; rename only with approval (dry-run list first).
- Symlinks in an NTFS project: propose ignoring or replacing them.
- Existing repo whose index holds CRLF files, after adding `.gitattributes`: `git add --renormalize .` only with approval and a clean tree; show `git status` after.

## 4. Apply (after approval)
- New or adopt: `git init -b main`, then write the files and config.
- Check mode: apply only the approved fixes.
- Executable scripts on NTFS: `git update-index --chmod=+x FILE` after the first `git add`.

## 5. Verify
- `git status --short -uall | head -40` (what will be tracked) and `git status --short --ignored | head -40` (secrets, logs, `_files` ignored).
- `git check-attr -a -- <a sample text file>`; for existing repos `git ls-files --eol | grep -c 'i/crlf'` should be 0.
- Run `check.sh` again; report what is left.

## 6. Commit and hosting
- First commit only with the user's approval (global CLAUDE.md, GitHub rules). Message e.g. `Initial commit`, plus the attribution line.
- No remote. Hosting follows the global "Git hosting" rules (ask, private repo, each push approved).
