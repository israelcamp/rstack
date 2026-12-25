---
name: subagent-mode
description: Set when agents may use subagents in the current repo, saved in CLAUDE.local.md.
argument-hint: always <max> | when-asked
disable-model-invocation: true
---

# Subagent mode

Save the user's subagent rule in the current repo's `CLAUDE.local.md`, so every new session follows it.

Arguments: `$ARGUMENTS`

## Modes

- `always <max>`: use subagents by default, with at most `<max>` running at the same time. `<max>` is a whole number, 1 or more.
- `when-asked`: use subagents only when the user explicitly asks.

If the arguments are empty or do not match a mode, change nothing. Tell the user the mode currently set in `CLAUDE.local.md`, if any, and the two valid forms. Do not guess a missing `<max>`.

## Steps

### 1. Write the rule

The file is `CLAUDE.local.md` at the repo root (`git rev-parse --show-toplevel`), or in the working directory outside a git repo. Create it if it is missing. If it already has a `## Subagents` section, replace that section. Otherwise add it at the end. Leave the rest of the file as it is.

For `always <max>`, with the number filled in:

```markdown
## Subagents

Mode: always <max>

This is my standing, explicit request to use subagents. Do not wait for me to ask in each task. Hand off work that can be done separately, such as searches, research, reviews, and independent changes. Do single quick steps directly. Never have more than <max> subagents running at the same time; wait for one to finish before starting another. Do not let two subagents edit the same files at once. If you are a subagent, do the work yourself and do not start more.
```

For `when-asked`:

```markdown
## Subagents

Mode: when-asked

Use subagents only when I explicitly ask for them in the conversation. A large task, or a skill that suggests subagents, does not count as me asking. Otherwise do the work yourself.
```

### 2. Keep AGENTS.md loading

By default, Claude Code stops reading `AGENTS.md` when a `CLAUDE.local.md` exists. If the same folder has an `AGENTS.md` and no `CLAUDE.md` or `.claude/CLAUDE.md`, make sure `CLAUDE.local.md` has `@AGENTS.md` as its first line, unless it already imports it. Otherwise add nothing: if a `CLAUDE.md` exists, `AGENTS.md` was already not being read.

### 3. Keep the file out of git

In a git repo, run `git check-ignore -q CLAUDE.local.md` from the root. If it is not ignored, add `CLAUDE.local.md` on its own line to the file given by `git rev-parse --git-path info/exclude`. Do not change `.gitignore`. If the file is already tracked, tell the user instead.

### 4. Confirm

Tell the user the mode now set and the file path, in one or two lines. Follow the new mode for the rest of this session too. Do not do anything else for this skill.
