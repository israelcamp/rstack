---
name: handoff
description: Stop the current task and write a handoff file so another person or agent can continue the work the same way. Use when the user types /handoff, or says they need to stop, pause, or pass the task to someone else.
---

# Handoff

Write a file that lets someone with no access to this conversation pick up the task and continue it the same way.

## Rules

- Stop the task. Do not make new code changes while writing the handoff.
- Write for a reader who knows nothing about this conversation. Explain names, decisions, and context the first time they appear.
- State only facts. Check the real state with `git status`, `git diff`, and by reading files. Do not rely on memory alone.
- Be honest about what is unfinished, broken, or untested. Do not call something done unless you checked it.
- Be short. Link to files and line numbers instead of pasting code.

## Steps

### 1. Collect the state

- Check the branch, commits made during this task, and uncommitted changes.
- Check whether a plan exists in `.goals/` (from the [goal](../goal/SKILL.md) skill). If one does, use it as the reference, and tick any finished steps in it.
- Run the tests or checks only if they are quick and only read. Otherwise write "not run."

### 2. Write the handoff file

Save it as `.handoffs/<task-name>.md` at the project root. `<task-name>` is a short kebab-case name for the task. If a goal plan exists, use the same name. If the file already exists, update it instead of creating a new one. The handoff file belongs in git.

Use this template and skip sections that do not apply:

```markdown
# Handoff: <Task name>

**Date:** <YYYY-MM-DD>
**Plan:** <link to .goals/<task-name>.md, or "none">
**Branch:** <branch name>

## Goal
<What the task is for, in one or two sentences.>

## Status
<One line: for example "About 60% done, API finished, UI not started.">

## Done
- <What was done, and where (`path/to/file`).>

## How it was done
- <The approach and patterns used, so the next person keeps the same style.>

## Decisions
- <A decision and why it was made. Include options that were rejected.>

## Important files
- `path/to/file`: <why it matters>

## Not done
- <Remaining work, in order.>

## Uncommitted changes
<Files changed but not committed, or "none".>

## How to check
- <Commands or steps to verify the work, and whether they pass right now.>

## Watch out
- <Known bugs, traps, failing tests, things that are easy to get wrong.>

## Next step
<The single first thing the next person should do.>
```

### 3. Tell the user

Give the file path and a two-line summary: the status and the next step. Point out anything left uncommitted.

## Resuming from a handoff

When asked to continue from a handoff file:

1. Read the handoff file, and the plan file if there is one.
2. Check that the branch and files still match what the handoff says. Tell the user about any differences.
3. Start from **Next step**, and follow the approach in **How it was done** and **Decisions**.
