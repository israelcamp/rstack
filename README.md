# raelstack

Generic skills for coding agents, usable in any project.

| Skill           | What it does                                                                   |
| --------------- | ------------------------------------------------------------------------------ |
| `reword`        | Restate a request in plain, unambiguous words before doing any work.           |
| `spec`          | Understand a task and write a plan to `.specs/<task>.md` before changing code. |
| `handoff`       | Pause a task and write `.handoffs/<task>.md` so someone else can continue.     |
| `describe`      | Explain how a feature works in `docs/features/<feature>.md` (or `.html`).      |
| `cut-the-fluff` | Cut the fluff: find and remove over-engineering.                               |
| `what-to-test`  | What to test: agree on the tests before writing any.                           |
| `break`         | Break the code on purpose and check if the tests catch it, and how fast.       |
| `cache-warmer`  | Turn the cache warmer hook off or on for the current session.                  |
| `subagent-mode` | Set when a repo's agents use subagents: `always <max>` or `when-asked`.         |

`CLAUDE.md` holds global rules loaded in every Claude Code session.

## What's included

- `skills/`: the skills above, linked into `~/.claude/skills/`.
- `CLAUDE.md`: global rules, linked into `~/.claude/`.
- `statusline/`: status line (model, effort, branch, context, prompt cache warmth and time left, cost, rate limits). Refreshes every 30 s so the cache countdown moves while idle. Needs `jq`.
- `hooks/`: `usage-guard.sh`, a hook that tells the agent to run `handoff` when the 5h or 7d usage window has less than 5% left. Needs `jq` and the status line (it reads the usage the status line caches).
- `hooks/`: `cache-warmer.sh`, keeps the 1h prompt cache of an open session warm. When less than 20 min are left it types `say only hi` into the session's Rex pane. It only pings after a real prompt since the session started or was cleared, for up to 3 h after the last one, and only when Claude is idle and the input box is empty. Needs `jq`, Rex and the status line. Turn it off for a session with `/cache-warmer off` (back with `/cache-warmer on`); Claude also turns it off when you say you will be away. It stays off until `on` or a new `claude` starts in that pane.
- `hooks/`: `tab-reset.sh`, clears the Rex tab name (set by the rule in `CLAUDE.md`) when you type `/clear` or `/new`, so the next task names the tab again. Needs `jq` and Rex.
- `bin/`: `claude-chrome`, starts `claude-fff` with Claude in Chrome on (`--chrome`) and code mode off (`CLAUDE_CODE_EXPERIMENTAL_CODE_MODE=0`). Other arguments are passed on. If `settings.json` sets that variable under `env`, its value wins.
- `fff/`: `claude-fff`, a launcher that uses the FFF search library for Claude Code's `@` file picker.

## Install

```bash
git clone https://github.com/israelcamp/rstack.git
cd rstack
./install.sh [all|skills|bin|fff|statusline|hooks]... [--no-shell]
```

With no argument it installs `all`. Pick one or more parts, for example `./install.sh skills statusline`.

- `skills` links each skill and `CLAUDE.md` into `~/.claude/`.
- `bin` links `claude-chrome` into `~/.local/bin/`. It needs `fff`. `all` asks before adding it.
- `statusline` links `statusline-command.sh` into `~/.claude/` and sets `statusLine` in `settings.json`.
- `hooks` links `usage-guard.sh`, `cache-warmer.sh` and `tab-reset.sh` into `~/.claude/hooks/` and adds their hooks to `settings.json`: `PostToolUse` and `UserPromptSubmit` for the usage guard (fires once per window and re-arms when the limit resets), `SessionStart`, `UserPromptSubmit` and `Stop` for the cache warmer, and `SessionStart` with matcher `clear` for the tab reset.
- `fff` copies the app to `~/.local/share/claude-fff`, creates `~/.local/bin/claude-fff`, and installs Node.js and Claude Code if missing. It asks whether `claude` should start `claude-fff` by default, with plain Claude Code as `claude-normal`. `--no-shell` skips shell startup file changes and that question. Override paths with `CLAUDE_FFF_INSTALL_DIR` and `CLAUDE_FFF_BIN_DIR`.

Links never overwrite a real file that differs from the repo's copy.

## Update

```bash
git pull
./install.sh
```

Skills, `CLAUDE.md`, `bin`, the status line and hooks are links, so they update on `git pull`. `fff` is a copy, so rerun `./install.sh fff` after pulling (exit running `claude-fff` sessions first).

## Other tools

Each skill is a plain Markdown file in `skills/<name>/SKILL.md`. Tools without skill support can read them directly, for example by referencing the file from a project's `AGENTS.md`.
