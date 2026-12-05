<a href="https://coved.sh">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/hero-dark.png">
    <img alt="Cove: your team's lessons, in every session. A Claude Code prompt gets two relevant lessons from the team before the agent answers." src="assets/hero-light.png">
  </picture>
</a>

<p align="center">
  <a href="https://github.com/batalabs/cove.marketplace/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/batalabs/cove.marketplace?style=flat-square&label=release&color=0d9488"></a>
  <img alt="macOS, Linux and Windows" src="https://img.shields.io/badge/macOS%20%C2%B7%20Linux%20%C2%B7%20Windows-amd64%20%26%20arm64-555?style=flat-square">
  <a href="https://coved.sh"><img alt="coved.sh" src="https://img.shields.io/badge/coved.sh-website-0d9488?style=flat-square"></a>
</p>

<p align="center">
  <a href="#install"><b>Install</b></a> &nbsp;·&nbsp;
  <a href="#how-it-works"><b>How it works</b></a> &nbsp;·&nbsp;
  <a href="#privacy"><b>Privacy</b></a> &nbsp;·&nbsp;
  <a href="https://app.coved.sh"><b>Open the app</b></a>
</p>

<br>

Every team relearns the same things. The cache that stampedes when all keys expire together. The test that only fails on Windows. The decision to run exports on the worker queue that nobody wrote down. Your agent starts each session knowing none of it.

**Cove gives your agent the team's memory.** It captures what each Claude Code session learned, turns it into short lessons, and hands the few that clearly match to the agent before the next prompt, so a mistake made once stays made once.

<table>
<tr>
<td width="33%" valign="top">

**Recall that stays quiet**<br>
Up to three lessons and three decisions, only when they stand clearly above the rest. A prompt like "ok push" gets nothing.

</td>
<td width="33%" valign="top">

**Lessons that earn trust**<br>
Every recall and every applied fix is counted, so you can see which lessons help. Reviewed lessons that agents actually apply rank first.

</td>
<td width="33%" valign="top">

**Scrubbed on your machine**<br>
Secrets and personal data are removed before anything leaves your laptop. If scrubbing fails, nothing is sent.

</td>
</tr>
</table>

## Install

**1. Install the `cove` CLI.** The plugin's hooks call it.

```sh
# macOS and Linux
curl -fsSL https://github.com/batalabs/cove.marketplace/releases/latest/download/install.sh | sh
```

```powershell
# Windows (PowerShell)
irm https://github.com/batalabs/cove.marketplace/releases/latest/download/install.ps1 | iex
```

The script picks the build for your system, checks it against the release's `checksums.txt`, and puts `cove` in `~/.local/bin` (Windows: `%LOCALAPPDATA%\Programs\cove`). Prefer to do it by hand? Download an archive from [Releases](https://github.com/batalabs/cove.marketplace/releases/latest).

**2. Sign in.** This opens your browser and asks you to approve.

```sh
cove login --server https://app.coved.sh
```

No browser on this machine? Add `--device`. If your company runs its own Cove server, use its address instead.

**3. Add the plugin.** Inside Claude Code:

```text
/plugin marketplace add batalabs/cove.marketplace
/plugin install cove@cove
```

Restart Claude Code (open a new terminal first if the installer changed your `PATH`), then check everything with:

```sh
cove doctor
```

> [!TIP]
> Already have history? `cove import --to-cloud --dry-run` lists the Claude Code and Codex sessions already on your disk. Drop `--dry-run` to send them, scrubbed, so Cove starts with your past lessons instead of an empty page.

## How it works

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/how-it-works-dark.png">
  <img alt="The loop: a session ends and is scrubbed on your machine; a model extracts lessons on the Cove server; the team curates them in the web app; the agent gets the matching ones in Claude Code, and the next session starts smarter." src="assets/how-it-works-light.png">
</picture>

The plugin adds four hooks to Claude Code. Every one fails open: if Cove is down, slow or not installed, your session carries on as if it weren't there.

| When | What Cove does |
|---|---|
| **A session starts** | Checks the connection, and tells you (at most once a day) if something needs fixing. |
| **You send a prompt** | Adds the lessons and decisions that clearly match, within a 1.5 second budget. |
| **A command fails** | Recalls with the command and its error, and puts up to two matching lessons next to it. |
| **The agent replies** | Scrubs the new part of the session on your machine and queues it for lesson extraction. |

**Guards** go one step further: when the team marks a command as a known mistake, Cove warns about it or blocks it before it runs. Turn them off any time with `/cove:guards off`.

The agent can also look things up itself: the plugin's skill teaches it `cove recall <query>` and `cove lesson <id>`, and to propose a decision when you confirm one.

## See what your team knows

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/map-dark.png">
  <img alt="The Cove web app's map: lessons clustered by meaning into topics such as cache, encoding, flaky, migration and timeout." src="assets/map-light.png">
</picture>

The web app at [app.coved.sh](https://app.coved.sh) shows every lesson with its track record: how often it was recalled, how often agents applied it, and who reviewed it. Ratify the good ones so they rank higher, retire the stale ones, browse topics, and invite your team.

## Privacy

- **Scrubbed before it leaves.** The Stop hook removes secrets and personal data on your machine. Placeholders such as `[EMAIL_1]` or `[REDACTED:github_token]` in lessons are expected.
- **Fails closed.** If scrubbing fails, nothing is sent.
- **Pause any time.** `cove pause` stops all sending and recall on the machine until `cove resume`. Work done while paused is never sent later.
- **Your repos only.** Sessions outside a git repository are skipped unless you opt in.

## Updating

Run the install command again to get the latest `cove`, and update the plugin from `/plugin` in Claude Code.

<details>
<summary><b>Install options</b></summary>

<br>

| Variable | What it does |
|---|---|
| `COVE_VERSION` | Install a given release, for example `0.7.0`. Default: the latest. |
| `COVE_INSTALL_DIR` | Where to put `cove`. Default: `~/.local/bin`, or `%LOCALAPPDATA%\Programs\cove` on Windows. |
| `COVE_NO_MODIFY_PATH` | Windows only: leave your user `PATH` alone. |

</details>

<details>
<summary><b>Codex</b></summary>

<br>

Cove works with Codex too. After installing the CLI and signing in:

```sh
cove codex install     # adds Cove's hooks to ~/.codex/hooks.json
cove codex status
```

</details>

<details>
<summary><b>What's in this repository</b></summary>

<br>

- `plugin/` is the Claude Code plugin: hooks, the `/cove:guards` command and the `cove` skill. See [plugin/README.md](plugin/README.md) for every hook and setting.
- `.claude-plugin/marketplace.json` makes this repository a Claude Code marketplace.
- `install.sh` and `install.ps1` install the `cove` CLI from [Releases](https://github.com/batalabs/cove.marketplace/releases).

Everything here is published automatically from each Cove release.

</details>

<br>

<p align="center">
  <a href="https://coved.sh">coved.sh</a> &nbsp;·&nbsp; <a href="https://app.coved.sh">app.coved.sh</a>
</p>
