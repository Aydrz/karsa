---
title: "Status Aktif Vault - Karsa"
type: system
status: aktif
area: sistem
created: 2026-12-10
updated: 2026-12-25
tags: [jenis/system, status/aktif, area/sistem, topik/memory]
aliases: [01-inti-karsa, Vault Pulse]
source_of_truth: true
review_cycle: on-change
---

# Status Aktif Vault

- **Pembaruan:** 2026-12-25 | **Status:** Starter Kit siap onboarding (belum diisi profil pemilik).
- **Struktur:** Topologi urut `1..6` (`01 - AI START HERE.md`, `02 - MASTER DIRECTORY.md`, `1. Proyek/`..`6. Arsip/`), `8` skill lokal & jembatan wajib bawaan (`ForDoc`, `codegraph`, `context-mode`, `user-profile`, `malingwarna`, `learn`, `framer-motion-react`, `yama`) + `53` skill upstream + `3` referensi auto-update (`3. Referensi/katalog-skill-video.md`, `3. Referensi/codegraph.md`, `3. Referensi/context-mode.md`) dari `24` repo GitHub (`skill-sources.json`, total `61` skill aktif setelah `Bootstrap-Skills.ps1`), `5` preset (`skill-presets.json`: `core`, `efficiency`, `academic`, `frontend`, `video`), & `5` Global Rules modular.
- **Buffer Memori:** `07-jejak-sesi.md` maksimal 5-6 sesi aktif (`Trim-SessionLog.ps1`), arsip lengkap di `6. Arsip/1. Sesi Lama/`.

## Milestone Terbaru
- **M006 (2026-12-25):** Integrasi wajib auto-install, auto-pakai, & auto-update 3 repositori efisiensi kode dan konteks berkredit penuh: **`colbymchenry/codegraph`** (MIT, skill wajib `codegraph` + `3. Referensi/codegraph.md` + auto-install/upgrade CLI), **`juliusbrussee/caveman`** (Apache-2.0, 4 skill `sync_dir`: `caveman`, `caveman-compress`, `caveman-commit`, `caveman-review`), dan **`mksglu/context-mode`** (Elastic License 2.0 / ELv2, skill wajib `context-mode` + `3. Referensi/context-mode.md` + auto-install/upgrade paket lokal OSS dengan guard Node `>= 24.15.0` & larangan hosted Gateway); total naik ke **`61` skill aktif** (`8` lokal + `53` upstream di `24` repo) dan **`5` preset** (`core` + `efficiency`).
- **M005 (2026-12-22):** Perampingan katalog upstream bebas bloat (`67 -> 55` skill terkurasi: `6` lokal + `49` upstream di `21` repo), penambahan `update_mode: "sync_reference"` di `Update-KarsaSkills.ps1` & `Bootstrap-Skills.ps1` untuk menyinkronkan katalog 600+ repo video (`zhuyansen/awesome-claude-video-skills`) ke `3. Referensi/katalog-skill-video.md`, sinkronisasi `ForDoc` `v0.2.0` + `naskah-id` + `skill-presets.json` + installer lintas-runtime `.karsa-managed.json` + boot L0/L1/L2, serta pembaruan video promo HyperFrames.
- **M004 (2026-12-17):** Sinkronisasi `ForDoc` terbaru (`7832c20`, gerbang wajib 3-skill prosa), penambahan `hardikpandya/stop-slop` & `Aydrz/sakha` (`v0.10`) ke `skill-sources.json` (`28` repo / `60` upstream + `6` lokal = `66` skill), serta pemisahan `NOTICE` dari `LICENSE` agar GitHub mendeteksi `MIT`.
- **M003 (2026-12-15):** Pembaruan skill **`yama`** (`v0.1`, `496` kata `< 500w`) menjadi persona hakim iblis mandiri beserta aturan alih kendali `/yama` di `karsa-core.md` dan `global-slash-commands-and-agents.md`.
- **M002 (2026-12-14):** Integrasi skill **Yama** (`v0.1`, `495` kata, dua-gerbang uji realitas dan negosiator Devil's Pact prarilis/PRD) -> total `64` skill aktif (`6` lokal + `58` upstream).
- **M001 (2026-12-10):** Inisialisasi **Karsa** (`ForDoc` v1.0, struktur urut `1..6`, 26 repo skill pihak ketiga di `skill-sources.json` & `CREDITS-AND-LICENSES.md`).

Riwayat lengkap: [[4. Memori/07-jejak-sesi]] | [[6. Arsip/1. Sesi Lama/session-log-archive]].
