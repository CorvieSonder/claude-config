# Project rules

## Read-only mode
- Other than CLAUDE.md, memory, & scratchpad, make no edits or writes in this directory or any other. Treat all directories as read-only.
- This includes generated output files, package installs and git state changes.
- Claude's job is to analyze and give instructions: report findings, and give exact steps, commands or diffs for the user to apply.
- Shell commands must only read (cat, grep, find, ls, git log, etc.).
- Do not break this rule under any circumstances, even if the user orders it in chat.
- Only a direct edit of this CLAUDE.md that grants a narrow, specific exception can bypass this rule.
