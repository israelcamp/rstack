#!/bin/bash
input=$(cat)
j() { echo "$input" | jq -r "$1 // empty" 2>/dev/null; }

model=$(j '.model.display_name'); effort=$(j '.effort.level')
ctx=$(j '.context_window.used_percentage'); cost=$(j '.cost.total_cost_usd')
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

R=$'\e[0m'; DIM=$'\e[2m'; BOLD=$'\e[1m'
CY=$'\e[36m'; MG=$'\e[35m'; GR=$'\e[32m'; YL=$'\e[33m'; RD=$'\e[31m'
SEP=" ${DIM}│${R} "

color() {
  local n=${1%.*}; n=${n:-0}
  if [ "$n" -ge 85 ]; then printf '%s' "$RD"; elif [ "$n" -ge 60 ]; then printf '%s' "$YL"; else printf '%s' "$GR"; fi
}
bar() {
  local n=${1%.*}; n=${n:-0}; local f=$(( (n*8+50)/100 )); [ $f -gt 8 ] && f=8
  local s="" i; for ((i=0;i<8;i++)); do if [ $i -lt $f ]; then s+="█"; else s+="░"; fi; done
  printf '%s' "$s"
}
meter() {
  local c; c=$(color "$2")
  printf '%s%s%s %s%s%s %s%.0f%%%s' "$DIM" "$1" "$R" "$c" "$(bar "$2")" "$R" "$c" "$2" "$R"
  [ -n "$3" ] && printf ' %s↻ %s%s' "$DIM" "$(date -r "$3" "+$4" 2>/dev/null)" "$R"
}

out="${BOLD}${CY}◆ ${model:-?}${R}"
[ -n "$effort" ] && out+=" ${MG}${effort}${R}"
[ -n "$dir" ] && out+="${SEP}${DIM}${dir##*/}${R}"
branch=$(git -C "${dir:-.}" branch --show-current 2>/dev/null)
[ -n "$branch" ] && out+=" ${DIM}⎇ ${branch}${R}"
out+="${SEP}$(meter ctx "${ctx:-0}")"
if [ -n "$cache_exp" ]; then
  left=$(( cache_exp - $(date +%s) ))
  case "$cache_ttl" in 1h) ttl_s=3600 ;; *) ttl_s=300 ;; esac
  if [ "$left" -le 0 ]; then out+="${SEP}${RD}❄ cold${R}"
  else
    if [ "$left" -ge 60 ]; then t="$(( left / 60 ))m"; else t="${left}s"; fi
    if [ $(( left * 5 )) -lt "$ttl_s" ]; then c=$YL; else c=$GR; fi
    out+="${SEP}${c}● cache ${t}${R}"
  fi
fi
[ -n "$cost" ] && out+="${SEP}${YL}$(printf '$%.2f' "$cost")${R}"
[ -n "$five" ] && out+="${SEP}$(meter 5h "$five" "$five_r" '%H:%M')"
[ -n "$week" ] && out+="${SEP}$(meter 7d "$week" "$week_r" '%a %d %H:%M')"
printf '%s' "$out"
