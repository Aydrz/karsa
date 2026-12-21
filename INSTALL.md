# Karsa Installation and Usage Guide

## Prerequisites
- **Windows 10/11** with PowerShell 5.1+ (or macOS/Linux for manual `.agents/skills/` usage).
- **Git** installed and available in your terminal (`git --version`).
- Optional: **Obsidian** (for browsing Vault links visually), **Node.js 22+ & FFmpeg** (for video skills such as `hyperframes` and `remotion`), **Python 3.11+** (for `malingwarna`, `pdf`, `docx`, and analysis scripts).

## Installation Steps

### 1. Clone or Download the Starter Kit
```powershell
git clone https://github.com/Aydrz/karsa.git "My-Karsa"
cd "My-Karsa"
```
*(Tip: remove the starter `.git` folder or re-point `origin` to your own **Private** repository before recording personal notes. Never push personal information or `.env` files to a public repository.)*

### 2. Fetch 49 Upstream Skills and Auto-Synced Reference Catalog from Upstream Authors
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Bootstrap-Skills.ps1"
```
What this script does:
- Reads the 21 upstream GitHub repositories configured in `5. Sistem/1. Konfigurasi/skill-sources.json` (20 skill repos + 1 `sync_reference` video skills catalog synced into `3. Referensi/katalog-skill-video.md`).
- Performs a lightweight shallow clone (`--depth 1`, disabling Git LFS smudge and enabling `core.longpaths=true`).
- Copies clean skills (`UTF-8 No-BOM`, `<= 800` lines per `SKILL.md`, skipping oversized demo trees) into `.agents/skills/` and mirrors them into `%USERPROFILE%\.gemini\config\skills\` (avoiding duplicates when `superpowers` is installed).

### 3. Sync Global Rules and Antigravity Configuration
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Install-KarsaSkills.ps1"
```
Copies the 5 modular Global Rules from `.agents/global-rules/` to `%USERPROFILE%\.gemini\config\rules/` and writes `.agents/skills.json` as UTF-8 without BOM.

### 4. Run the AI Onboarding Interview
Open the folder in your preferred AI coding assistant and paste the prompt from [ONBOARDING-PROMPT.md](ONBOARDING-PROMPT.md).

### 5. Verify Vault Integrity
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Tidy-Karsa.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Audit-Karsa.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Test-Karsa.ps1"
```
Verify that all three scripts finish with `Exit Code 0`.

## Updating Skills
To check or pull upstream updates across the 21 tracked repositories (including `sync_reference` notes):
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Update-KarsaSkills.ps1"
```
Pass `-CheckOnly` to inspect repositories with new upstream commits without overwriting local files.

## Dual-Sync Local <-> Cloud Backup (Optional)
If you store your primary Vault on a local SSD and mirror it to Google Drive or OneDrive:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Sync-Karsa.ps1" -SourcePath "D:\My-Karsa" -MirrorPath "G:\My Drive\My-Karsa"
```
