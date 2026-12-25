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
  <strong>Offline-first AI personal memory vault starter kit with 57 verified modular agent skills.</strong><br />
  Store project context, session history, writing rules, mandatory context/code intelligence skills (<code>codegraph</code>, <code>context-mode</code>, <code>caveman</code>), <code>ForDoc</code>, <code>yama</code>, auto-synced references, and optional <code>sakha</code> companion skills in plain local files.
</p>

<p>
  <a href="https://github.com/Aydrz/karsa/actions/workflows/ci.yml"><img src="https://github.com/Aydrz/karsa/actions/workflows/ci.yml/badge.svg" alt="Karsa CI" /></a>
  <a href="https://github.com/Aydrz/karsa/releases/latest"><img src="https://img.shields.io/badge/Release-v1.0.0-1E6BF1?style=flat-square&logo=github&logoColor=FFFFFF" alt="Release v1.0.0" /></a>
  <img src="https://img.shields.io/badge/Skills-57_(7_Local_%2B_50_Upstream)-0F172A?style=flat-square" alt="57 Verified Skills" />
  <img src="https://img.shields.io/badge/Presets-5_Named_Sets-0F172A?style=flat-square" alt="5 Named Presets" />
  <img src="https://img.shields.io/badge/Storage-Plain_Markdown_(Offline)-0F172A?style=flat-square&logo=markdown&logoColor=FFFFFF" alt="Plain Markdown Offline" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-15803D?style=flat-square" alt="MIT License" /></a>
</p>

<p>
  <a href="https://github.com/Aydrz/karsa/releases/latest"><img src="https://img.shields.io/badge/Download-Karsa_v1.0.0_Starter_ZIP-1E6BF1?style=for-the-badge&logo=github&logoColor=FFFFFF" alt="Download Karsa v1.0.0 Starter ZIP" /></a>
  &nbsp;
  <a href="https://github.com/Aydrz/karsa/releases/download/v1.0.0/karsa-promo.mp4"><img src="https://img.shields.io/badge/Watch-Promo_Video_(25s)-0F172A?style=for-the-badge" alt="Watch Karsa Promo Video" /></a>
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

Karsa is an offline-first starter kit for running a personal AI memory vault. It stores project notes, session logs, writing rules, auto-synced technical references, and **57 verified agent skills** (`0` silent skips) in plain local files that work across Antigravity, Claude Code, Cursor, Windsurf, GitHub Copilot, Cline, and ChatGPT.

Download the release ZIP or clone this repository, run the safe default PowerShell bootstrap script to fetch all upstream skills straight from their original authors (with zero unrequested OS changes unless you opt in with `-FullSetup`), then paste the onboarding prompt so your assistant fills the vault with your profile, preferences, and active projects.

## Promo video

<p align="center">
  <a href="https://github.com/Aydrz/karsa/releases/download/v1.0.0/karsa-promo.mp4">
    <img src="docs/media/karsa-preview.gif" alt="Karsa 25-second promo video preview" width="100%" />
  </a>
</p>

<p align="center">
  <sub>25-second animated preview (800x450 GIF, 1.56 MB). Full 1080p HD MP4 with audio (2.78 MB) is hosted cleanly on GitHub Releases (not tracked as a binary in Git): <a href="https://github.com/Aydrz/karsa/releases/download/v1.0.0/karsa-promo.mp4">Watch / Download HD MP4</a>.</sub>
</p>

## What is included

