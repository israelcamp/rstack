# Usage handoff hook

## Goal
Add a Claude Code hook that watches the 5h and 7d usage windows. When either has less than 5% left (used_percentage > 95), it tells the agent to stop and run the `handoff` skill. It becomes active again after the limit resets.

## Scope
- Do: new `hooks` install target (also in `all`); status line writes a usage cache; hook script reads it; README update.
- Don't: tests (user said none); dollar-budget mode; killing the session; changing the handoff skill.

## Complexity
Medium: several files, and the installer edits the user's `~/.claude/settings.json`.

## Explored
`install.sh`, `README.md`, `statusline/statusline-command.sh`, `skills/handoff/SKILL.md` (head), `~/.claude/settings.json`. Hook docs checked via a subagent: `rate_limits` is only in status line input, not hook input. Skipped `fff/` (unrelated).

## Changes
- **Where:** `statusline/statusline-command.sh` (after the `five`/`week` variables)
  - **What:** write `{five_used, five_resets_at, seven_used, seven_resets_at}` to `~/.claude/usage-cache.json`.
  - **How:** `jq -n` to a temp file, then `mv`. Skip writing if both values are empty.
- **Where:** new `hooks/usage-guard.sh`
  - **What:** read the cache. If either window has used > 95, print a block decision whose reason tells the agent to stop and use the handoff skill.
  - **How:** stdout JSON `{"decision":"block","reason":"..."}`; for `UserPromptSubmit` and `PostToolUse`. State file `~/.claude/usage-guard-state.json` stores the `resets_at` already fired for, so it fires once per window and re-arms when `resets_at` changes. Missing cache or `jq`: exit 0 silently.
- **Where:** `install.sh`
  - **What:** new target `hooks` (in the case list, usage text, `want hooks`).
  - **How:** link the script to `~/.claude/hooks/usage-guard.sh`; with `jq`, add the `PostToolUse` and `UserPromptSubmit` entries to `settings.json` if not already present (idempotent, same style as statusline).
- **Where:** `README.md`
  - **What:** add `hooks/` to "What's included", the install options, and the update notes.

## Order
- [x] 1. Status line writes the cache.
- [x] 2. Write `hooks/usage-guard.sh`.
- [x] 3. Add `hooks` target to `install.sh`.
- [x] 4. Update README.
- [x] 5. Check by hand: fake cache at 96% and 50%, run the script, run the installer twice.
- [x] 6. Run `ctf` on the changes.
Step 1 must finish before 2 can be checked.

## Consequences
- The hook depends on the status line running; no status line means no cache and the hook does nothing.
- The cache can be a few seconds stale.
- Only subscription plans expose `rate_limits`; API-key billing gets no protection.
- `PostToolUse` cannot undo the tool call; the agent sees the reason and is expected to comply. `continue:false` is not documented for it, so it is not used.
- The installer edits `settings.json` (backup not made; same approach as statusline).

## Tests
None, as requested.

## Done when
- With the cache at 96% used, the script outputs a block decision mentioning `handoff`; with 50% it outputs nothing.
- A second run in the same window outputs nothing; a changed `resets_at` re-arms it.
- `./install.sh hooks` is idempotent and `./install.sh` includes it.

## Open questions
- Does the real hook input behave as the docs suggest? Verify once in a live session.
