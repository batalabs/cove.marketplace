# Cove plugin for Claude Code

This plugin connects Claude Code to Cove. It adds four hooks, one command (`/cove:guards`) and one skill:

| Hook | Command | What it does |
|---|---|---|
| SessionStart | `cove hook session-start` | Checks the server and starts `cove serve` in the background in local mode. Shows a one-time welcome. |
| UserPromptSubmit | `cove hook prompt` (3 s) | Adds up to 3 matching decisions and 3 lessons to the prompt. Recall has a 1.5 s budget. |
| PostToolUseFailure | `cove hook tool-failure` (3 s) | When a Bash or PowerShell command fails, recalls with the command and the tail of its error, and adds up to 2 clearly matching lessons next to the error. Each lesson shows once per session. |
| Stop | `cove hook stop` (10 s) | After at least 2 new replies, scrubs the new part of the session on this machine and queues it for lesson extraction. |

**Guards** use one more hook, `PreToolUse` (`cove hook pre-tool`), which checks the team's active guards before every Bash, PowerShell or file-edit call. A `warn` guard adds its message to the agent's context; a `block` guard denies the call with the message as the reason. It is on by default, but it lives in `~/.claude/settings.json` (or `$CLAUDE_CONFIG_DIR/settings.json`) rather than in the plugin: the first session adds it there, keeps a backup, and says so. That way turning it off removes it. On Windows every hook call starts Git Bash (about half a second), and a hook that only checks a flag still pays that.

The plugin's one command controls it: `/cove:guards off` removes the hook and remembers the choice, `/cove:guards on` adds it back, and `/cove:guards` shows whether it is on. The CLI equivalent is `cove guard hook on|off|status`. Changes apply from the next session.

Every hook fails open. A hook never blocks or breaks a session, and it only shows a message when you need to act (sign in, update, server down), at most once a day.

## Install

1. Install the `cove` CLI. macOS and Linux: `curl -fsSL https://github.com/batalabs/cove.marketplace/releases/latest/download/install.sh | sh`. Windows (PowerShell): `irm https://github.com/batalabs/cove.marketplace/releases/latest/download/install.ps1 | iex`. The scripts download the latest release from [batalabs/cove.marketplace](https://github.com/batalabs/cove.marketplace/releases) and check its checksum.

2. Sign in: `cove login --server https://app.coved.sh` (or your company's own Cove server).

3. In Claude Code, add the Cove marketplace and install the plugin:

   ```
   /plugin marketplace add batalabs/cove.marketplace
   /plugin install cove@cove
   ```

   The CLI equivalents are `claude plugin marketplace add batalabs/cove.marketplace` and `claude plugin install cove@cove`.

4. Restart Claude Code and run `cove doctor`. The plugin check should pass.

## Local or cloud

- **Cloud:** described above. `cove login --server URL` reads the sign-in method from the server: email sign-in on app.coved.sh, or OIDC on a self-hosted server (override with `--issuer`, `--client-id`, `--scopes`). Without a local browser, add `--device`. With an API token instead, add `--token` and paste the token (or pipe it in). The token is saved to `~/.cove/token.json` (mode 0600); OIDC tokens refresh themselves. `COVE_URL` overrides the server.
- **Local:** without `cove login`, the hooks talk to `http://127.0.0.1:7420` and start `cove serve` when it is not running. The pid is kept in `~/.cove/serve.pid` and the log in `~/.cove/logs/serve.log`. No sign-in is needed.

## Settings the hooks read

- `COVE_SHARED_ADR_DIR`: a shared decisions folder, read together with the repo's `docs/adr`.
- `COVE_CAPTURE_OUTSIDE_GIT=1`: capture sessions outside a git repository. They are skipped by default.
- `COVE_DATA_DIR`: the state folder (default `~/.cove`). Cursors live in `state/sessions/`.

## Privacy

- `cove pause` stops all sending and recall on this machine until `cove resume`. Work done while paused is never sent later.
- The Stop hook scrubs secrets and personal data before anything leaves the machine. If scrubbing fails, nothing is sent.
