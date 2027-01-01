---
name: describe
description: Explain how a feature works, with examples, diagrams, how to run it, inputs, outputs, errors, logs, and critical steps. Writes Markdown, or HTML when that is easier to read. Use when the user types /describe, or asks for written documentation of a feature. Do not use for a question about how something works: answer that in the chat.
---

# Describe

Explain how one feature works, so that a person or agent can understand it, run it, and debug it.

## Rules

- Do not change any code. Only read, and write the description file.
- Base every statement on the code. Link to sources as `path/to/file:line`.
- Mark anything you inferred but did not confirm as **(not verified)**.
- Only run commands that read, or that the project documents as safe to run, like a dry run or `--help`. Do not run commands that change data, send messages, or cost money.
- The reader is a developer who is new to this feature. Cover the feature fully: every step, input, output, error, and log that matters. But write so a person can follow it, not like a code dump.
- Explain in plain words. Say why things happen, not only what happens. Define project-specific terms the first time they appear.
- Skip a section only when it truly does not apply to this feature.

## Steps

### 1. Agree on the feature

Confirm with the user:

- **Which feature**, and where it starts, for example an endpoint, a command, a page, or a function.
- **Where to look.** If the user names files or folders, start there. If you find that a smaller set of files is enough, tell the user which ones. Do not read the rest.

### 2. Trace the feature

Follow the feature from its entry point to its result: the steps, the data, other parts it calls, and where it can fail. Note the logs it writes and the configuration it needs.

### 3. Choose the format

- **Markdown** by default. Use Mermaid code blocks for diagrams.
- **HTML** when interaction helps, for example many steps to click through, a large diagram, or tabs for different cases. Make it one file that opens in a browser with no build step. Use a dark theme only. Keep it simple: plain HTML and CSS, and a small script only if the interaction needs one.

### 4. Write the file

Save it as `docs/features/<feature-name>.md`, or `.html`. `<feature-name>` is a short kebab-case name. If the project already has a docs folder with its own layout, follow that and tell the user. If the file already exists, update it instead of creating a new one. The description file belongs in git.

Use this template:

```markdown
# <Feature name>

## Summary
<What the feature does and why it exists, in two or three sentences.>

## How it works
1. <Step, with a link to the code.>
2. <Next step.>

## Diagram
<A Mermaid flowchart or sequence diagram of the steps above.>

## How to run
<Commands, URLs, or UI steps. Include any setup or configuration needed.>

## Inputs
| Name | Type | Required | Description |
|------|------|----------|-------------|

## Outputs
<What a success looks like: return value, response, file, or screen.>

## Errors
| Error | Cause | How to fix |
|-------|-------|------------|

## Logs
- <Log message or location to check, and what it tells you.>

## Critical steps
- <Steps where failure breaks everything, or that are hard to undo, such as writing data, payments, or external calls.>

## Examples
<One normal case and one failing case, each with input and output.>

## Important files
- `path/to/file`: <role in the feature>

## Limits and known issues
- <What the feature does not do, edge cases, open bugs.>
```

### 5. Tell the user

Give the file path and a two-line summary. List anything marked **(not verified)**, so the user can check it.
