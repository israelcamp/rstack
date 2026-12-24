#!/usr/bin/env bash
# Hook (SessionStart, matcher "clear"; /new is an alias of /clear): clear the
# Rex tab name that CLAUDE.md has Claude set, so the next task names it again.
# Needs jq and Rex (REX_BLOCK).
[ -n "$REX_BLOCK" ] && command -v jq >/dev/null || exit 0
win=$(rex whoami --json 2>/dev/null | jq -r '.window_id // empty')
[ -n "$win" ] && rex window rename "$win" "" >/dev/null 2>&1
exit 0
