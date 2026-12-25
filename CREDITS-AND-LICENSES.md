# Credits and Third-Party Skill Licenses

**Karsa** clearly separates its local workspace template framework (MIT License) from **53 open-source upstream skills and 3 auto-synced upstream references sourced from 24 GitHub repositories**.

None of the third-party skills or tools are claimed as original work of this starter kit. The `5. Sistem/3. Otomasi/Bootstrap-Skills.ps1` and `Update-KarsaSkills.ps1` scripts fetch upstream skills and docs directly from their official repositories so original attribution, updates, and license terms stay intact.

## 1. Built-In Starter Kit Skills (8 Local & Mandatory Bridge Skills)

| No | Skill | Description | License |
| :--- | :--- | :--- | :--- |
| 1 | `ForDoc` | Native `.docx`/`.pdf` formal and academic document engine (Category Intake Gate, 6 presets incl. `pascasarjana-b5-id` and `MONOGRAF`, 6 bundled MIT skills incl. `naskah-id` + 3-skill prose gate, zero-dep Python OOXML, 5-tier QA; standalone repo [Aydrz/ForDoc](https://github.com/Aydrz/ForDoc)). | MIT |
| 2 | `codegraph` | Mandatory Karsa auto-use & auto-install bridge skill for **CodeGraph** semantic code knowledge graph (`colbymchenry/codegraph`, MIT, Colby McHenry). Auto-invokes `codegraph_explore` before multi-file grep/read loops and auto-installs the standalone CLI on first use. | MIT (Upstream: MIT) |
| 3 | `context-mode` | Mandatory Karsa auto-use & auto-install bridge skill for **Context Mode** local OSS MCP sandbox (`mksglu/context-mode`, Elastic License 2.0 / ELv2, Mert Koseoglu). Keeps raw tool outputs `>= 5 KB` out of context and falls back to bounded local filtering when Node `< 24.15.0`. | MIT wrapper (Upstream: ELv2) |
| 4 | `user-profile` | Vault owner profile template populated by the AI during onboarding. | MIT |
| 5 | `malingwarna` | Offline reference photo color analysis generating Lightroom presets (`.xmp`) and 3D LUTs (`.cube`). | MIT |
| 6 | `learn` | Protocol for capturing durable lessons and recurring corrections into long-term Vault memory. | MIT |
| 7 | `framer-motion-react` | SSR-safe React and Next.js animation patterns with Framer Motion. | MIT |
| 8 | `yama` | Two-gate reality arbiter, Complexity Exorcism MVP cutter, and Devil's Pact pre-PRD/skill negotiator (`496w` hybrid core + standalone devil-judge persona + 3 references; standalone repo [Aydrz/yama](https://github.com/Aydrz/yama)). | MIT |

## 2. Full Directory of 24 Upstream Repositories (53 Skills + 3 Auto-Synced References)

| No | Official GitHub Repository | Author / Maintainer | License | Installed Skills / Reference | Summary |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | [obra/superpowers](https://github.com/obra/superpowers) | Jesse Vincent (obra) | MIT | `brainstorming`, `diagnosing-superpowers`, `dispatching-parallel-agents`, `executing-plans`, `finishing-a-development-branch`, `receiving-code-review`, `requesting-code-review`, `subagent-driven-development`, `systematic-debugging`, `test-driven-development`, `using-git-worktrees`, `using-superpowers`, `verification-before-completion`, `writing-plans`, `writing-skills` | 15 process and engineering workflow skills (brainstorming, TDD, debugging, planning, verification) |
| 2 | [miqdadbadjuber/anti-slop](https://github.com/miqdadbadjuber/anti-slop) | Miqdad Badjuber | MIT / Upstream | `antislop`, `antislop-code`, `antislop-copywriting`, `antislop-human`, `antislop-layoutmobile`, `antislop-ui`, `antislop-pixel` | 7 UI, copywriting, accessibility, mobile layout, code hygiene, and pixel reproduction skills |
| 3 | [pbakaus/impeccable](https://github.com/pbakaus/impeccable) | Paul Bakaus | Apache-2.0 / Upstream | `impeccable` | Frontend design critique, polish, hardening, and design system craft |
| 4 | [blader/humanizer](https://github.com/blader/humanizer) | Siqi Chen (blader) | MIT / Upstream | `humanizer` | Natural prose rewriting to eliminate AI writing patterns |
| 5 | [Vincentwei1021/video-shotcraft](https://github.com/Vincentwei1021/video-shotcraft) | Vincentwei1021 | Upstream | `video-shotcraft` | Shot-card choreography and programmatic video craft |
| 6 | [remotion-dev/skills](https://github.com/remotion-dev/skills) | Remotion Team | Upstream | `remotion-best-practices` | Official best practices for React-based Remotion video production |
| 7 | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) | Vercel Labs | MIT / Apache-2.0 | `vercel-react-best-practices` | React and Next.js performance optimization rules (`vercel-react-best-practices`) |
| 8 | [supabase/agent-skills](https://github.com/supabase/agent-skills) | Supabase | Apache-2.0 | `supabase`, `supabase-postgres-best-practices` | Supabase workflow and PostgreSQL performance/RLS best practices |
| 9 | [anthropics/skills](https://github.com/anthropics/skills) | Anthropic | Apache-2.0 / Source-Available | `docx`, `xlsx`, `pdf`, `frontend-design` | Official document and frontend skills (`docx`, `xlsx`, `pdf`, `frontend-design`) |
| 10 | [mattpocock/skills](https://github.com/mattpocock/skills) | Matt Pocock | MIT / Upstream | `handoff` | Compact session state handoff packet skill (`handoff`) |
| 11 | [VoltAgent/awesome-design-md](https://github.com/VoltAgent/awesome-design-md) | VoltAgent Community | MIT / Upstream | `design-md-catalog` | Catalog of 134 production `DESIGN.md` design token references (`design-md-catalog`) |
| 12 | [shadcn-ui/ui](https://github.com/shadcn-ui/ui) | shadcn | MIT | `shadcn` | Official shadcn/ui component, preset, and registry management skill |
| 13 | [storytold/craft-anything](https://github.com/storytold/craft-anything) | storytold | Upstream | `craft-anything` | Evidence-based binary, app, and web analysis and recreation skill (`craft-anything`) |
| 14 | [zhuyansen/awesome-claude-video-skills](https://github.com/zhuyansen/awesome-claude-video-skills) | zhuyansen | MIT / Upstream | Reference: `3. Referensi/katalog-skill-video.md` (`sync_reference`) | Curated catalog of 600+ open-source video agent skills kept as an auto-updating Vault reference note (zero prompt bloat) |
| 15 | [kaankiziltug/logo-design-skill](https://github.com/kaankiziltug/logo-design-skill) | Kaan Kiziltug | Upstream | `logo-design` | SVG logo design system and curated vector mark library (`logo-design`) |
| 16 | [fatihaydost/brand-identity-skill](https://github.com/fatihaydost/brand-identity-skill) | Fatih Aydost | Upstream | `brand-identity` | End-to-end brand identity system, contrast, and typography verification (`brand-identity`) |
| 17 | [heydamir/unslop](https://github.com/heydamir/unslop) | Damir Sokolovsky (@heydamir) | CC-BY-4.0 (attribution required) | `unslop` | Mandatory 9-pass UI anti-slop redline and design craft skill (`unslop`) |
| 18 | [heygen-com/hyperframes](https://github.com/heygen-com/hyperframes) | HeyGen | Apache-2.0 | `hyperframes`, `hyperframes-cli`, `hyperframes-registry`, `media-use`, `reverse-any-video`, `style-sampling` | 6 Core Skills for deterministic HTML-to-MP4 video rendering (`hyperframes`, `hyperframes-cli`, `hyperframes-registry`, `media-use`, `reverse-any-video`, `style-sampling`) |
| 19 | [hardikpandya/stop-slop](https://github.com/hardikpandya/stop-slop) | Hardik Pandya | MIT | `stop-slop` | AI writing pattern removal, active voice, and 50-point prose rubric (`>= 35/50`) |
| 20 | [Aydrz/sakha](https://github.com/Aydrz/sakha) | Aydrz | MIT | `sakha` | Optional nameable, self-renaming AI companion skill built on a local `SOUL.md` architecture (`v0.10`) |
| 21 | [nothinx/naskah-id](https://github.com/nothinx/naskah-id) | nothinx | MIT (core only; CC BY-SA corpus excluded) | `naskah-id` | Indonesian EYD V / KBBI academic proofreader with `periksa.py` (`--banding` fact diff) and `openalex.py` (live OpenAlex/Crossref DOI verifier) |
| 22 | [juliusbrussee/caveman](https://github.com/juliusbrussee/caveman) | Julius Brussee | Apache-2.0 | `caveman`, `caveman-compress`, `caveman-commit`, `caveman-review` | 4 mandatory token-efficiency skills (terse execution voice, memory file compression, terse Conventional Commits, one-line PR review) auto-synced via `sync_dir` |
| 23 | [colbymchenry/codegraph](https://github.com/colbymchenry/codegraph) | Colby McHenry | MIT | Reference: `3. Referensi/codegraph.md` (`sync_reference`) + companion CLI `codegraph` | Local AST-parsed semantic code knowledge graph and `codegraph_explore` MCP server for 30+ languages and Antigravity/Claude/Cursor/Codex; paired with built-in mandatory skill `codegraph` |
| 24 | [mksglu/context-mode](https://github.com/mksglu/context-mode) | Mert Koseoglu (`mksglu`) | Elastic License 2.0 (ELv2) | Reference: `3. Referensi/context-mode.md` (`sync_reference`) + companion CLI `context-mode` | Local OSS MCP sandbox & SQLite FTS5 context-window protector (~98% raw output reduction; requires Node `>= 24.15.0`); paired with built-in mandatory skill `context-mode` |

## 3. Attribution & License Compliance Notes
- **`heydamir/unslop` (`CC-BY-4.0`):** Created by Damir Sokolovsky (`https://x.com/heydamir`, `https://heydamir.design/unslop`). Retain original creator attribution in any copy or adaptation.
- **`heygen-com/hyperframes` (`Apache-2.0`):** Created by HeyGen. The bootstrap script disables Git LFS (`GIT_LFS_SKIP_SMUDGE=1`) so only the lightweight 6 Core Skills folder is fetched.
- **`colbymchenry/codegraph` (`MIT`):** Created by Colby McHenry (`https://github.com/colbymchenry/codegraph`). Karsa auto-syncs its upstream `README.md` into `3. Referensi/codegraph.md`, pairs it with the built-in `codegraph` auto-install/auto-use bridge skill, and auto-upgrades the standalone `codegraph` CLI when installed.
- **`juliusbrussee/caveman` (`Apache-2.0`):** Created by Julius Brussee (`https://github.com/juliusbrussee/caveman`). Karsa tracks and auto-syncs the 4 core skills (`caveman`, `caveman-compress`, `caveman-commit`, `caveman-review`) directly from upstream while keeping formal code, papers, PRDs, and official documents exempt from terse compression.
- **`mksglu/context-mode` (`Elastic License 2.0 / ELv2`):** Created by Mert Koseoglu (`https://github.com/mksglu/context-mode`). ELv2 is source-available and free for local personal/internal usage, with explicit limitations prohibiting offering the software as a hosted or managed third-party service. Karsa configures only the **Local OSS Plugin** (`npm i -g context-mode`, never `npx @context-mode/cli`) and auto-syncs `install.md` into `3. Referensi/context-mode.md`.
- Every user must comply with the license terms of each upstream repository listed above when using, modifying, or redistributing the corresponding skills or companion tools.
