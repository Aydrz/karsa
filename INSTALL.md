# Karsa Installation and Usage Guide

## Prerequisites
- **Windows 10/11** with PowerShell 5.1+ (or macOS/Linux for manual `.agents/skills/` usage).
- **Git** installed and available in your terminal (`git --version`) + Git Bash on Windows.
- Optional / Companion runtimes:
  - **CodeGraph CLI (`colbymchenry/codegraph`, MIT):** Self-contained standalone bundle with its own vendored runtime (zero Node requirement; installed only when you opt in with `-InstallCompanionTools` / `-FullSetup` or on first use via skill `codegraph`).
  - **Context Mode Local OSS (`mksglu/context-mode`, ELv2):** Requires **Node.js `24.15.0+`** and Git Bash on Windows (installed only when you opt in with `-InstallCompanionTools` / `-FullSetup` and Node `>= 24.15.0` is detected; otherwise skill `context-mode` falls back cleanly to local bounded sandbox filtering).
  - **Obsidian** (for browsing Vault links visually), **Node.js 22+ & FFmpeg** (for video skills such as `hyperframes` and `remotion`), **Python 3.11+** (for `ForDoc`, `malingwarna`, `pdf`, `docx`, and analysis scripts).

## Installation Steps

### 1. Clone or Download the Starter Kit
```powershell
git clone https://github.com/Aydrz/karsa.git "My-Karsa"
cd "My-Karsa"
```
*(Tip: remove the starter `.git` folder or re-point `origin` to your own **Private** repository before recording personal notes. Never push personal information or `.env` files to a public repository.)*

### 2. Fetch 50 Verified Upstream Skills & 3 Auto-Synced References

**Safe Default (recommended first run - zero OS, MCP, or Task Scheduler mutations):**
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Bootstrap-Skills.ps1"
```
What the safe default does:
- Reads the **21 verified upstream GitHub repositories** in `5. Sistem/1. Konfigurasi/skill-sources.json` (`18` skill repos yielding `50` upstream skills with `0` skips + `3` `sync_reference` docs: `3. Referensi/katalog-skill-video.md`, `3. Referensi/codegraph.md`, and `3. Referensi/context-mode.md`).
- Performs a lightweight shallow clone (`--depth 1`, disabling Git LFS smudge and enabling `core.longpaths=true`).
- Copies clean skills (`UTF-8 No-BOM`, `<= 800` lines per `SKILL.md`) into `.agents/skills/` and mirrors all **57 active skills** (`7` built-in + `50` upstream) into `%USERPROFILE%\.gemini\config\skills\` (avoiding duplicates when `superpowers` is installed and never overwriting `.sakha-managed.json`).

**Opt-In Full Setup (Companion CLIs + MCP Auto-Wiring + Weekly Task Scheduler):**
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Bootstrap-Skills.ps1" -FullSetup
```
Or pick individual opt-in flags:
- `-InstallCompanionTools`: installs standalone `codegraph` CLI (MIT) and `context-mode` local OSS plugin (ELv2, if Node `>= 24.15.0`).
- `-WireMcp`: safely merges `codegraph serve --mcp` and `context-mode` (`server.mjs --agent gemini`) into `%USERPROFILE%\.gemini\config\mcp_config.json` without touching existing servers.
- `-RegisterAutoUpdate`: registers the weekly Windows Task Scheduler job `Karsa-AutoUpdate`.

Restart your AI IDE once after `-WireMcp` / `-FullSetup` so both MCP servers load on every chat.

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
To check or pull upstream updates across all **21 tracked repositories** (including `3` `sync_reference` docs and non-interactive upgrade of installed `codegraph` / `context-mode` CLIs):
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
