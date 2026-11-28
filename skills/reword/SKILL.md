---
name: reword
description: Restate the user's request in plain, unambiguous words before doing any work. Use when the user types /reword, or asks to "reword", "rephrase", or "clarify" what they asked for.
---

# Reword

Rewrite what the user asked for so it is clear and has only one reading. The goal is to stop work that nobody asked for.

## Inputs

Use these three sources, in this order:

1. **The user's message**: what they actually wrote. This always wins.
2. **The conversation so far**: earlier requests, decisions, and corrections.
3. **The project**: files, names, and conventions. Look things up only to make names concrete, like turning "the login page" into `src/pages/login.tsx`.

## Rules

- Keep the user's intent. Do not add goals, improvements, or "while we're at it" work.
- Use short sentences and plain words.
- Replace vague words ("it", "this", "fix", "clean up", "better") with the specific thing or action.
- If a word could mean two things, pick the more likely one and list it under Assumptions.
- If you cannot pick, put it under Questions. Do not guess.
- Say what is **out of scope** when there is a likely way to overreach.
- Do not start the task. Only reword it.

## Output

Use this format and skip any section that would be empty:

```
**Request:** <one or two sentences: what to do>

**Scope:**
- Do: <concrete action>
- Do: <concrete action>
- Don't: <likely overreach to avoid>

**Assumptions:** <what you inferred and why>

**Questions:** <only what blocks the work>
```

Then ask: "Is this right? Should I go ahead?" Start the work only after the user confirms.

## Example

User (after a conversation about a slow dashboard): "/reword make it faster"

```
**Request:** Reduce the load time of the dashboard page.

**Scope:**
- Do: Find what makes the dashboard page slow to load.
- Do: Fix the main cause.
- Don't: Redesign the UI or change other pages.

**Assumptions:** "it" means the dashboard page we discussed above.

**Questions:** Is there a target load time, or is "noticeably faster" enough?
```
