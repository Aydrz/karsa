---
title: "Context Mode - Local MCP Context-Window Sandbox (Auto-Synced Reference)"
type: reference
status: aktif
area: referensi
created: 2026-12-25
updated: 2026-12-25
tags: [jenis/reference, topik/context-mode, topik/mcp, topik/skills]
aliases: [context-mode-reference, mksglu-context-mode]
source_of_truth: false
review_cycle: monthly
---

# Context Mode - Local MCP Context-Window Sandbox (Auto-Synced Reference)

- **Upstream Repository:** [mksglu/context-mode](https://github.com/mksglu/context-mode)
- **Author & License:** Mert Koseoglu (`mksglu`) | **Elastic License 2.0 (ELv2)** *(source-available local OSS plugin; offering as a hosted/managed third-party service is prohibited by ELv2)*.
- **Hard Guard:** Never run `npx @context-mode/cli` (that connects to the separate hosted Private AI Gateway). Use only the local OSS package (`npm i -g context-mode` + `context-mode setup`; requires **Node.js `>= 24.15.0`** + Git for Windows).
- **Mandatory Companion Skill:** `.agents/skills/context-mode/SKILL.md` (auto-used for verbose tool outputs `>= 5 KB`, auto-installs when Node `>= 24.15.0`, falls back to bounded local sandbox filtering otherwise).
- **Sync Mode:** `sync_reference` via `5. Sistem/3. Otomasi/Update-KarsaSkills.ps1` and `Bootstrap-Skills.ps1` (also runs `context-mode upgrade` automatically when installed locally).
- **Latest Upstream Commit:** `15ae6ff672` (auto-synced 2026-12-25 23:56)

<!-- KARSA-AUTO-SYNC-START -->

# Install Context Mode (Local OSS Plugin)

You were asked to install Context Mode from https://github.com/mksglu/context-mode.
This repository is the **Local OSS Plugin** (npm package `context-mode`). It runs on the user's machine.
Install it with the agent's own plugin command below. The full guide: [docs/install/README.md](docs/install/README.md).

Never run `npx @context-mode/cli` unless the user explicitly asked for the Private AI Gateway (hosted or self-hosted).
That command signs in to the separate **Private AI Gateway** (Context Mode Gateway: an account and a console) and points the agent at it.

## Install

Run the lines for the user's agent. Restart the agent after the install. Each agent's page has its update and check steps.

### Claude Code ([page](docs/install/claude-code.md))

```sh
claude plugin marketplace add mksglu/context-mode
claude plugin install context-mode@context-mode
```

Remove:

```sh
claude plugin marketplace remove context-mode
```

### Codex ([page](docs/install/codex.md))

```sh
codex plugin marketplace add mksglu/context-mode
codex plugin add context-mode@context-mode
```

Codex runs a plugin hook only when it is trusted. Trust the context-mode hooks from the terminal:

```sh
npm i -g context-mode
context-mode setup --agents codex
```

Remove:

```sh
codex plugin remove context-mode@context-mode
```

### Gemini CLI ([page](docs/install/gemini.md))

```sh
gemini extensions install https://github.com/mksglu/context-mode
```

Gemini CLI asks to confirm the install. Answer `Y`.

Remove:

```sh
gemini extensions uninstall context-mode
```

### Qwen Code ([page](docs/install/qwen.md))

```sh
qwen extensions install https://github.com/mksglu/context-mode:context-mode
```

Qwen Code asks to confirm the install. Answer `Y`.

Remove:

```sh
qwen extensions uninstall context-mode
```

### Pi ([page](docs/install/pi.md))

```sh
pi install npm:context-mode
```

Remove:

```sh
pi remove npm:context-mode
```

### OMP ([page](docs/install/omp.md))

```sh
omp plugin install context-mode
```

Remove:

```sh
omp plugin uninstall context-mode
```

### OpenCode ([page](docs/install/opencode.md))

```sh
opencode plugin add context-mode
```

On OpenCode 1.19 (`opencode-ai`):

```sh
opencode plugin context-mode --global    # OpenCode 1.19
```

Remove:

```sh
opencode plugin remove context-mode              # OpenCode 2
context-mode setup --remove --agents opencode    # OpenCode 1.19, then drop it from "plugin"
```

### ZCode ([page](docs/install/zcode.md))

```sh
zcode plugins marketplace add mksglu/context-mode
zcode plugins install context-mode@context-mode
```

Remove:

```sh
zcode plugins uninstall context-mode@context-mode
```

### Copilot CLI ([page](docs/install/copilot-cli.md))

Copilot CLI has no install command of its own, so it uses the npm route:

```sh
npm i -g context-mode
context-mode setup --agents copilot-cli
```

Remove:

```sh
context-mode setup --remove --agents copilot-cli
```

### Kiro ([page](docs/install/kiro.md))

Kiro has no install command of its own, so it uses the npm route:

```sh
npm i -g context-mode
context-mode setup --agents kiro
```

Remove:

```sh
context-mode setup --remove --agents kiro
```

### VS Code (Copilot) ([page](docs/install/vscode.md))

VS Code (Copilot) has no install command of its own, so it uses the npm route:

```sh
npm i -g context-mode
context-mode setup --agents vscode
```

Remove:

```sh
context-mode setup --remove --agents vscode
```

## Remove the plugin

To remove it from one agent, run that agent's Remove lines above. If `context-mode setup` also ran for that agent, run `context-mode setup --remove --agents <id>` first; the agent's page has the exact line.

To remove it from every agent and remove the npm package:

```sh
context-mode setup --remove
npm rm -g context-mode
```

Each step: [docs/install/README.md#uninstall](docs/install/README.md#uninstall).

## Remove the Private AI Gateway

Only when the user set up the Private AI Gateway and asks to remove it: `npx @context-mode/cli disconnect`, then `npx @context-mode/cli logout`.
Run `disconnect` first: it uses the saved sign-in to find the Gateway entries in each agent's config, and `logout` deletes that sign-in.

## Keep ~/.context-mode

Never run `rm -rf ~/.context-mode`: the Local OSS Plugin and the Private AI Gateway CLI both keep files there (the plugin's indexes and backups, the Gateway sign-in).
