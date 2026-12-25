---
name: codegraph
description: >
  Mandatory semantic code intelligence skill powered by CodeGraph (colbymchenry/codegraph, MIT).
  Auto-use BEFORE multi-file grep/read loops whenever exploring a codebase, tracing call paths,
  checking blast radius before edits, or answering "how does X work" / "where is Y". Auto-installs
  the standalone CodeGraph CLI and indexes the project on first use when missing.
---

# CodeGraph - Mandatory Semantic Code Intelligence

> **Upstream Credit & License:** Powered by [colbymchenry/codegraph](https://github.com/colbymchenry/codegraph) by **Colby McHenry** (**MIT License**). Full upstream documentation is auto-synced in `3. Referensi/codegraph.md`.

## 1. When to Auto-Use (Default for Codebases)
Trigger this skill automatically BEFORE running iterative grep + file-read loops on any source-code repository:
- Answering architecture, "how does X work", "where is Y", or bug-tracing questions.
- Tracing call paths between symbols (`A -> B`, including callbacks, JSX, and dynamic dispatch).
- Inspecting callers, callees, and blast radius before modifying or refactoring a symbol.
- Reading a named symbol or file with its surrounding call relationships in one round-trip.

Do NOT use CodeGraph on non-code note folders, system directories (`C:\Windows`, `/`, `~/.ssh`, `~/.config`), or plain config/doc files (read those directly).

## 2. Auto-Install & Index on First Use
Before querying a codebase, check whether the `codegraph_explore` MCP tool or `codegraph` CLI is available:

1. **Check availability:**
   - If `codegraph_explore` MCP tool is already present in this session, call it directly.
   - Otherwise check CLI: `codegraph --version` (on Windows also check `%LOCALAPPDATA%\codegraph\current\bin\codegraph.cmd`).
2. **Auto-install standalone CLI when missing** (bundles its own runtime, zero Node version dependency):
   - **Windows PowerShell:**
     ```powershell
     irm https://raw.githubusercontent.com/colbymchenry/codegraph/main/install.ps1 | iex
     ```
     *(Fallback if PowerShell script is blocked: `npm i -g @colbymchenry/codegraph`)*
   - **macOS / Linux:**
     ```bash
     curl -fsSL https://raw.githubusercontent.com/colbymchenry/codegraph/main/install.sh | sh
     ```
3. **Wire MCP server safely:**
   - Run `codegraph install --yes` (or inspect first with `codegraph install --print-config antigravity` so Karsa's global rules directory stays free of duplicate standalone rule files).
4. **Build per-project index (once per code repo):**
   - Run `codegraph init --yes` inside the project root (creates `.codegraph/`, auto-synced on save).
   - Never run `codegraph init` inside a secrets directory or system root.

## 3. Query Playbook
- **Prefer `codegraph_explore` (MCP) or `codegraph explore "<query>"` (CLI)** over raw grep/read loops.
- **Architecture / bug / symbol lookup:** Pass a natural-language question or exact symbol/file names. Treat returned line-numbered verbatim source as already read and safe to edit from.
- **Flow tracing:** Pass both endpoints (e.g. `codegraph explore "handleSubmit persistOrder"`) to get the call path and source in one call.
- **Other CLI helpers when needed:** `codegraph status`, `codegraph callers <symbol>`, `codegraph callees <symbol>`, `codegraph impact <symbol>`, `codegraph sync`.

## 4. Staleness & Anti-Patterns
- **Do not re-verify fresh CodeGraph output with grep.** Results come from full AST parsing.
- **Respect staleness banners:** If output warns that specific files were edited after the last sync, read ONLY those listed files directly; trust every unflagged file.
- **Outdated index version warning:** Ask before rebuilding with `codegraph index` if an older engine built the index.

## 5. Auto-Update
- `Update-KarsaSkills.ps1` automatically syncs `3. Referensi/codegraph.md` from `colbymchenry/codegraph` and runs `codegraph upgrade` whenever `codegraph` is installed locally.
- Manual check: `codegraph upgrade --check` or `codegraph upgrade`.
