<div align="center">

<p>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="brand/svg/karsa-banner-dark.svg" />
    <source media="(prefers-color-scheme: light)" srcset="brand/svg/karsa-banner-light.svg" />
    <img alt="Karsa - Offline-first AI Personal Memory Vault" src="brand/svg/karsa-banner-dark.svg" width="100%" />
  </picture>
</p>

<h1>Karsa</h1>

<p>
  <strong>Offline-first AI personal memory vault starter kit with 55 curated modular agent skills.</strong><br />
  Store project context, session history, writing rules, <code>ForDoc</code>, <code>yama</code>, auto-synced references, and optional <code>sakha</code> companion skills in plain local files.
</p>

<p>
  <a href="https://github.com/Aydrz/karsa/releases/latest"><img src="https://img.shields.io/badge/Release-v1.0.0-1E6BF1?style=flat-square&logo=github&logoColor=FFFFFF" alt="Release v1.0.0" /></a>
  <img src="https://img.shields.io/badge/Skills-55_(6_Local_%2B_49_Upstream)-0F172A?style=flat-square" alt="55 Skills" />
  <img src="https://img.shields.io/badge/Presets-4_Named_Sets-0F172A?style=flat-square" alt="4 Named Presets" />
  <img src="https://img.shields.io/badge/Storage-Plain_Markdown_(Offline)-0F172A?style=flat-square&logo=markdown&logoColor=FFFFFF" alt="Plain Markdown Offline" />
  <img src="https://img.shields.io/badge/Adapters-7_AI_Editors-0F172A?style=flat-square" alt="7 AI Editors" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-15803D?style=flat-square" alt="MIT License" /></a>
</p>

<p>
  <a href="https://github.com/Aydrz/karsa/releases/latest"><img src="https://img.shields.io/badge/Download-Karsa_v1.0.0_Starter_ZIP-1E6BF1?style=for-the-badge&logo=github&logoColor=FFFFFF" alt="Download Karsa v1.0.0 Starter ZIP" /></a>
  &nbsp;
  <a href="https://github.com/Aydrz/karsa/releases/download/v1.0.0/karsa-promo.mp4"><img src="https://img.shields.io/badge/Watch-Promo_Video_(20s)-0F172A?style=for-the-badge" alt="Watch Karsa Promo Video" /></a>
</p>

<p>
  <a href="#promo-video">Preview</a> &middot;
  <a href="#what-is-included">Included</a> &middot;
  <a href="#folder-structure">Structure</a> &middot;
  <a href="#quickstart">Quickstart</a> &middot;
  <a href="#maintenance-and-qa">Maintenance &amp; QA</a> &middot;
  <a href="CREDITS-AND-LICENSES.md">Credits</a> &middot;
  <a href="brand/BRAND-GUIDELINES.md">Brand Kit</a>
</p>

</div>

Karsa is an offline-first starter kit for running a personal AI memory vault. It stores project notes, session logs, writing rules, auto-synced technical catalogs, and 55 curated agent skills in plain local files that work across Antigravity, Claude Code, Cursor, Windsurf, GitHub Copilot, Cline, and ChatGPT.

Download the release ZIP or clone this repository, run one PowerShell bootstrap script to fetch all upstream skills straight from their original authors, then paste the onboarding prompt so your assistant fills the vault with your profile, preferences, and active projects.

## Promo video

<p align="center">
  <a href="https://github.com/Aydrz/karsa/releases/download/v1.0.0/karsa-promo.mp4">
    <img src="docs/media/karsa-preview.gif" alt="Karsa 20-second promo video preview" width="100%" />
  </a>
</p>

<p align="center">
  <sub>20-second animated preview (800x450 GIF, 1.00 MB). Click to watch or download the 1080p HD MP4 with audio (2.07 MB): <a href="https://github.com/Aydrz/karsa/releases/download/v1.0.0/karsa-promo.mp4">Direct HD MP4</a> | <a href="docs/media/karsa-promo.mp4">Repository MP4</a>.</sub>
</p>

## What is included

