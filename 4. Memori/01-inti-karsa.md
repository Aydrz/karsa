---
title: "Status Aktif Vault - Karsa"
type: system
status: aktif
area: sistem
created: 2026-12-10
updated: 2026-12-26
tags: [jenis/system, status/aktif, area/sistem, topik/memory]
aliases: [01-inti-karsa, Vault Pulse]
source_of_truth: true
review_cycle: on-change
---

# Status Aktif Vault

- **Pembaruan:** 2026-12-26 | **Status:** Starter Kit siap onboarding (belum diisi profil pemilik).
- **Struktur:** Topologi urut `1..6` (`01 - AI START HERE.md`, `02 - MASTER DIRECTORY.md`, `1. Proyek/`..`6. Arsip/`), **`7`** skill lokal & jembatan wajib bawaan (`ForDoc`, `codegraph`, `context-mode`, `user-profile`, `malingwarna`, `learn`, `yama`) + **`50`** skill upstream terverifikasi (`0` `[SKIP]`) + **`3`** referensi auto-update (`3. Referensi/katalog-skill-video.md`, `3. Referensi/codegraph.md`, `3. Referensi/context-mode.md`) dari **`21`** repo GitHub (`skill-sources.json`, total **`57`** skill aktif setelah `Bootstrap-Skills.ps1`), `5` preset tervalidasi (`skill-presets.json`), CI GitHub Actions (`.github/workflows/ci.yml`), & `5` Global Rules modular.
- **Buffer Memori:** `07-jejak-sesi.md` maksimal 5-6 sesi aktif (`Trim-SessionLog.ps1`), arsip lengkap di `6. Arsip/1. Sesi Lama/`.

## Milestone Terbaru
- **M007 (2026-12-26):** Pengerasan profesional berbasis **Scope Lock (Yama Pact)**: penghapusan zombie `framer-motion-react` & 3 repo non-standar agar `Bootstrap-Skills.ps1` lulus uji end-to-end dengan **`0` `[SKIP]`** (`57` skill terverifikasi dari `21` repo), perubahan instalasi CLI/MCP/Task Scheduler menjadi **opt-in eksplisit (`-FullSetup`)**, pengeluaran biner `karsa-promo.mp4` dari tracking Git (cukup di GitHub Release), penggantian `publish-package.yml` dengan workflow CI nyata `.github/workflows/ci.yml`, dan perluasan `Test-Karsa.ps1` (AST PowerShell, paritas preset, anti-hardcoded-path).
- **M006 (2026-12-25):** Integrasi wajib **`colbymchenry/codegraph`** (MIT), **`juliusbrussee/caveman`** (Apache-2.0, 4 skill `sync_dir`), dan **`mksglu/context-mode`** (ELv2, MCP `--agent gemini`, larangan `npx @context-mode/cli`), penambahan `Register-KarsaAutoUpdate.ps1`, dan kredit penuh di `CREDITS-AND-LICENSES.md` & `NOTICE`.
- **M005 (2026-12-22):** Perampingan katalog upstream bebas bloat, penambahan `update_mode: "sync_reference"` (`3. Referensi/katalog-skill-video.md`), `skill-presets.json`, installer lintas-runtime `.karsa-managed.json`, dan boot L0/L1/L2.

Riwayat lengkap: [[4. Memori/07-jejak-sesi]] | [[6. Arsip/1. Sesi Lama/session-log-archive]].
