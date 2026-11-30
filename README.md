# raelstack

Generic skills for coding agents, usable in any project.

| Skill      | What it does                                                                   |
| ---------- | ------------------------------------------------------------------------------ |
| `reword`   | Restate a request in plain, unambiguous words before doing any work.           |
| `goal`     | Understand a task and write a plan to `.goals/<task>.md` before changing code. |
| `handoff`  | Pause a task and write `.handoffs/<task>.md` so someone else can continue.     |
| `describe` | Explain how a feature works in `docs/features/<feature>.md` (or `.html`).      |
| `ctf`      | Cut the fluff: find and remove over-engineering.                               |
| `wtt`      | What to test: agree on the tests before writing any.                           |

`CLAUDE.md` holds global rules loaded in every Claude Code session.

## Install

```bash
git clone <repo-url> https://github.com/israelcamp/rstack.git
cd rstack
./install.sh
```

The script links each skill into `~/.claude/skills/` and `CLAUDE.md` into `~/.claude/`. It never overwrites existing files. Run it again after adding a new skill.

## Update

```bash
git pull
```

Links point at the repo, so changes apply right away.

## Other tools

Each skill is a plain Markdown file in `skills/<name>/SKILL.md`. Tools without skill support can read them directly, for example by referencing the file from a project's `AGENTS.md`.