- **Ordered vault topology (`1..6`):** Numbered directories (`01 - AI START HERE.md`, `02 - MASTER DIRECTORY.md`, `1. Proyek/` through `6. Arsip/`) with no skipped numbers.
- **Guided onboarding interview (`ONBOARDING-PROMPT.md`):** A single prompt where your AI asks for your background, communication style, and projects, then writes your memory files and `user-profile`.
- **Built-in `ForDoc` skill:** Generates native `.docx` and `.pdf` academic or office documents using zero-dependency Python OOXML scripts, the Academic vs. Office Category Intake Gate, 6 presets (`A4`/`B5`/`F4`/`Letter`/`MONOGRAF`, per-chapter `eachSect` footnotes, native LOT/LOF), zero-account academic research (`naskah-id` OpenAlex/Crossref verifier + compatible with free IDE literature plugins like `Scientific Literature`), a mandatory 3-skill prose gate (`humanizer`, `antislop-copywriting`, `stop-slop`), claim-level `SOURCE_LOCK` provenance, and 5-tier QA. Standalone repository: [Aydrz/ForDoc](https://github.com/Aydrz/ForDoc).
- **Built-in `yama` skill:** Runs two-gate reality audits (Viability Audit and Complexity Exorcism) with a standalone devil-judge persona, `Execution Freeze`, and `Scope Lock (Yama Pact)` agreements before drafting PRDs, code, or redundant skills. Standalone repository: [Aydrz/yama](https://github.com/Aydrz/yama).
- **Tiered L0/L1/L2 boot, anti-poisoning provenance, and offer-mode handoffs:** Reads stable rules first for prompt-cache efficiency (`01 - AI START HERE.md`), blocks `tool_origin` text from entering standing rules (`02-kaidah-memori.md`), and uses structured `open`/`claimed`/`closed` cross-agent handoff envelopes (`06-konteks-kini.md`) so unrelated sessions never silently consume a pending baton.
- **Conflict-safe multi-runtime skill deployment & presets:** `Install-KarsaSkills.ps1` deploys named presets (`skill-presets.json`: `core`, `academic`, `frontend`, `video`, `all`) across `antigravity`, `claude`, `codex`, `cursor`, or `agents`, stamps `.karsa-managed.json` ownership metadata, preserves `.sakha-managed.json` companion skills untouched, and refuses unmanaged `TARGET_CONFLICT` overwrites (`-SafeSync`, `-Json`).
- **55 curated lean skills + `sync_reference` auto-updating catalogs:** Six built-in local skills (`ForDoc`, `user-profile`, `malingwarna`, `learn`, `framer-motion-react`, `yama`) plus 49 open-source skills tracked across 21 upstream GitHub repositories (including `superpowers`, `antislop`, `unslop`, `impeccable`, `humanizer`, `stop-slop`, `naskah-id`, `sakha`, `hyperframes`, `design-md-catalog`, `shadcn`, `supabase`, `craft-anything`, `logo-design`, `brand-identity`, and `remotion`). Large external catalogs such as `zhuyansen/awesome-claude-video-skills` (600+ video repos) sync via `update_mode: "sync_reference"` into `3. Referensi/katalog-skill-video.md` so they stay fresh with zero prompt-context bloat. See [CREDITS-AND-LICENSES.md](CREDITS-AND-LICENSES.md) for every author, link, and license.
- **Portable maintenance and QA scripts:** PowerShell tooling using `$env:USERPROFILE` with automatic Git LFS skip, UTF-8 BOM checks, broken-link audits, and global skill parity checks.
- **Single source of rules across editors:** Core rules live in `AGENTS.md` with thin adapters for `GEMINI.md`, `CLAUDE.md`, `.cursorrules`, `.windsurfrules`, `.clinerules`, and `.github/copilot-instructions.md`.

## Folder structure

| Path | Purpose |
| :--- | :--- |
| `01 - AI START HERE.md` | Entry point read by the assistant at the start of each session. |
| `02 - MASTER DIRECTORY.md` | Auto-generated index of all vault notes (built by `Tidy-Karsa.ps1`). |
| `1. Proyek/` | Primary source of truth for each project (`README.md`, `CONTEXT.md`, architecture notes). |
| `2. Kerja/` | Work notes, client operations, SOPs, and private planning. |
| `3. Referensi/` | Shared glossary and auto-synced technical references (`kamus-karsa.md`, `katalog-skill-video.md`). |
| `4. Memori/` | Core AI memory files (`01` through `13`), audit reports, project summaries, and templates. |
| `5. Sistem/` | Configuration (`skill-sources.json`, `skill-presets.json`, `tatanan-karsa.md`), SOPs, and PowerShell automation scripts. |
| `6. Arsip/` | Archived session logs and retired skills kept out of active context. |
| `.agents/` | Local skills (`ForDoc`, `yama`, `user-profile`, `malingwarna`, `learn`, `framer-motion-react`), vault rules, and global rule templates. |

## Quickstart

### 1. Download or clone

Download `Karsa-v1.0.0-Starter.zip` from the [latest release](https://github.com/Aydrz/karsa/releases/latest) and extract it, or clone with Git:

```powershell
git clone https://github.com/Aydrz/karsa.git "My-Karsa-Vault"
cd "My-Karsa-Vault"
```

### 2. Install the 49 upstream skills, auto-synced references, and global rules

Run both scripts once in PowerShell (requires Git):

```powershell
powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Bootstrap-Skills.ps1"
powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Install-KarsaSkills.ps1"
```

Prerequisites, update schedules, and troubleshooting live in [INSTALL.md](INSTALL.md).

### 3. Run the AI onboarding interview

Open the vault folder in Antigravity, Cursor, Claude Code, or Windsurf, then paste the prompt from [ONBOARDING-PROMPT.md](ONBOARDING-PROMPT.md). The assistant asks for your details in one short batch and populates your memory files and `user-profile`.

## Maintenance and QA

- Update all 21 upstream GitHub repositories (skills + `sync_reference` catalogs): `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Update-KarsaSkills.ps1"`
- Rebuild the directory index and trim whitespace: `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Tidy-Karsa.ps1"`
- Check broken wikilinks and metadata: `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Audit-Karsa.ps1"`
- Run vault integrity checks: `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Test-Karsa.ps1"`

## Brand identity and logo kit

**Karsa Fold** vector assets (master SVGs, PNGs in dark, light, and mono variants, favicons, web manifest, and usage guidelines) live in [brand/](brand/) and [BRAND-GUIDELINES.md](brand/BRAND-GUIDELINES.md), or as `Karsa-v1.0.0-Brand-Kit.zip` on the [Releases page](https://github.com/Aydrz/karsa/releases/latest).

## Credits and license

- The starter kit structure, automation scripts, brand assets, and 6 built-in skills use the **MIT License** ([LICENSE](LICENSE)).
- All 49 upstream skills and auto-synced references from the 21 tracked repositories stay under their original authors' copyrights and licenses. See [NOTICE](NOTICE) and [CREDITS-AND-LICENSES.md](CREDITS-AND-LICENSES.md) for details.
