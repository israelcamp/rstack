# Claude FFF

Part of rstack; lives in `fff/`.

Use the FFF search library used by OpenCode for file and folder suggestions in Claude Code's terminal `@` picker. This is a standalone adapter, not an official OpenCode or Anthropic plugin.

The launcher indexes your current directory, starts Claude Code, forwards its arguments, and stops the search server when Claude exits. The server keeps the FFF index in memory between searches.

## Install

Clone [rstack](https://github.com/israelcamp/rstack), open a terminal in its directory, and run:

```sh
./install.sh fff
```

(`./install.sh` or `./install.sh all` also installs the skills and status line.)

Open a new terminal, then run `claude-fff` from the project you want to search. Sign in to Claude Code when prompted on your first launch.

The installer:

- Copies the app to `~/.local/share/claude-fff` and creates `~/.local/bin/claude-fff`. You can delete the downloaded repository afterward.
- Reuses Node.js 22+ and npm when available, or downloads Node.js 24 LTS and npm into the app's private `runtime` directory. Downloads are verified against Node.js's published SHA-256 checksums.
- Reuses Claude Code when available, or installs it with [Anthropic's native installer](https://code.claude.com/docs/en/setup).
- Installs the pinned FFF dependency and checks that the native module loads.
- Adds the command directory to `.zshrc`, `.bashrc`, and `.bash_profile`, preserving existing contents and backing up existing files before changes. Rerunning the installer does not duplicate these additions.

No `sudo` is required. Installation needs internet access, Bash, `curl`, `tar`, and either `shasum` or `sha256sum` when downloading Node.js. macOS includes these tools; on minimal Linux systems, install missing tools using your system package manager first. Claude Code requires a subscription or another supported authentication method.

The installer supports macOS and glibc-based Linux, on x64 or ARM64, including WSL. Native Windows and Alpine/musl are not supported. FFF compatibility depends on the pinned SDK's available native binaries.

### Custom paths and shells

```sh
CLAUDE_FFF_INSTALL_DIR="$HOME/apps/claude-fff" \
CLAUDE_FFF_BIN_DIR="$HOME/bin" \
./install.sh fff --no-shell
```

Both paths must be absolute. `--no-shell` skips shell startup changes; add the chosen command directory to PATH yourself. Fish and other shells require manual PATH configuration. Run `./install.sh --help` for options.

## Picker configuration

The launcher configures the picker automatically for its session with Claude Code's [`--settings` option](https://code.claude.com/docs/en/cli-reference). Existing user and project settings are preserved. No per-project setup is needed. Use `claude` for a regular session without FFF.

When run in a terminal, the installer asks whether `claude` should start FFF by default. If you answer yes, it adds these lines, tagged `# claude-fff default`, to the same shell startup files:

```sh
claude() { claude-fff "$@"; } # claude-fff default
claude-normal() { command claude "$@"; } # claude-fff default
```

Then `claude` starts a session with FFF and `claude-normal` starts plain Claude Code. Rerun the installer and answer no to remove them. When the installer cannot ask (no terminal), it leaves your earlier choice unchanged. `--no-shell` skips the question.

The launcher invokes the underlying Claude executable directly, so the `claude` function does not call itself.

Migrating from the old manual setup: remove your old machine-specific `claude` function and manually added `fileSuggestion` settings.

## Usage

Each FFF session tries localhost port `43871`, then `43872`, and so on until it can bind an available port. The launcher passes that port to Claude's picker settings for its session, so multiple projects can run at the same time. Run Claude from the project you want to search:

```sh
cd /path/to/project
claude-fff
```

Type `@` followed by part of a file or folder name. Arguments work normally:

```sh
claude-fff --resume
```

Exit Claude normally to stop its FFF server. Cleanup also runs on interrupt, hangup, and termination signals; a forced kill or system crash cannot run shell cleanup.

Bypass the wrapper when needed:

```sh
command claude --version
```

Run the installed command directly if its directory is not on PATH:

```sh
"$HOME/.local/bin/claude-fff"
```

In VS Code, enable **Extensions → Claude Code → Use Terminal** to use this CLI customization. Support for the graphical chat panel's picker has not been verified. When launching from the extension rather than your shell, run `claude-fff` in the terminal; the extension does not automatically invoke this wrapper.

## Update

Exit running FFF sessions, then update from your local clone:

```sh
cd /path/to/rstack
git pull --ff-only
./install.sh fff
```

Start a new session with `claude-fff` from your project directory. The installer updates the installed app; pulling the repository alone does not update that separate copy. No uninstall or Claude settings changes are needed.

If you downloaded a ZIP instead of cloning, download and extract the latest version from GitHub and run `./install.sh fff` from the extracted directory. This also works if you deleted your original download after installing.

Use the same `CLAUDE_FFF_INSTALL_DIR` and `CLAUDE_FFF_BIN_DIR` overrides if you chose custom directories, and `--no-shell` if you want to skip shell startup changes. Existing Claude Code installations are left in place.

If you change your Node.js installation or remove an nvm-managed version, rerun the installer to refresh the runtime path recorded in the launcher.

## Development and testing

From the `fff/` directory, run `npm install` and `bash claude-fff.sh` to use it directly. Run the isolated installer and launcher checks with `bash tests/smoke.sh`.

Run `node tests/ports.mjs` after installing dependencies to check port retries, concurrent project searches, picker configuration, and cleanup. This test requires localhost ports `43871` through `43875` to be free before it starts.

### Manual testing

Start the server in one terminal:

```sh
node "$HOME/.local/share/claude-fff/server.mjs" /path/to/project
```

From another terminal, use the port printed by the server (replace `43871` below if needed):

```sh
curl --silent --show-error --fail \
  --header 'Content-Type: application/json' \
  --data '{"query":"src"}' \
  http://127.0.0.1:43871/search
```

Press Ctrl+C in the server terminal to stop it.

## Troubleshooting

- **Ports in use:** the server automatically skips occupied ports. The launcher prints the selected URL; each session uses its own server and picker settings. Other startup errors are reported rather than retried.
- **Wrong project's results:** the server indexes the directory where you launched the wrapper. Exit and restart from the intended project root. Resuming a session in another directory or using `--worktree` does not retarget the index.
- **No suggestions:** test the curl command above, check that the project is trusted, and avoid overriding `--settings` when using the wrapper. Managed policies and safe mode can disable custom suggestion commands.
- **Native module fails:** rerun the installer and check FFF's supported platforms. The installer reports an error if the pinned SDK cannot load its native module.
- **Folder selection differs from OpenCode:** this adapter replaces search suggestions only. It does not port OpenCode's attachment handling or line-range syntax.

## Removal

For the default installation:

```sh
rm -rf "$HOME/.local/share/claude-fff"
rm -f "$HOME/.local/bin/claude-fff"
```

Remove lines marked `# claude-fff PATH` from your shell startup files and lines marked `# claude-fff default`. Use your custom paths if applicable. Claude Code and its configuration are retained; see [Anthropic's uninstall instructions](https://code.claude.com/docs/en/setup#uninstall-claude-code) to remove Claude Code too.

## References

- [Claude Code custom file suggestions](https://code.claude.com/docs/en/settings-reference#filesuggestion)
- [FFF Node/Bun SDK](https://github.com/dmtrKovalenko/fff#node--bun-sdk)
- [Claude Code VS Code terminal mode](https://code.claude.com/docs/en/vs-code#switch-to-terminal-mode)
