#!/usr/bin/env bash
# Link raelstack skills and global rules into ~/.claude.
# Safe to run again. Never overwrites a real file or folder.
set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HOME/.claude/skills"

link() {
  local src="$1" dst="$2"
  if [ -L "$dst" ]; then
    ln -sfn "$src" "$dst"
    echo "ok    $dst"
  elif [ -e "$dst" ]; then
    echo "skip  $dst already exists and is not a link; move it away and run again"
  else
    ln -s "$src" "$dst"
    echo "added $dst"
  fi
}

for dir in "$repo"/skills/*/; do
  name="$(basename "$dir")"
  link "$repo/skills/$name" "$HOME/.claude/skills/$name"
done

link "$repo/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
