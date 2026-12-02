---
name: break
description: Break the code on purpose to check if the tests and other checks catch it, and how fast. Writes a map of the project's checks to .break/system.md and a report to .break/runs/. Use when the user types /break, or asks to test the test suite, find blind spots, or run mutation or fault-injection checks.
---

# Break

Put realistic bugs into the code, one at a time, in a throwaway copy. Run the project's checks against each one. Report which bugs were caught, by which check, and how long it took.

## Usage

```
/break [count] [--all] [path or area]
/break update
```

- `count`: how many breaks to make. Default `5`.
- `--all`: run every check against each break. Without it, stop at the first check that catches the break.
- `path or area`: only break code there, for example `src/billing` or `auth`.
- `update`: update `.break/system.md` from the git history. Makes no breaks.

## Rules

- Never break code in the user's working tree. Use a separate git worktree and delete it after each run.
- Never edit tests, test fixtures, test config, CI files, lint or type config to make a break. Only change the code under test.
- Only break local or test data. Never touch real databases, external services, or shared environments. Never push.
- Never commit. The user decides what to commit. This includes `.break/system.md` and the reports.
- Do not add or change tests for breaks that were not caught. Suggest them, then follow the [what-to-test](../what-to-test/SKILL.md) skill if the user wants them.
- One break is one small change in one place, like a real mistake. Do not stack breaks.

## Files

```
.break/
  system.md            map of the project's checks (the user commits it)
  runs/<YYYY-MM-DD-HHMM>.md   one report per run (the user commits it)
```

## Steps for `/break`

### 1. Load or build the system file

If `.break/system.md` is missing, build it (see **Building the system file**), show it to the user, and ask them to confirm the commands before breaking anything.

If it exists, read it. If its `Last analyzed` commit is behind `HEAD`, tell the user and suggest `/break update` first. Go on if they say so.

### 2. Check the baseline

Create a worktree from `HEAD`:

```bash
git worktree add --detach ../.break-wt-<run-id> HEAD
```

Install dependencies there if the checks need them. Run every check in order. If one fails before any break, stop. Report it to the user: the checks must pass first, or the results mean nothing. If a check is flaky, mark it in the system file and leave it out of the run.

### 3. Pick the breaks

Pick `count` breaks. Prefer the critical areas in the system file, and areas listed as blind spots in past runs. Spread them across categories:

- **Logic**: off-by-one, wrong comparison, inverted condition, wrong default, wrong operator, skipped branch.
- **Errors**: swallowed exception, wrong error type, missing check on input, error returned as success.
- **Data**: wrong field written, missing field, wrong unit or timezone, lost precision, wrong encoding, partial write.
- **Async and state**: missing `await`, race, stale cache, shared mutable state, wrong order of steps.
- **Contracts**: changed return shape, renamed key, wrong status code, wrong API version.
- **Config**: wrong env var name, wrong default timeout or limit, feature flag flipped.

Each break must compile or parse unless you are testing that the build catches it. Avoid breaks that do nothing (dead code, comments).

### 4. Run each break

For each break, in the worktree:

1. Apply the change. Save the diff.
2. Start a timer. Run the checks fastest first, in the order of the system file.
3. For each check, record: passed or failed, time from the start, and whether the failure message points to the real cause.
4. Without `--all`, stop at the first failing check. With `--all`, run every check.
5. Revert the change (`git checkout -- .` in the worktree) and confirm the worktree is clean before the next break.

A break is **caught** when a check fails because of it. A check that fails for another reason (timeout, flaky test, missing service) does not count. Mark it **unclear** and say why.

### 5. Clean up

Remove the worktree:

```bash
git worktree remove --force ../.break-wt-<run-id>
```

Confirm the user's working tree is unchanged except for `.break/`.

### 6. Write the report

Save it as `.break/runs/<YYYY-MM-DD-HHMM>.md`:

~~~markdown
# Break run <YYYY-MM-DD HH:MM>

- Commit: <sha>
- Breaks: <count>, mode: <first-catch | all>, area: <area or all>
- Caught: <n>/<count>, survived: <n>, unclear: <n>

## Results

| # | Category | Where | Break | Result | Caught by | Time to catch | Message clear? |
|---|----------|-------|-------|--------|-----------|---------------|----------------|
| 1 | Logic | `src/cart.ts:42` | `<` changed to `<=` in item limit | caught | unit | 8s | yes |

With `--all`, add one column per check (pass, fail, or not run) instead of "Caught by".

## Breaks

### 1. <short title>
```diff
<the diff>
```
- What a user would see: <the real-world effect>
- Caught by: <check and the failing test or message>, or "nothing"

## Survivors
For each break nothing caught:
- **Why it slipped:** <no test for this, test too loose, mocked away, ...>
- **What would catch it:** <a test or check, in one line>

## Notes
<Slow checks, flaky checks, unclear messages, anything else.>
~~~

### 7. Update the system file

Add new blind spots to **Known blind spots** in `.break/system.md`. Remove ones a run now catches. Update check times if they changed a lot.

### 8. Tell the user

Give the report path, the caught count, the slowest catch, and the survivors in one line each. Remind them nothing was committed. If there are survivors, ask if they want to plan tests for them with the what-to-test skill.

## Steps for `/break update`

1. If `.break/system.md` is missing, build it (see below) and stop.
2. Read `Last analyzed` from the file. Run:
   ```bash
   git log --name-status <sha>..HEAD
   ```
   If the sha is not in the history (rebase, squash), tell the user and rebuild the file instead.
3. Look for changes that affect the checks: test folders and files, test or lint or type config, build files and scripts (`package.json`, `Makefile`, `pyproject.toml`, ...), CI workflows, hooks, new or removed modules, new critical areas (payments, auth, data writes, external calls).
4. Update only the sections those changes affect. Run any new or changed check once to get its time and confirm it works.
5. Set `Last analyzed` to the current `HEAD` sha and date.
6. Show the user what changed in the file. Do not commit.

## Building the system file

Explore the project: README, build files, scripts, CI workflows, test folders, lint and type config, git hooks, and the main code folders. Run each check once on a clean tree to confirm it works and to time it. Ask the user about checks you can't run locally (CI-only jobs, staging tests, monitoring).

Write `.break/system.md`:

```markdown
# Break system map

Last analyzed: <sha> (<YYYY-MM-DD>)

## Project
<What the system does and its main parts, in a few lines.>

## Checks
Fastest first. These are run in this order.

| # | Layer | Command | Time | Runs where | Notes |
|---|-------|---------|------|------------|-------|
| 1 | lint | `npm run lint` | 4s | local, CI | |
| 2 | types | `npx tsc --noEmit` | 12s | local, CI | |
| 3 | unit | `npm test` | 40s | local, CI | |
| 4 | e2e | `npm run e2e` | 6m | CI only | needs Docker |

## Setup
<What the worktree needs before the checks run: install command, env vars, local services.>

## Critical areas
| Area | Paths | Covered by |
|------|-------|------------|
| Payments | `src/billing/` | unit, e2e |

## Known blind spots
<Filled by runs. Each with the run that found it.>

## Excluded
<Checks left out (flaky, need secrets, too slow) and why.>
```

Tell the user the file is ready and that they decide whether to commit it.
