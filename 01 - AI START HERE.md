---
title: "AI Start Here - Brain OS Onboarding Entrypoint"
type: system
status: aktif
area: sistem
created: 2026-12-10
updated: 2026-12-10
tags: [jenis/system, status/aktif, area/sistem, topik/ai]
aliases: [AI START HERE, Start Here]
source_of_truth: true
review_cycle: on-change
---

# 01 - AI START HERE (Brain OS Starter)

> **Pemilik Vault:** [DIISI SAAT ONBOARDING] | **AI Partner:** [DIISI SAAT ONBOARDING]
> **Status Onboarding:** Jika masih berupa template, baca `ONBOARDING-PROMPT.md` dan wawancarai pengguna terlebih dahulu untuk mengisi seluruh identitas & preferensi!

## Urutan Baca Wajib (Lazy-Load 4 Berkas Inti)
1. Baca [[AGENTS]] untuk aturan utama workspace, keselamatan, dan kualitas kode/UI.
2. Baca [[4. Memori/01-brain-synapse|Status Aktif Vault]] untuk ringkasan status terkini.
3. Baca [[4. Memori/08-skill-registry|Skill Registry]] untuk memetakan tugas ke skill fisik di `.agents/skills/` (wajib baca penuh `SKILL.md <= 800` baris sebelum eksekusi).
4. Muat berkas spesifik domain hanya saat dibutuhkan (`1. Proyek/<slug>/README.md`, `4. Memori/03-user-identity.md`, `4. Memori/06-conversation-context.md`).

## Ringkasan Cepat
- **Topologi Folder:** `1. Proyek/`, `2. Kerja/`, `3. Referensi/`, `4. Memori/`, `5. Sistem/`, `6. Arsip/`, `.agents/`.
- **Daftar Skill & Kredit:** 5 skill lokal bawaan (`ForDoc`, `user-profile`, `malingwarna`, `learn`, `framer-motion-react`) + 58 skill pihak ketiga dari 26 repo GitHub (`CREDITS-AND-LICENSES.md`).
- **Verifikasi Akhir:** Jalankan `5. Sistem/3. Otomasi/Tidy-Vault.ps1`, `Audit-BrainOS.ps1`, dan `Test-BrainOS.ps1` hingga `Exit Code 0`.
