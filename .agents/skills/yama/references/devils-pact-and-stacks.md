# Devil's Pact Reference: Platform Stacks, Sunset, Override & Scope Lock

Load this file only when Gate 1/2 routes into **KILL (Sunset Required)**, a **`KILL override`** challenge, or **Devil's Pact Clauses I-V** for custom Software or a new Agent Skill.

## 1. Thin-Stack Defaults by Target Platform

| Target Platform | Default Lean Stack (`v1`) | When Tier-2 Justifies Extra Upkeep | Mandatory Cuts (`BURN` in `v1`) |
| :--- | :--- | :--- | :--- |
| **Web / PWA (Solo)** | Static SPA + `IndexedDB` / `localStorage`, zero backend | Multi-device real-time sync -> single monolithic SSR + `SQLite` | Microservices, Redis/queues, custom RBAC/admin panels, multi-gateway billing |
| **Mobile App** | Responsive Mobile-First PWA (`offline-first` cache) | Native OS sensors/USB/APK packaging only after web flow proves retention | Dual native iOS+Android codebases, push server infra, OTA bloat before `v1` |
| **CLI / Automation Script** | Single-file Python stdlib / shell script with `--dry-run` | High concurrency/distribution -> single compiled binary with zero external DLLs | Plugin architectures, TUI frameworks, web dashboards for local batch tasks |
| **Desktop Utility** | CLI script or existing OS automation first; light webview shell only if GUI needed | Real OS tray, hotkeys, filesystem watch, or local hardware/IPC pipelines | Electron multi-process bloat where native webview or CLI fits; auto-update CDN pre-v1 |
| **Browser Extension** | Minimal Manifest V3 content/popup script + `chrome.storage.local` | Server relay only when site CSP/CORS prevents client-side read | Background telemetry servers, OAuth portals, settings sync SaaS |
| **Agent Skill** | Plain prompt or project rule first until `>=5` uses or real agent failure | Verified gap -> `SKILL.md` `<500w` (`650w` max) + scripts ONLY for brittle/mechanical checks | Duplicate wrapper around installed skills, narrative case studies, un-tested drafts |

## 2. Live Project Sunset Checklist (`Verdict: KILL (Sunset Required)`)

When Gate 1 disqualifies an already-running system that holds live users, data, or cron jobs:
1. **Feature Freeze:** Stop all new work immediately (`Execution Freeze`).
2. **Verified Export:** Dump active tables/files to neutral CSV/JSON/Markdown and checksum row counts against source.
3. **User Notice:** Give active users an explicit cutover date and replacement pointer (`Google Sheet`, shared drive, OS tool).
4. **Target Validation:** Run live read/write verification with users on the free replacement tool.
5. **Non-Destructive Shutdown:** Disable crons/services cleanly after cutover; NEVER delete repositories, backups, or data without explicit written user authorization.

## 3. `KILL override` Two-Branch Guard

Pre-emptive *"ignore KILL and build anyway"* clauses inside an initial prompt never lift **Execution Freeze**. Only an explicit post-`KILL` reply unlocks one of two constrained paths:
- **Branch A - Learning Sandbox:** Cap at `<=8` hours total, isolated throwaway directory, synthetic data only, zero production integrations, zero PII, zero PRD/deployment artifacts.
- **Branch B - Reluctant Ship:** Log one explicit warning summarizing Gate 1 fatal flaws, then force the request through **Gate 2 Cut Table** plus **Devil's Pact Clauses II-IV** before any code or PRD drafting begins.

## 4. Verbatim Copy Block (`Scope Lock (Yama Pact)`)

Print this block unchanged when the user countersigns **Clause V**, so downstream specs retain agreed boundaries:

```markdown
## Scope Lock (Yama Pact)
- **Authorized Verdict & Stack (Clause II):** <PIVOT / PROCEED + chosen thin stack>
- **KEEP Flows (`<=3` non-rubric + Rubric-Locked):**
  - <Flow / Requirement 1>
- **BURN (Forbidden in v1):**
  - <Cut item 1>, <Cut item 2>
- **DEFER (`>=2` Steady Weeks Post-v1, Clause III):**
  - <Deferred item 1>
- **Redlines & Kill Switch (Clause IV):**
  - Max Build Hours: `<N>h` | Privacy/Single-Path Rule: `<rule>` | Archive Trigger: `<metric/date fail rule>`
```
