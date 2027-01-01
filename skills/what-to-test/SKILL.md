---
name: what-to-test
description: What to test. Plan with the user which tests to add, change, or remove before writing any test code. Use when the user types /what-to-test, asks what to test, or when a task needs tests.
---

# What to test

Agree with the user on a short list of tests before writing any. Tests are part of the work the user approves, not something to add freely.

## Rules

- Do not add, change, or delete any test until the user approves the list.
- After approval, write only the tests on the list. If you think another test is needed, ask first.
- Never change a test only to make it pass. If an existing test fails, tell the user whether the code or the test is wrong.
- Prefer few tests that catch real bugs over many tests that cover everything.
- Follow the project's existing test style, tools, and folders. Do not add a new test framework or helpers unless approved.

## What is worth testing

- The main behavior the task adds or changes.
- A bug that was fixed, so it does not come back.
- Places where data enters the system: bad input should fail clearly.
- Critical steps: writing data, money, security, external calls.

## What is usually not worth testing

- Code with no logic, like getters, simple data classes, or constants.
- Behavior of the language, framework, or libraries themselves.
- Tests that only check a mock returns what it was told to.
- Every combination of inputs when one or two cases show the behavior.

## Steps

### 1. Understand the change

Read the change, or the plan if there is one. Find the existing tests for the affected code. If the user names where to look, start there.

### 2. Propose the list

For each test:

- **What:** the behavior it checks, in one sentence
- **Why:** the bug or risk it catches
- **Action:** add, change, or delete
- **Where:** `path/to/test_file`

Then list what you will **not** test, and why, in one line each.

If a [spec](../spec/SKILL.md) plan exists, write the list in its **Tests** section. Otherwise, show it in the chat.

### 3. Agree

Ask: "Are these the right tests?" Update the list until the user approves it.

### 4. Write and run

Write only the approved tests. For a bug fix, run the test without the fix first and confirm it fails because of the bug. Then run the tests with the change in place and report the results. If something comes up that the list did not cover, stop and ask.
