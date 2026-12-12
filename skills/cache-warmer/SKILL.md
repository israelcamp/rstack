---
name: cache-warmer
description: Turn the cache warmer off or on for this session. Use when the user types /cache-warmer, asks to stop or resume the cache warmer pings, or says they will be away while you work (then turn it off).
---

# Cache warmer

The cache warmer hook (`~/.claude/hooks/cache-warmer.sh`) types `say only hi` into this session's Rex pane to keep the prompt cache warm. It costs tokens, so turn it off when nobody will come back to the session soon.

## Steps

1. Pick the action from the arguments: `off` or `on`. With no argument, use `off`. If the user said they will be away, use `off`.
2. Run `bash ~/.claude/hooks/cache-warmer.sh <action>` with the Bash tool.
3. Tell the user the one line it printed. Do not do anything else for this skill.

`off` lasts for this pane until `on`, or until a new Claude Code process starts in the pane. `/clear` keeps it off.
