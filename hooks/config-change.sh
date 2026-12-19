#!/usr/bin/env bash
# DRAFT (2026-12-19). Claude Code ConfigChange hook, installed as ~/.claude/hooks/config-change.sh.
# Fires when a settings file or a skill/command/agent file changes during a session.
#   bash config-change.sh         standard tier: log + desktop notification, the change takes effect
#   bash config-change.sh block   sensitive tier: also block the reload of project/local settings and
#                                 skills (takes effect only after a restart, i.e. after you looked at it)
# A blocked reload shows no message anywhere; the notification is the only sign.
# Changes to ~/.claude/settings.json (user_settings) are logged and notified, never blocked.
# Log: ~/.local/state/claude-guard/config.log. Needs jq.
set -u

mode="${1:-notify}"
input=$(cat)
get() { printf '%s' "$input" | jq -r --arg k "$1" '.[$k] // ""' 2>/dev/null; }

source_=$(get source)
file=$(get file_path)

block=no
if [ "$mode" = block ]; then
  case "$source_" in
    project_settings | local_settings | skills) block=yes ;;
  esac
fi

log_dir="${XDG_STATE_HOME:-$HOME/.local/state}/claude-guard"
mkdir -p "$log_dir"
printf '%s\t%s\t%s\t%s\t%s\n' "$(date -Iseconds)" "$source_" "$block" "$file" "${CLAUDE_PROJECT_DIR:-}" \
  >> "$log_dir/config.log"

if command -v notify-send >/dev/null 2>&1; then
  if [ "$block" = yes ]; then
    notify-send -u critical -a "Claude Code" "Config change blocked until restart" "$source_: $file"
  else
    notify-send -a "Claude Code" "Claude Code config changed" "$source_: $file"
  fi
fi

[ "$block" = yes ] && exit 2
exit 0
