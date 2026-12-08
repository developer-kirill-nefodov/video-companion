#!/usr/bin/env bash
# Checks the files in this folder: both limits are set and the helper cannot start other agents.
set -u
cd "$(dirname "$0")/.."
pass=0; fail=0
check() { if eval "$2"; then echo "ok   $1"; pass=$((pass+1)); else echo "FAIL $1"; fail=$((fail+1)); fi; }

s=.claude/settings.json
a=.claude/agents/researcher.md
check "settings.json is valid JSON"                 "jq -e . $s >/dev/null"
check "spawn depth is 1 (helpers can't start helpers)" "[ \"\$(jq -r '.env.CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH' $s)\" = 1 ]"
check "concurrent helpers capped (a positive number)"  "jq -r '.env.CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS' $s | grep -Eq '^[1-9][0-9]*$'"
fm=$(awk 'NR==1&&/^---$/{f=1;next} f&&/^---$/{exit} f' "$a")
check "researcher has frontmatter with a name"       "grep -q '^name: researcher' <<<\"\$fm\""
check "researcher: Agent is in disallowedTools"      "grep -Eq '^disallowedTools:.*\\bAgent\\b' <<<\"\$fm\""
check "researcher: Agent is not in tools"            "! grep -Eq '^tools:.*\\bAgent\\b' <<<\"\$fm\""

echo; echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
