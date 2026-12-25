---
name: context-mode
description: >
  Mandatory context-window protection skill powered by Context Mode (mksglu/context-mode,
  Elastic License 2.0 / ELv2). Auto-use whenever running verbose shell commands, test/build logs,
  large JSON/CSV/diff dumps, or web fetches (>= 5 KB raw output) that would bloat context.
  Auto-installs the local OSS plugin when Node >= 24.15.0 is available, or enforces bounded
  sandbox output filtering as a safe zero-bloat fallback.
---

# Context Mode - Mandatory Context-Window Protection

> **Upstream Credit & License:** Powered by [mksglu/context-mode](https://github.com/mksglu/context-mode) by **Mert Koseoglu (`mksglu`)** (**Elastic License 2.0 / ELv2**, source-available local OSS plugin; offering as a hosted/managed third-party service is prohibited by ELv2). Full upstream install guide is auto-synced in `3. Referensi/context-mode.md`.

## 1. Hard Safety Gate (Local OSS Only)
- **NEVER run `npx @context-mode/cli`** unless the user explicitly asks for the separate hosted Private AI Gateway.
- Always use the **Local OSS Plugin** (`npm i -g context-mode` + `context-mode setup`, or the agent's native plugin install command in `3. Referensi/context-mode.md`).
- Everything runs locally on SQLite FTS5 with zero telemetry.

## 2. When to Auto-Use (Default for Large Outputs)
Trigger this skill automatically whenever a command or fetch could return `>= 5 KB` of raw output:
- Test suites, build logs, dependency trees, `git log`, large diffs, browser snapshots.
- API responses, large JSON/CSV/SQL dumps, or multi-page documentation fetches.
- Multi-command diagnostic batches where only summary metrics or failing lines matter.

## 3. Auto-Install & Prerequisite Check on First Use
1. **If `ctx_execute` / `ctx_search` MCP tools are already loaded:** Use them immediately.
2. **If not loaded yet, check local prerequisites before installing:**
   - Run `node -v`. Context Mode v2 requires **Node.js `>= 24.15.0`** (uses built-in `node:sqlite`) and **Git for Windows** (Git Bash) on Windows.
   - **When Node `>= 24.15.0` is available:**
     ```powershell
     npm i -g context-mode
     context-mode setup --yes
     context-mode doctor
     ```
     *(Or use your host's native plugin command from `3. Referensi/context-mode.md`, then restart the host and run `/ctx-doctor`.)*
   - **When Node `< 24.15.0`:** Report the Node `>= 24.15.0` requirement honestly once and immediately switch to **Section 4B (Fallback Sandbox Discipline)** so context protection still works immediately.

## 4. Execution Playbook

### 4A. With Context Mode MCP Loaded
- **`ctx_execute` / `ctx_batch_execute`:** Run shell/Python/JS scripts inside the local sandbox and print ONLY the distilled summary or matching lines.
- **`ctx_index` + `ctx_search`:** Index large markdown/JSON/log outputs into local SQLite FTS5 and retrieve only targeted BM25 snippets.
- **`ctx_fetch_and_index`:** Fetch web pages/docs into FTS5 instead of dumping raw HTML into chat.
- **Diagnostics & maintenance:** `/ctx-doctor` (`context-mode doctor`), `/ctx-stats` (token savings report), `/ctx-upgrade` (`context-mode upgrade`).

### 4B. Fallback Sandbox Discipline (When MCP Not Loaded or Node < 24.15.0)
Keep raw tool output out of context even without the MCP server:
- Filter and summarize inside the script/command itself (return counts, pass/fail status, first 30 error lines, or compact JSON instead of raw multi-kilobyte dumps).
- Write bulky raw logs to a scratch file and inspect only matching slices.
- Batch independent checks into one compact script call.

## 5. Auto-Update
- `Update-KarsaSkills.ps1` automatically syncs `3. Referensi/context-mode.md` from `mksglu/context-mode` and runs `context-mode upgrade` whenever `context-mode` is installed locally (and Node `>= 24.15.0`).
