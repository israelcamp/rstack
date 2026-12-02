---
name: cut-the-fluff
description: Cut the fluff. Find and remove over-engineering in code, such as extra conditionals, fallbacks, defensive checks, unrequested features, and needless abstractions. Use when the user types /cut-the-fluff, or asks to cut fluff, simplify, or remove over-engineering.
---

# Cut the fluff

Find code that exists without the task needing it, and remove it. Simple code that fails loudly is better than complex code that hides problems.

## What to review

By default, review the changes in the current task: uncommitted changes, plus commits on the current branch. If the user names files or folders, review those instead.

## What counts as fluff

### 1. Extra conditionals and fallbacks

Code that tries to handle every possible case instead of the cases that really happen.

- Trying to import a library and falling back to another one, or to different code.
- Branches for situations the project never has, like other operating systems, versions, or configurations it does not use.
- Retry loops, timeouts, or "just in case" checks that nothing needs.
- Dead code: unused imports, variables, parameters, and functions, and commented-out code.

**Fix:** keep one path. If a dependency is required, import it directly and let it fail if it is missing. Delete dead code.

### 2. Defending against states that should not happen

Defensive programming is not the same as knowing what the state should be.

- Checking for `None`, null, or empty values that cannot occur at that point.
- Filling missing values with defaults that make no sense, like `0`, `""`, or `"unknown"`, which hides the real problem.
- Wrapping code in try/except or try/catch that swallows errors or logs and continues.

**Fix:** check data once, where it enters the system: user input, files, external APIs, environment. Make sure it has the right shape and format there. Inside the code, trust that shape. If it is wrong anyway, fail with a clear error.

### 3. Work nobody asked for

Work that does not change what the user needs.

- Options, settings, flags, or modes that were not requested, like supporting both light and dark themes.
- Extra output formats, extra parameters, "future-proof" hooks.
- Changes outside the task: renaming, reformatting, or tidying code the request did not touch.
- Logging, comments, or docs far beyond what the code needs, including comments that only repeat what the code says.

**Fix:** remove it. If you are unsure whether it was requested, ask.

### 4. Too many abstractions

Structure that is bigger than the problem.

- Base classes, interfaces, factories, or wrappers with only one implementation or one caller.
- New files or modules for a few lines of code.
- Helper functions used once that only rename something.
- Compatibility shims nobody uses: old names, aliases, or deprecated wrappers kept after a change, when nothing outside the project calls them.
- New dependencies for something a few lines of standard code can do.

**Fix:** extend the existing class or type when that is safe. Inline single-use helpers. Keep small things in the file where they are used. Delete unused shims. Use the standard library over a new dependency.

## Rules

- Do not change what the code does for real cases. Only remove what is not needed.
- Do not remove checks where data enters the system, or checks that protect against data loss, security problems, or money mistakes.
- When unsure whether something is fluff, list it as a question instead of removing it.

## Steps

### 1. Find the fluff

Read the code under review. For each finding, note:

- **Where:** `path/to/file:line`
- **Type:** 1, 2, 3, or 4 from the list above
- **What:** what the fluff is
- **Cut:** what to do instead, in one line

### 2. Report and ask

Show the findings to the user grouped by file, with the questions at the end. Ask which ones to apply. Do not change code yet.

### 3. Apply

Make only the approved cuts. Then run the tests or checks the project has, and report the results. If a test fails because it tested the fluff itself, like the fallback branch, tell the user before removing the test.
