# Global rules

- Do not add, change, or delete tests unless I approved them. Propose the tests first, following the `what-to-test` skill. Never change a test only to make it pass.
- In a Rex terminal (`REX_BLOCK` is set), name the tab on the first request that shows the task: `rex window rename "<name> ~ <folder>"`. `<name>` is two to four lowercase words joined by hyphens, such as `fix-login-redirect`. `<folder>` is the last part of the working directory, such as `rstack`. Keep the name if it still fits the work.
- Follow `AGENTS.md` files even when Claude Code does not load them, which happens when a `CLAUDE.md` or `CLAUDE.local.md` exists. If the repo root or working directory has an `AGENTS.md` that is not in your context, read it before you start. Before working in a subfolder, do the same for the `AGENTS.md` in it or in the folders between it and the root.
