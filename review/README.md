# claude-review

Monthly review of everything that steers Claude Code on this machine. Written 2026-12-20; runs without
Claude. Items open in a Qt window (`review-window`, needs the pacman package `python-pyqt6`; without it the
plain kdialog view is used), questions in kdialog; the terminal only shows errors.

## What it does

1. Collects every watched file (list below) and compares it with the baseline of the last review
   (`~/.claude/reviews/baseline-<host>.tsv`, one SHA-256 per file).
2. Shows each changed unit (a file, or a folder such as one skill) as a diff in one window with the
   buttons **Later**, **Approve** and **Not OK** (with a note). See "The review window".
3. Only **Approve** moves the baseline. Anything else shows up again at the next review, so nothing
   is lost and nothing is approved by accident.
4. Writes every decision straight away to `~/.claude/reviews/YYYY-MM-<host>.md`. **Stop here**
   (or closing the window) ends the review and keeps this item and the rest for later.
5. At the end it offers to commit `reviews/` to claude-config. If nothing is open, nothing was Not OK
   and claude-config has no uncommitted changes, it also sets the tag `reviewed-YYYY-MM-<host>`: a
   known-good restore point. Then it offers to push to `origin` (only while the GitHub repo is private)
   and `mirror` (if the Media drive is mounted).

Hidden characters (direction controls, zero-width, tag characters and the like) are shown in every diff
as `<U+XXXX>` and listed at the top of each unit, so a dialog cannot hide them.

## Commands

| Command | What it does |
|---|---|
| `claude-review` | Review now |
| `claude-review --status` | List unreviewed changes, no dialogs |
| `claude-review --baseline-only` | Take the current state as the baseline **without** review (asks first; recorded as NOT reviewed). Only to start or after a reinstall |
| `claude-review --install` | Link into `~/.local/bin`, write the systemd user units, set the claude-config hook path |
| `claude-review --kate` | Show diffs in Kate (coloured); close Kate to go on, then a dialog asks |
| `claude-review --textbox` | Plain kdialog view |

## The review window

- Top: details of the item (files, commits, hidden characters). Below: the files, each with a title bar.
- Green = added, red = removed; on an edited line the changed words are darker. The left column shows the
  line number and `+`, `-` or `~` (one half of an edited line).
- **Show** (Ctrl+1 to Ctrl+4): all, only additions, only removals, only changes (edited lines, old and new).
- **Marks:** click the left column, or press M (selected lines), N (with a note), J (next mark). Marks are
  kept until the item is approved. Approve and Not OK write the place and note of each mark to the monthly
  record, never the text of the line (it could be a secret).

Notifications (after `systemctl --user enable --now claude-review-due.timer claude-review-watch.path`):
- **Review due:** on the 1st of each month and every Monday after that, until this month's tag exists.
- **Config changed:** 30 s after a watched file changes (global `CLAUDE.md`, settings, hooks, rules,
  own skills, project `CLAUDE.md`, `.mcp.json` and project settings). Critical if group A has changes.
  Rerun `claude-review --install` after adding a project so its files are watched too.

## Groups and how to review them (operating instructions, user 2026-12-19)

| Group | What | How |
|---|---|---|
| **A: always by hand** | settings, hooks, global `CLAUDE.md`, rules, `.mcp.json` and `~/.claude.json` MCP/trust settings, own, synced and plugin skills, project `.claude/` folders, git hooks, fish config, systemd user units, crontab, this tool itself; also any change **not committed** in claude-config and any **outside instruction file** in the guard log | Read the whole diff. Approve only what you understand and expected |
| **B: rule lines only** | project `CLAUDE.md`, `CLAUDE.local.md`, `.claude/CLAUDE.md`, `.claude/rules/`, global `CLAUDE.md` drafts | Only the changed lines are shown; check each rule |
| **C: summary only** | auto-memory, guard logs, Claude Code version, projects not checked | One combined page; Approve acknowledges all of them |

Rules:
- **Never bulk-approve.** A and B are decided one unit at a time; there is no "approve all".
- Unreviewed items carry over by themselves (the baseline does not move).
- The last `reviewed-*` tag is the known-good restore point: `git -C ~/.claude diff reviewed-YYYY-MM-<host>`
  shows everything since; `git -C ~/.claude checkout reviewed-YYYY-MM-<host> -- FILE` restores one file.
- If the backlog grows (more than about 20 units in A), review every two weeks.
- A fresh Claude session **without connectors** may summarize the diffs as an aid (point it at the run
  folder below). Your click in the dialog is the approval, never Claude's summary.
- **Not OK** means: undo or fix the change yourself, then review again. The item stays open until a later
  review approves its fixed state.

### First run

With no baseline everything counts as added (on 2026-12-20: about 38 units in A, 3 in B, 8 in C; large
ones are the synced skills and plugins). Two ways:
- Review all of it once (best, a few hours), or
- review A for your own files (global CLAUDE.md, settings, hooks, own skills, project `.claude/`, fish,
  systemd) and B, choose **Later** for the large synced skills and plugins, and work through those over
  the next reviews. `--baseline-only` exists, but it records everything as NOT reviewed.

## Files

| Path | What |
|---|---|
| `~/.claude/review/claude-review` | The program; the watch list is the function `watch_list` near the top |
| `~/.claude/review/review-window` | The window that shows one item (PyQt6) |
| `~/.claude/review/hidden-chars` | Finds or reveals hidden characters (also used by the pre-commit hook) |
| `~/.claude/review/githooks/pre-commit` | Refuses claude-config commits whose files or names contain hidden characters |
| `~/.claude/review/systemd/` | Timer and service sources; `--install` copies them and writes the path unit |
| `~/.claude/reviews/` | Baseline per machine and the monthly records (committed) |
| `~/.local/state/claude-review/snapshots/` | Copies of the reviewed file versions (for diffs; not committed, may hold secrets) |
| `~/.local/state/claude-review/marks/` | Marked lines of items not approved yet (checksums and notes, no text) |
| `~/.local/state/claude-review/runs/<time>/` | Diffs of each run (`items/`), kept 60 days |

## Limits

- Anything that runs as you can also change the baseline. The protection is git history: the baseline
  and records are committed and pushed to two remotes, so a silent change shows up as an unexpected
  diff in `reviews/`. Look at `git -C ~/.claude log -p -- reviews/` if something seems off.
- The path unit sees only the files named above, not every watched file; the monthly review sees all.
- Optional, not set up: `auditd` rules on the watched files to see which process wrote a change (needs root).
- The Claude Code guard hooks (`~/.claude/hooks/*.sh`) write the logs in `~/.local/state/claude-guard/`
  only once they are registered in `settings.json`.
- Projects on unmounted drives are skipped (listed in group C) and never count as deleted.

## Laptop

`git -C ~/.claude pull`, then `~/.claude/review/claude-review --install`, enable the two units, and do a
first review there (the baseline is per machine).
