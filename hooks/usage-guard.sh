#!/usr/bin/env bash
# Hook (PostToolUse, UserPromptSubmit): when the 5h or 7d window has less than
# 5% left, tell the agent to stop and use the handoff skill. Fires once per
# window; re-arms when the window's resets_at changes.
# Reads the cache written by statusline/statusline-command.sh.
cache="$HOME/.claude/usage-cache.json"
state="$HOME/.claude/usage-guard-state.json"
LIMIT=95  # percent used

command -v jq >/dev/null && [ -f "$cache" ] || exit 0

hit=""
for w in five seven; do
  used=$(jq -r ".${w}_used // empty" "$cache")
  reset=$(jq -r ".${w}_resets_at // empty" "$cache")
  [ -n "$used" ] || continue
  if awk "BEGIN{exit !($used > $LIMIT)}"; then
    last=$(jq -r ".${w} // empty" "$state" 2>/dev/null)
    [ "$last" = "$reset" ] && continue
    hit+="$w "
    tmp=$(jq -c --arg w "$w" --arg r "$reset" '.[$w]=$r' "$state" 2>/dev/null || jq -nc --arg w "$w" --arg r "$reset" '{($w):$r}')
    echo "$tmp" > "$state"
  fi
done

[ -n "$hit" ] || exit 0
jq -n --arg h "$hit" '{decision: "block", reason: ("Usage limit almost reached (less than 5% left in: " + $h + "window). Stop the current task now and use the handoff skill to write a handoff file.")}'
