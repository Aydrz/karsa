# Karsa Installation and Usage Guide

## Prerequisites
- **Windows 10/11** with PowerShell 5.1+ (or macOS/Linux for manual `.agents/skills/` usage).
- **Git** installed and available in your terminal (`git --version`) + Git Bash on Windows.
- Optional / Companion runtimes:
  - **CodeGraph CLI (`colbymchenry/codegraph`, MIT):** Self-contained standalone bundle with its own vendored runtime (zero Node requirement; auto-installed by `Bootstrap-Skills.ps1` or on first use via skill `codegraph`).
  - **Context Mode Local OSS (`mksglu/context-mode`, ELv2):** Requires **Node.js `24.15.0+`** and Git Bash on Windows (auto-installed by `Bootstrap-Skills.ps1` when Node `>= 24.15.0` is detected; otherwise skill `context-mode` falls back cleanly to local bounded sandbox filtering).
  - **Obsidian** (for browsing Vault links visually), **Node.js 22+ & FFmpeg** (for video skills such as `hyperframes` and `remotion`), **Python 3.11+** (for `ForDoc`, `malingwarna`, `pdf`, `docx`, and analysis scripts).

## Installation Steps

### 1. Clone or Download the Starter Kit
```powershell
git clone https://github.com/Aydrz/karsa.git "My-Karsa"
cd "My-Karsa"
```
*(Tip: remove the starter `.git` folder or re-point `origin` to your own **Private** repository before recording personal notes. Never push personal information or `.env` files to a public repository.)*

### 2. Fetch 53 Upstream Skills, 3 Auto-Synced References, and Companion CLIs
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Bootstrap-Skills.ps1"
```
What this script does:
- Reads the **24 upstream GitHub repositories** configured in `5. Sistem/1. Konfigurasi/skill-sources.json` (21 skill repos incl. `juliusbrussee/caveman` + 3 `sync_reference` docs: `3. Referensi/katalog-skill-video.md`, `3. Referensi/codegraph.md`, and `3. Referensi/context-mode.md`).
- Performs a lightweight shallow clone (`--depth 1`, disabling Git LFS smudge and enabling `core.longpaths=true`).
- Copies clean skills (`UTF-8 No-BOM`, `<= 800` lines per `SKILL.md`) into `.agents/skills/` and mirrors all **61 active skills** (`8` built-in incl. `codegraph` & `context-mode` + `53` upstream) into `%USERPROFILE%\.gemini\config\skills\` (avoiding duplicates when `superpowers` is installed).
- Automatically installs the standalone **`codegraph`** CLI (and **`context-mode`** local OSS plugin when Node `>= 24.15.0` is present; pass `-SkipCompanionCli` to skip CLI installation), registers their MCP server entries cleanly in `%USERPROFILE%\.gemini\config\mcp_config.json` (`codegraph serve --mcp` and `context-mode` `server.mjs --agent gemini`, preserving all existing servers; pass `-SkipMcpConfig` to skip), and registers the weekly Windows Task Scheduler job **`Karsa-AutoUpdate`** (`-SkipAutoUpdateTask` to skip). Restart your AI editor once after bootstrap so both MCP servers load automatically on every chat.

### 3. Sync Global Rules and Multi-Runtime Skill Presets
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Install-KarsaSkills.ps1"
```
Copies the 5 modular Global Rules from `.agents/global-rules/` to `%USERPROFILE%\.gemini\config\rules/`, deploys all skills (or a named preset via `-Preset core|efficiency|academic|frontend|video|all`, `-Targets antigravity,claude,codex,cursor`, `-SafeSync`, `-Json`), and writes `.agents/skills.json` as UTF-8 without BOM.

### 4. Run the AI Onboarding Interview
Open the folder in your preferred AI coding assistant and paste the prompt from [ONBOARDING-PROMPT.md](ONBOARDING-PROMPT.md).

### 5. Verify Vault Integrity
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Tidy-Karsa.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Audit-Karsa.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Test-Karsa.ps1"
```
Verify that all three scripts finish with `Exit Code 0`.

## Updating Skills, References, and Companion CLIs
To check or pull upstream updates across all **24 tracked repositories** (including `3` `sync_reference` docs and auto-upgrading installed `codegraph` / `context-mode` CLIs):
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Update-KarsaSkills.ps1"
```
Pass `-CheckOnly` to inspect repositories with new upstream commits without overwriting local files, or `-SkipCompanionCli` to skip CLI upgrade checks.

To register (or remove) automatic weekly/daily background updates on Windows via Task Scheduler:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Register-KarsaAutoUpdate.ps1"
# Optional daily schedule or removal:
# .\5. Sistem\3. Otomasi\Register-KarsaAutoUpdate.ps1 -Frequency Daily -Time "09:00"
# .\5. Sistem\3. Otomasi\Register-KarsaAutoUpdate.ps1 -Unregister
```

## Dual-Sync Local <-> Cloud Backup (Optional)
If you store your primary Vault on a local SSD and mirror it to Google Drive or OneDrive:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Sync-Karsa.ps1" -SourcePath "D:\My-Karsa" -MirrorPath "G:\My Drive\My-Karsa"
```
