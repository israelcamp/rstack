#!/bin/bash
input=$(cat)
j() { echo "$input" | jq -r "$1 // empty" 2>/dev/null; }

model=$(j '.model.display_name'); effort=$(j '.effort.level')
ctx=$(j '.context_window.used_percentage'); ctx_size=$(j '.context_window.context_window_size')
ctx_used=$(j '.context_window.current_usage | (.input_tokens + .cache_creation_input_tokens + .cache_read_input_tokens)'); cost=$(j '.cost.total_cost_usd')
five=$(j '.rate_limits.five_hour.used_percentage'); five_r=$(j '.rate_limits.five_hour.resets_at')
week=$(j '.rate_limits.seven_day.used_percentage'); week_r=$(j '.rate_limits.seven_day.resets_at')
dir=$(j '.workspace.current_dir')
cache_exp=$(j '.prompt_cache.expires_at'); cache_ttl=$(j '.prompt_cache.ttl')

# Cache usage for hooks/usage-guard.sh (hooks do not receive rate_limits).
if [ -n "$five$week" ]; then
  cache="$HOME/.claude/usage-cache.json"
  jq -n --arg fu "$five" --arg fr "$five_r" --arg su "$week" --arg sr "$week_r" \
    '{five_used: ($fu|tonumber?), five_resets_at: ($fr|tonumber?), seven_used: ($su|tonumber?), seven_resets_at: ($sr|tonumber?)}' \
    > "$cache.tmp" 2>/dev/null && mv "$cache.tmp" "$cache"
fi

# Heartbeat and cache expiry for hooks/cache-warmer.sh.
[ -n "$REX_BLOCK" ] && mkdir -p "$HOME/.claude/cache-warmer" &&
  echo "$cache_exp $cache_ttl" > "$HOME/.claude/cache-warmer/${REX_BLOCK#block:}.cache"

R=$'\e[0m'; DIM=$'\e[2m'; BOLD=$'\e[1m'
CY=$'\e[36m'; MG=$'\e[35m'; GR=$'\e[32m'; YL=$'\e[33m'; RD=$'\e[31m'
SEP=" ${DIM}│${R} "

color() {
  local n=${1%.*}; n=${n:-0}
  if [ "$n" -ge 85 ]; then printf '%s' "$RD"; elif [ "$n" -ge 60 ]; then printf '%s' "$YL"; else printf '%s' "$GR"; fi
}
tokens() {
  local n=${1:-0}
  if [ "$n" -ge 1000000 ]; then awk -v n="$n" 'BEGIN { s = sprintf("%.1f", n/1000000); sub(/\.0$/, "", s); printf "%sM", s }'
  else printf '%dk' $(( (n+500)/1000 )); fi
}
meter() {
  local c; c=$(color "$2")
  printf '%s%s%s %s%.0f%%%s' "$DIM" "$1" "$R" "$c" "$2" "$R"
  [ -n "$3" ] && printf ' %s↻ %s%s' "$DIM" "$(date -r "$3" "+$4" 2>/dev/null)" "$R"
}

out="${BOLD}${CY}◆ ${model:-?}${R}"
[ -n "$effort" ] && out+=" ${MG}${effort}${R}"
[ -n "$dir" ] && out+="${SEP}${DIM}${dir##*/}${R}"
branch=$(git -C "${dir:-.}" branch --show-current 2>/dev/null)
[ ${#branch} -gt 10 ] && branch="${branch:0:9}…"
[ -n "$branch" ] && out+=" ${DIM}⎇ ${branch}${R}"
c=$(color "${ctx:-0}")
out+="${SEP}${c}$(tokens "$ctx_used")/$(tokens "$ctx_size")${R}"
if [ -n "$cache_exp" ]; then
  left=$(( cache_exp - $(date +%s) ))
  case "$cache_ttl" in 1h) ttl_s=3600 ;; *) ttl_s=300 ;; esac
  if [ "$left" -le 0 ]; then out+="${SEP}${RD}❄${R}"
  else
    if [ "$left" -ge 60 ]; then t="$(( left / 60 ))m"; else t="${left}s"; fi
    if [ $(( left * 5 )) -lt "$ttl_s" ]; then c=$YL; else c=$GR; fi
    out+="${SEP}${c}${t}${R}"
  fi
fi
[ -n "$cost" ] && out+="${SEP}${YL}$(printf '$%.2f' "$cost")${R}"
[ -n "$five" ] && out+="${SEP}$(meter 5h "$five" "$five_r" '%H:%M')"
[ -n "$week" ] && out+="${SEP}$(meter 7d "$week" "$week_r" '%a %d %H:%M')"
printf '%s' "$out"
