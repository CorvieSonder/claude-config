#!/usr/bin/env bash
# project-resume: read-only status. Run from inside the project.
# Works on Linux and in Git Bash on Windows. Prints the last-session note, git state,
# commits made since the note (drift), open TODO items, then .claude/status.sh if present.
set -u
root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$root" || exit 1

note=docs/last-session.md
todo=TODO.md
ext=.claude/project-session.md
if [[ -f $ext ]]; then
  v="$(sed -n 's/^note:[[:space:]]*//p' "$ext" | head -1)"; [[ -n $v ]] && note="$v"
  v="$(sed -n 's/^todo:[[:space:]]*//p' "$ext" | head -1)"; [[ -n $v ]] && todo="$v"
fi
note="${note//\{host\}/$(uname -n)}"

echo "== Project: $root"
[[ -f $ext ]] && echo "   extension file: $ext (read it)"
echo
echo "== Last session ($note) =="
if [[ -f $note ]]; then cat "$note"; else echo "(none yet)"; fi

echo
echo "== Git =="
if git rev-parse --git-dir >/dev/null 2>&1; then
  echo "branch:             $(git branch --show-current 2>/dev/null)"
  echo "last commit:        $(git log -1 --format='%h %ad %s' --date=short 2>/dev/null || echo none)"
  echo "uncommitted files:  $(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')"
  if git rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
    echo "unpushed commits:   $(git rev-list --count '@{u}..HEAD')"
  else
    echo "upstream:           none (local only)"
  fi
  nc="$(git log -1 --format=%H -- "$note" 2>/dev/null)"
  if [[ -n $nc ]]; then
    since="$(git rev-list --count "$nc..HEAD")"
    echo "commits since note: $since"
    [[ $since -gt 0 ]] && git log --oneline "$nc..HEAD" | head -10
  elif [[ -f $note ]]; then
    echo "note is not committed (drift unknown)"
  fi
else
  echo "(not a git repo)"
fi

echo
echo "== Open TODO items ($todo) =="
if [[ -f $todo ]]; then
  echo "open/done: $(grep -c '^[[:space:]]*- \[ \]' "$todo")/$(grep -ci '^[[:space:]]*- \[x\]' "$todo")"
  out="$(grep -E '^#|^[[:space:]]*- \[ \]' "$todo")"
  n="$(printf '%s\n' "$out" | wc -l | tr -d ' ')"
  # Long items are cut to 160 characters; the full text is in the TODO file.
  printf '%s\n' "$out" | head -60 | awk 'length($0) > 160 { $0 = substr($0, 1, 157) "..." } { print }'
  [[ $n -gt 60 ]] && echo "... ($((n - 60)) more lines; read $todo only if needed)"
else
  echo "(no $todo)"
fi

if [[ -f .claude/status.sh ]]; then
  echo
  echo "== Project status (.claude/status.sh) =="
  bash .claude/status.sh
fi
