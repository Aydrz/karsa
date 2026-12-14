<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="brand/svg/karsa-banner-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="brand/svg/karsa-banner-light.svg">
    <img alt="Karsa - AI Personal Memory Vault" src="brand/svg/karsa-banner-dark.svg" width="100%">
  </picture>
</p>

<p align="center">
  <strong>Offline-first AI personal memory vault and 64-skill ecosystem</strong><br>
  Long-term AI memory, anti-slop rules, the <code>ForDoc</code> document engine, the <code>yama</code> reality arbiter, and 64 curated skills across AI coding assistants.
</p>

<p align="center">
  <a href="https://github.com/Aydrz/karsa/releases/latest">
    <img src="https://img.shields.io/badge/Download-Karsa%20v1.0.0%20Starter%20ZIP-1e6bf1?style=for-the-badge" alt="Download Karsa v1.0.0 Starter ZIP" />
  </a>
  &nbsp;
  <a href="docs/media/karsa-promo.mp4">
    <img src="https://img.shields.io/badge/Watch-Promo%20Video%20(25s)-0f172a?style=for-the-badge" alt="Watch Karsa Promo Video" />
  </a>
</p>

---

# Karsa

Karsa is an offline-first starter kit for running a personal AI memory vault. It stores project context, session history, writing rules, and 64 agent skills in plain local files that work across Antigravity, Claude Code, Cursor, Windsurf, GitHub Copilot, Cline, and ChatGPT.

Download the latest release ZIP or clone the repository, run one PowerShell bootstrap script to pull all third-party skills directly from their original authors, then paste the onboarding prompt so your AI assistant fills the vault with your profile, preferences, and active projects.

## Promo Video

<p align="center">
  <a href="https://github.com/Aydrz/karsa/releases/download/v1.0.0/karsa-promo.mp4">
    <img src="docs/media/karsa-preview.gif" alt="Karsa 25-Second Promo Video Preview" width="100%" />
  </a>
</p>

<p align="center">
  <sub>Auto-playing animated preview. Click the preview to watch or download the full 1080p HD MP4 with audio (<a href="https://github.com/Aydrz/karsa/releases/download/v1.0.0/karsa-promo.mp4">Direct HD MP4</a> | <a href="docs/media/karsa-promo.mp4">Repository MP4</a>).</sub>
</p>

## What is included

- **Ordered vault topology (`1..6`):** Clean numbered directories (`01 - AI START HERE.md`, `02 - MASTER DIRECTORY.md`, `1. Proyek/` through `6. Arsip/`) with no skipped numbers.
- **Guided onboarding interview (`ONBOARDING-PROMPT.md`):** A single prompt that has your AI ask for your background, communication style, and projects, then write your memory files and `user-profile` automatically.
- **Built-in `ForDoc` skill:** Produces native `.docx` and `.pdf` academic or formal documents (default `A4`, `4-4-3-3 cm` margins, Times New Roman `12 pt`, 5-tier QA) and guides 7-section PRD planning and execution for software projects. Campus or institutional guidelines always override the built-in preset.
- **Built-in `yama` skill:** Enforces two-gate reality audits (Viability Audit + Complexity Exorcism), `<=3` non-rubric flows, `Execution Freeze`, and verbatim `Scope Lock (Yama Pact)` agreements before drafting PRDs, code, or redundant agent skills.
- **64 curated skills with full attribution:** Six local skills (`ForDoc`, `user-profile`, `malingwarna`, `learn`, `framer-motion-react`, `yama`) plus 58 open-source skills from 26 upstream GitHub repositories (`unslop` for UI, `hyperframes` 6 core video skills, `superpowers` 15 engineering skills, `impeccable`, `antislop` 7/7, `design-md-catalog` with 134 brand specs, `shadcn`, `playwright-cli`, `supabase`, `craft-anything`, `logo-design`, `brand-identity`, `manim`, `remotion`, `onetake`, and more). See [CREDITS-AND-LICENSES.md](CREDITS-AND-LICENSES.md) for every author, link, and license.
- **Portable maintenance and QA scripts:** PowerShell tooling using `$env:USERPROFILE` with automatic Git LFS skip, UTF-8 BOM checks, broken-link audits, and global skill parity verification.
- **Single source of rules across editors:** Core rules live in `AGENTS.md` with thin adapters for `GEMINI.md`, `CLAUDE.md`, `.cursorrules`, `.windsurfrules`, `.clinerules`, and `.github/copilot-instructions.md`.

## Folder structure

| Path | Purpose |
| :--- | :--- |
| `01 - AI START HERE.md` | Entry point that the AI reads first at the start of every session. |
| `02 - MASTER DIRECTORY.md` | Auto-generated index of all notes in the vault (built by `Tidy-Karsa.ps1`). |
| `1. Proyek/` | Primary source of truth for each project (`README.md`, `CONTEXT.md`, architecture notes). |
| `2. Kerja/` | Work notes, client operations, SOPs, and private planning. |
| `3. Referensi/` | Canonical glossary and technical references shared across projects. |
| `4. Memori/` | Core AI memory files (`01` through `13`), audit reports, project summaries, and templates. |
| `5. Sistem/` | Configuration (`skill-sources.json`, vault structure (`tatanan-karsa.md`)), SOPs, and PowerShell automation scripts. |
| `6. Arsip/` | Archived session logs and retired skills (kept out of active context). |
| `.agents/` | Local skills (`ForDoc`, `user-profile`, and others), vault rules, and global rule templates. |

## Quickstart

### 1. Download or clone

Download `Karsa-v1.0.0-Starter.zip` from the [latest release](https://github.com/Aydrz/karsa/releases/latest) and extract it, or clone with Git:

```powershell
git clone https://github.com/Aydrz/karsa.git "My-Karsa-Vault"
cd "My-Karsa-Vault"
```

### 2. Install the 58 upstream skills and global rules

Run both scripts once in PowerShell (requires Git):

```powershell
powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Bootstrap-Skills.ps1"
powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Install-KarsaSkills.ps1"
```

Prerequisites, update schedules, and troubleshooting notes are documented in [INSTALL.md](INSTALL.md).

### 3. Run the AI onboarding interview

Open the vault folder in Antigravity, Cursor, Claude Code, or Windsurf, then paste the prompt from [ONBOARDING-PROMPT.md](ONBOARDING-PROMPT.md). The assistant will ask for your details in one short batch and populate your memory files and `user-profile`.

## Built-in maintenance and QA

- Update all 26 upstream GitHub skill repositories: `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Update-KarsaSkills.ps1"`
- Rebuild the directory index and trim whitespace: `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Tidy-Karsa.ps1"`
- Check broken wikilinks and metadata: `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Audit-Karsa.ps1"`
- Run vault integrity validation: `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Test-Karsa.ps1"`

## Brand identity and logo kit

Production **Karsa Fold** brand assets (master SVGs, retina PNGs in dark, light, and mono variants, favicons, web manifest, and usage guidelines) live in [brand/](brand/) and [BRAND-GUIDELINES.md](brand/BRAND-GUIDELINES.md), or as a standalone download (`Karsa-v1.0.0-Brand-Kit.zip`) on the [Releases page](https://github.com/Aydrz/karsa/releases/latest).

## Credits and license

- The starter kit structure, automation scripts, brand assets, and 6 local skills are released under the **MIT License** ([LICENSE](LICENSE)).
- All 58 third-party skills from the 26 upstream repositories remain under their original authors' copyrights and licenses. Full attribution is listed in [CREDITS-AND-LICENSES.md](CREDITS-AND-LICENSES.md).
