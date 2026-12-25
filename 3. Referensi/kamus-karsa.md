---
title: "Glosarium Istilah Kanonis"
type: reference
status: aktif
area: referensi
created: 2026-12-10
updated: 2026-12-26
tags: [jenis/reference, area/referensi]
source_of_truth: true
review_cycle: monthly
---

# Glosarium Istilah Kanonis

| Istilah | Definisi |
| :--- | :--- |
| **Karsa** | Sistem Vault memori jangka panjang berbasis Markdown & folder `.agents/` agar konteks kerja lintas sesi AI selalu konsisten. |
| **ForDoc** | Skill terpadu produksi dokumen formal/akademik native `.docx`/`.pdf` (6 preset, bundel 6 skill MIT incl. `naskah-id`) dan pendamping PRD tugas kuliah. |
| **Yama** | Skill arbiter dua-gerbang (viabilitas & eksorsisme kompleksitas) serta negosiator Devil's Pact untuk uji realitas ide, audit repo/PRD, pemangkasan MVP, dan pembekuan eksekusi prarilis/PRD. |
| **CodeGraph** | Graf pengetahuan kode semantik berbasis AST lokal + MCP `codegraph_explore` (`colbymchenry/codegraph`, MIT) yang dipakai otomatis sebelum loop grep/read berulang pada repo kode. |
| **Context Mode** | Plugin MCP sandbox SQLite FTS5 lokal (`mksglu/context-mode`, Elastic License 2.0 / ELv2) yang menahan keluaran mentah `>= 5 KB` agar tidak membanjiri jendela konteks AI (syarat Node `>= 24.15.0`, fallback filter lokal bila di bawahnya). |
| **Caveman** | Paket 4 skill efisiensi token (`juliusbrussee/caveman`, Apache-2.0): `caveman-commit`, `caveman-review`, `caveman-compress`, dan `caveman` opt-in tanpa mengubah formalitas kode maupun dokumen resmi. |
| **sync_reference** | Mode sinkronisasi pada `Update-KarsaSkills.ps1` dan `Bootstrap-Skills.ps1` untuk menarik dokumentasi/katalog upstream langsung ke `3. Referensi/*.md` tanpa membebani konteks prompt `<skills>`. |
| **Lazy-Load** | Pola memuat hanya berkas inti di awal sesi (boot L0/L1/L2) dan membaca dokumen proyek/skill detail hanya saat dibutuhkan agar hemat konteks. |
| **Rolling Buffer** | Pembatasan log sesi aktif (`07-jejak-sesi.md`) pada 5-6 sesi terbaru sementara riwayat lama dipindah otomatis ke `6. Arsip/1. Sesi Lama/`. |
