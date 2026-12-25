#!/usr/bin/env bash
# Install raelstack pieces into ~/.claude (and ~/.local for bin and fff).
# Safe to run again; run it after `git pull` to update everything.
#
# Usage: ./install.sh [all|skills|bin|fff|statusline|hooks]... [--no-shell]
#   skills     link skills/* and CLAUDE.md into ~/.claude
#   bin        link claude-chrome (claude-fff with Chrome on, code mode off) into ~/.local/bin
#   fff        install claude-fff (FFF-powered @ file picker) to ~/.local
#   statusline link the status line script into ~/.claude and enable it
#   hooks      link the usage guard, cache warmer and tab reset hooks into ~/.claude and enable them
#   all        everything above (default); asks before adding claude-chrome
#   --no-shell with fff: do not edit shell startup files
set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"
claude_dir="$HOME/.claude"

usage() { sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; }

link() {
  local src="$1" dst="$2"
  if [ -L "$dst" ]; then
    ln -sfn "$src" "$dst"
    echo "ok    $dst"
  elif [ -e "$dst" ] && [ -f "$src" ] && cmp -s "$src" "$dst"; then
    ln -sfn "$src" "$dst"
    echo "ok    $dst (identical file replaced by link)"
  elif [ -e "$dst" ]; then
    echo "skip  $dst already exists and is not a link; move it away and run again"
  else
    ln -s "$src" "$dst"
    echo "added $dst"
  fi
}

install_skills() {
  mkdir -p "$claude_dir/skills"
  for dir in "$repo"/skills/*/; do
    name="$(basename "$dir")"
    link "$repo/skills/$name" "$claude_dir/skills/$name"
  done
  link "$repo/CLAUDE.md" "$claude_dir/CLAUDE.md"
}

install_bin() {
  local dst="$HOME/.local/bin/claude-chrome" answer
  # With "all", ask first; if no one can answer, keep the current choice.
  if [[ " ${targets[*]} " != *" bin "* ]]; then
    if [ -t 0 ]; then
      read -r -p 'Add "claude-chrome", which starts claude-fff with Chrome on and code mode off? [y/N] ' answer || answer=
      case "$answer" in [yY]*) ;; *) echo "skip  claude-chrome"; return ;; esac
    elif [ ! -L "$dst" ]; then
      echo "skip  claude-chrome; run ./install.sh bin to add it"
      return
    fi
  fi
  mkdir -p "$HOME/.local/bin"
  link "$repo/bin/claude-chrome" "$dst"
}

install_hooks() {
  mkdir -p "$claude_dir/hooks"
  link "$repo/hooks/usage-guard.sh" "$claude_dir/hooks/usage-guard.sh"
  link "$repo/hooks/cache-warmer.sh" "$claude_dir/hooks/cache-warmer.sh"
  link "$repo/hooks/tab-reset.sh" "$claude_dir/hooks/tab-reset.sh"
  local settings="$claude_dir/settings.json"
  if ! command -v jq >/dev/null; then
    echo "skip  hooks need jq; install it (brew install jq) and run again"
    return
  fi
  [ -f "$settings" ] || echo '{}' > "$settings"
  jq '
    def add($e; $c; $m): if any(.hooks[$e][]?.hooks[]?; .command == $c) then .
      else .hooks[$e] += [{hooks: [{type: "command", command: $c}]} + if $m then {matcher: $m} else {} end] end;
    def add($e; $c): add($e; $c; null);
    "bash ~/.claude/hooks/usage-guard.sh" as $g | "bash ~/.claude/hooks/cache-warmer.sh" as $w
    | "bash ~/.claude/hooks/tab-reset.sh" as $t
    | add("PostToolUse"; $g) | add("UserPromptSubmit"; $g)
    | add("SessionStart"; $w) | add("UserPromptSubmit"; $w) | add("Stop"; $w)
    | add("SessionStart"; $t; "clear")
  ' "$settings" > "$settings.tmp" && mv "$settings.tmp" "$settings"
  echo "ok    usage guard, cache warmer and tab reset hooks in $settings"
}

install_fff() {
  bash "$repo/fff/install.sh" "${fff_args[@]+"${fff_args[@]}"}"
}

install_statusline() {
  mkdir -p "$claude_dir"
  link "$repo/statusline/statusline-command.sh" "$claude_dir/statusline-command.sh"
  command -v jq >/dev/null || echo "warn  the status line needs jq; install it (brew install jq)"
  local settings="$claude_dir/settings.json"
  local cmd='bash ~/.claude/statusline-command.sh'
  if [ ! -f "$settings" ]; then
    printf '{\n  "statusLine": {"type": "command", "command": "%s", "refreshInterval": 30}\n}\n' "$cmd" > "$settings"
    echo "added statusLine to $settings"
  elif command -v jq >/dev/null; then
    if [ "$(jq -r '"\(.statusLine.command) \(.statusLine.refreshInterval)"' "$settings")" = "$cmd 30" ]; then
      echo "ok    statusLine already set in $settings"
    else
      jq --arg c "$cmd" '.statusLine = {type: "command", command: $c, refreshInterval: 30}' "$settings" > "$settings.tmp" && mv "$settings.tmp" "$settings"
      echo "set   statusLine in $settings"
    fi
  else
    echo "skip  could not edit $settings without jq; set statusLine.command to: $cmd"
  fi
}

targets=(); fff_args=()
for arg in "$@"; do
  case "$arg" in
    all|skills|bin|fff|statusline|hooks) targets+=("$arg") ;;
    --no-shell) fff_args+=("$arg") ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage >&2; exit 1 ;;
  esac
done
[ ${#targets[@]} -gt 0 ] || targets=(all)

want() {
  local t
  for t in "${targets[@]}"; do [ "$t" = all ] || [ "$t" = "$1" ] && return 0; done
  return 1
}

want skills && install_skills
want statusline && install_statusline
want hooks && install_hooks
want fff && install_fff
want bin && install_bin
exit 0