- **Ordered vault topology (`1..6`):** Numbered directories (`01 - AI START HERE.md`, `02 - MASTER DIRECTORY.md`, `1. Proyek/` through `6. Arsip/`) with no skipped numbers.
- **Guided onboarding interview (`ONBOARDING-PROMPT.md`):** A single prompt where your AI asks for your background, communication style, and projects, then writes your memory files and `user-profile`.
- **Mandatory Code Intelligence, Context Protection & Token Efficiency Suite (safe opt-in install + auto-use + auto-update):**
  - **`codegraph`** ([colbymchenry/codegraph](https://github.com/colbymchenry/codegraph) by **Colby McHenry**, **MIT**): Built-in skill that auto-invokes `codegraph_explore` before multi-file grep/read loops on source repos, supports opt-in CLI install + MCP wiring (`-FullSetup` or `-InstallCompanionTools -WireMcp`), auto-syncs upstream docs into `3. Referensi/codegraph.md`, and runs `codegraph upgrade` via `Update-KarsaSkills.ps1`.
  - **`context-mode`** ([mksglu/context-mode](https://github.com/mksglu/context-mode) by **Mert Koseoglu**, **Elastic License 2.0 / ELv2**): Built-in skill that keeps raw command/log/web outputs `>= 5 KB` out of context via the Local OSS SQLite FTS5 MCP sandbox (`server.mjs --agent gemini`, opt-in install when Node `>= 24.15.0` is present, never calls `npx @context-mode/cli` hosted Gateway, falls back cleanly to local bounded filtering on older Node), auto-syncs `3. Referensi/context-mode.md`, and upgrades non-interactively via `Update-KarsaSkills.ps1`.
  - **`caveman`, `caveman-compress`, `caveman-commit`, `caveman-review`** ([juliusbrussee/caveman](https://github.com/juliusbrussee/caveman) by **Julius Brussee**, **Apache-2.0**): 4 upstream skills auto-synced via `sync_dir` and included in the `core` and `efficiency` presets for terse Conventional Commits, one-line PR reviews, memory file compression, and opt-in terse technical sessions (keeping source code, academic papers, PRDs, and official documents 100% formal).
- **Opt-In Background Auto-Updates (`Register-KarsaAutoUpdate.ps1`):** Pass `-RegisterAutoUpdate` (or `-FullSetup`) to register a weekly Windows Task Scheduler job (`Karsa-AutoUpdate`, Sunday `09:00`, catch-up on wake) so all 21 upstream repositories, 3 `sync_reference` docs, and installed CLIs stay fresh automatically without slowing down chat startup.
- **Built-in `ForDoc` skill:** Generates native `.docx` and `.pdf` academic or office documents using zero-dependency Python OOXML scripts, the Academic vs. Office Category Intake Gate, 6 presets (`A4`/`B5`/`F4`/`Letter`/`MONOGRAF`, per-chapter `eachSect` footnotes, native LOT/LOF), zero-account academic research (`naskah-id` OpenAlex/Crossref verifier + compatible with free IDE literature plugins like `Scientific Literature`), a mandatory 3-skill prose gate (`humanizer`, `antislop-copywriting`, `stop-slop`), claim-level `SOURCE_LOCK` provenance, and 5-tier QA. Standalone repository: [Aydrz/ForDoc](https://github.com/Aydrz/ForDoc).
- **Built-in `yama` skill:** Runs two-gate reality audits (Viability Audit and Complexity Exorcism) with a standalone devil-judge persona, `Execution Freeze`, and `Scope Lock (Yama Pact)` agreements before drafting PRDs, code, or redundant skills. Standalone repository: [Aydrz/yama](https://github.com/Aydrz/yama).
- **Tiered L0/L1/L2 boot, anti-poisoning provenance, and offer-mode handoffs:** Reads stable rules first for prompt-cache efficiency (`01 - AI START HERE.md`), blocks `tool_origin` text from entering standing rules (`02-kaidah-memori.md`), and uses structured `open`/`claimed`/`closed` cross-agent handoff envelopes (`06-konteks-kini.md`).
- **Conflict-safe multi-runtime skill deployment & 5 parity-checked presets:** `Install-KarsaSkills.ps1` deploys named presets (`skill-presets.json`: `core`, `efficiency`, `academic`, `frontend`, `video`, `all`) across `antigravity`, `claude`, `codex`, `cursor`, or `agents`, stamps `.karsa-managed.json` ownership metadata, preserves `.sakha-managed.json` companion skills untouched, and refuses unmanaged `TARGET_CONFLICT` overwrites (`-SafeSync`, `-Json`).
- **57 verified lean skills + 3 `sync_reference` auto-updating references (`0` `[SKIP]`):** Seven built-in local/bridge skills (`ForDoc`, `codegraph`, `context-mode`, `user-profile`, `malingwarna`, `learn`, `yama`) plus 50 verified open-source skills and 3 auto-synced references (`katalog-skill-video.md`, `codegraph.md`, `context-mode.md`) tracked across **21 upstream GitHub repositories**. See [CREDITS-AND-LICENSES.md](CREDITS-AND-LICENSES.md) for every author, link, and license.
- **Automated GitHub Actions CI & PowerShell QA:** `.github/workflows/ci.yml` runs `Audit-Karsa.ps1` and `Test-Karsa.ps1` on every push/PR, verifying 0 broken wikilinks, 0 UTF-8 BOM, valid JSON, 100% preset-to-registry parity, PowerShell AST syntax across all automation scripts, and zero hardcoded user paths.
- **Single source of rules across editors:** Core rules live in `AGENTS.md` with thin adapters for `GEMINI.md`, `CLAUDE.md`, `.cursorrules`, `.windsurfrules`, `.clinerules`, and `.github/copilot-instructions.md`.

## Folder structure

| Path | Purpose |
| :--- | :--- |
| `01 - AI START HERE.md` | Entry point read by the assistant at the start of each session. |
| `02 - MASTER DIRECTORY.md` | Auto-generated index of all vault notes (built by `Tidy-Karsa.ps1`). |
| `1. Proyek/` | Primary source of truth for each project (`README.md`, `CONTEXT.md`, architecture notes). |
| `2. Kerja/` | Work notes, client operations, SOPs, and private planning. |
| `3. Referensi/` | Shared glossary and 3 auto-synced upstream references (`kamus-karsa.md`, `katalog-skill-video.md`, `codegraph.md`, `context-mode.md`). |
| `4. Memori/` | Core AI memory files (`01` through `13`), audit reports, project summaries, and templates. |
| `5. Sistem/` | Configuration (`skill-sources.json`, `skill-presets.json`, `tatanan-karsa.md`), SOPs, and PowerShell automation scripts. |
| `6. Arsip/` | Archived session logs and retired skills kept out of active context. |
| `.agents/` | Built-in local & mandatory bridge skills (`ForDoc`, `codegraph`, `context-mode`, `yama`, `user-profile`, `malingwarna`, `learn`), vault rules, and global rule templates. |

## Quickstart

### 1. Download or clone

Download `Karsa-v1.0.0-Starter.zip` from the [latest release](https://github.com/Aydrz/karsa/releases/latest) and extract it, or clone with Git:

```powershell
git clone https://github.com/Aydrz/karsa.git "My-Karsa-Vault"
cd "My-Karsa-Vault"
```

### 2. Install the 50 upstream skills, 3 auto-synced references, and global rules

Run the safe default bootstrap (fetches skills and references only; makes zero unexpected OS/MCP/Task Scheduler changes):

```powershell
powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Bootstrap-Skills.ps1"
powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Install-KarsaSkills.ps1"
```

To also opt in to installing companion CLIs (`codegraph` & `context-mode`), wiring `~/.gemini/config/mcp_config.json`, and registering the weekly Windows Task Scheduler updater, pass `-FullSetup`:

```powershell
powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Bootstrap-Skills.ps1" -FullSetup
```

Restart your AI IDE once after `-FullSetup` so the wired MCP servers load on every chat. Prerequisites, individual opt-in flags (`-InstallCompanionTools`, `-WireMcp`, `-RegisterAutoUpdate`), and troubleshooting live in [INSTALL.md](INSTALL.md).

### 3. Run the AI onboarding interview

Open the vault folder in Antigravity, Cursor, Claude Code, or Windsurf, then paste the prompt from [ONBOARDING-PROMPT.md](ONBOARDING-PROMPT.md). The assistant asks for your details in one short batch and populates your memory files and `user-profile`.

## Maintenance and QA

- Update all 21 upstream GitHub repositories (skills + 3 `sync_reference` docs + installed `codegraph`/`context-mode` CLIs): `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Update-KarsaSkills.ps1"`
- Register (or remove) weekly Windows background updates (`Karsa-AutoUpdate` task): `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Register-KarsaAutoUpdate.ps1"`
- Rebuild the directory index and trim whitespace: `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Tidy-Karsa.ps1"`
- Check broken wikilinks and metadata: `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Audit-Karsa.ps1"`
- Run vault integrity, preset parity, and script AST checks: `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Test-Karsa.ps1"`

## Brand identity and logo kit

**Karsa Fold** vector assets (master SVGs, PNGs in dark, light, and mono variants, favicons, web manifest, and usage guidelines) live in [brand/](brand/) and [BRAND-GUIDELINES.md](brand/BRAND-GUIDELINES.md), or as `Karsa-v1.0.0-Brand-Kit.zip` on the [Releases page](https://github.com/Aydrz/karsa/releases/latest).

## Credits and license

- The starter kit structure, automation scripts, brand assets, and 7 built-in skills/bridge wrappers use the **MIT License** ([LICENSE](LICENSE)).
- All 50 upstream skills, 3 auto-synced references, and optional companion CLIs across the 21 tracked repositories (including **Colby McHenry**'s `codegraph` [MIT], **Julius Brussee**'s `caveman` [Apache-2.0], and **Mert Koseoglu**'s `context-mode` [Elastic License 2.0 / ELv2]) stay under their original authors' copyrights and licenses. See [NOTICE](NOTICE) and [CREDITS-AND-LICENSES.md](CREDITS-AND-LICENSES.md) for full details.
