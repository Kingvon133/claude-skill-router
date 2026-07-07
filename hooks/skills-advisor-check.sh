#!/usr/bin/env bash
# SessionStart hook: if the current project has no .claude/skills yet,
# inject context telling Claude to run agent-sort on the first task.
if [ ! -d ".claude/skills" ]; then
  cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"This project has no .claude/skills yet. When the user gives their first task, FIRST run the agent-sort skill: scan this repo for stack evidence, match it against the skill archive at $HOME/claude-skills-archive (read CATALOG.md), propose the DAILY skills to install, and on confirmation copy them into .claude/skills/ then remind the user to restart Claude Code. Use configure-ecc instead if the user prefers an interactive wizard."}}
EOF
fi
