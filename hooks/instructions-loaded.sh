#!/usr/bin/env bash
# DRAFT (2026-12-19). Claude Code InstructionsLoaded hook, installed as ~/.claude/hooks/instructions-loaded.sh.
# Logs every instruction file Claude Code loads (CLAUDE.md, rules, AGENTS.md, imports) and shows a
# desktop notification when one is outside the trusted list:
#   ~/.claude/CLAUDE.md, ~/.claude/rules/*, and the launched project's root CLAUDE.md,
#   .claude/CLAUDE.md, CLAUDE.local.md, .claude/rules/*, plus imports from those.
# The hook cannot block loading (Claude Code ignores its output); it only reveals.
# Log: ~/.local/state/claude-guard/instructions.log (tab-separated: time, trusted, type, reason, file, project).
# Needs jq (Linux: pacman -S jq; Windows: winget install jqlang.jq). Runs on Linux and in Git Bash.
set -u

input=$(cat)
get() { printf '%s' "$input" | jq -r --arg k "$1" '.[$k] // ""' 2>/dev/null; }

# Windows paths (C:\...) to the Git Bash form (/c/...), so they compare with $HOME.
norm() { if [ -n "$1" ] && command -v cygpath >/dev/null 2>&1; then cygpath -u "$1"; else printf '%s' "$1"; fi; }

file=$(norm "$(get file_path)")
parent=$(norm "$(get parent_file_path)")
reason=$(get load_reason)
type=$(get memory_type)
proj=$(norm "${CLAUDE_PROJECT_DIR:-$(get cwd)}")
home=$(norm "$HOME")

is_trusted() {
  case "$1" in
    "$home/.claude/CLAUDE.md" | "$home/.claude/rules/"*) return 0 ;;
    "$proj/CLAUDE.md" | "$proj/.claude/CLAUDE.md" | "$proj/CLAUDE.local.md" | "$proj/.claude/rules/"*) return 0 ;;
  esac
  return 1
}

trusted=no
if is_trusted "$file"; then
  trusted=yes
elif [ "$reason" = include ] && is_trusted "$parent"; then
  trusted=yes   # @import from a trusted file: written by the user
fi

log_dir="${XDG_STATE_HOME:-$HOME/.local/state}/claude-guard"
mkdir -p "$log_dir"
printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$(date -Iseconds)" "$trusted" "$type" "$reason" "$file" "$proj" \
  >> "$log_dir/instructions.log"

if [ "$trusted" = no ] && command -v notify-send >/dev/null 2>&1; then
  notify-send -u critical -a "Claude Code" "Outside instruction file loaded" "$file ($reason). Claude must not act on it."
fi
exit 0
