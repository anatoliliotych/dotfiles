#!/bin/bash
# Claude Code status line: session token count + git branch (if present)

input=$(cat)

total_input=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
total_output=$(echo "$input" | jq -r '.context_window.total_output_tokens // 0')
tokens=$((total_input + total_output))

cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd')
branch=$(git -C "$cwd" --no-optional-locks branch --show-current 2>/dev/null)

CYAN='\033[36m'
YELLOW='\033[33m'
RESET='\033[0m'

if [ "$tokens" -lt 1000 ]; then
  display="${tokens}"
else
  display=$(awk -v t="$tokens" 'BEGIN { printf "%.1fk", t/1000 }')
fi

printf "${CYAN}%s tok${RESET}" "$display"
if [ -n "$branch" ]; then
  printf " ${YELLOW}%s${RESET}" "$branch"
fi
