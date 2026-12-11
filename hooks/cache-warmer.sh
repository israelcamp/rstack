#!/usr/bin/env bash
# Keep the prompt cache of an open Claude Code session warm.
# Hook (SessionStart, UserPromptSubmit, Stop) plus a background watcher, one per
# Rex pane. When the 1h cache has less than 20 min left, the watcher types
# "say only hi" into the pane. It only pings when:
#   - a real prompt was sent since the session started or was cleared,
#   - that prompt was less than 3 h ago,
#   - Claude is not mid-turn and the input box is empty.
# Reads the expiry the status line writes to ~/.claude/cache-warmer/<pane>.cache
# every 30 s; the watcher exits when that file goes stale (Claude closed).
# Needs jq, Rex (REX_BLOCK) and statusline/statusline-command.sh.
PING="say only hi"
LEFT=1200      # ping when fewer seconds than this are left
IDLE=10800     # stop pinging this long after the last real prompt
STALE=120      # status line silent this long: Claude is gone

[ -n "$REX_BLOCK" ] || exit 0
dir="$HOME/.claude/cache-warmer"; mkdir -p "$dir"
id=${REX_BLOCK#block:}; f="$dir/$id"

watch() {
  echo $$ > "$f.pid"
  while sleep 30; do
    now=$(date +%s)
    prompt=$(cat "$f.prompt" 2>/dev/null)
    { [ "${prompt:-0}" -gt 0 ] && [ $(( now - prompt )) -lt $IDLE ]; } || break
    beat=$(stat -f %m "$f.cache" 2>/dev/null || echo 0)
    [ $(( now - beat )) -lt $STALE ] || break
    [ -f "$f.busy" ] && continue
    read -r exp ttl < "$f.cache"
    [ "$ttl" = 1h ] && [ -n "$exp" ] || continue
    left=$(( exp - now ))
    [ "$left" -gt 0 ] && [ "$left" -lt $LEFT ] || continue
    [ $(( now - $(cat "$f.pinged" 2>/dev/null || echo 0) )) -gt 300 ] || continue
    # Input box must be empty: the last line starting with ❯ has nothing after it.
    rex capture -b "$REX_BLOCK" --trim 2>/dev/null | grep '^❯' | tail -1 | grep -q '^❯[[:space:]]*$' || continue
    echo "$now" > "$f.pinged"
    rex send -b "$REX_BLOCK" "$PING" && sleep 0.5 && rex send-key -b "$REX_BLOCK" enter
  done
  rm -f "$f.pid"
}

[ "$1" = watch ] && { watch; exit 0; }

command -v jq >/dev/null || exit 0
input=$(cat)
case $(jq -r '.hook_event_name' <<<"$input") in
  SessionStart) echo 0 > "$f.prompt"; rm -f "$f.busy" ;;
  Stop) rm -f "$f.busy" ;;
  UserPromptSubmit)
    touch "$f.busy"
    [ "$(jq -r '.prompt' <<<"$input")" = "$PING" ] && exit 0
    date +%s > "$f.prompt"
    kill -0 "$(cat "$f.pid" 2>/dev/null)" 2>/dev/null ||
      (nohup bash "$0" watch </dev/null >/dev/null 2>&1 &)
    ;;
esac
exit 0
