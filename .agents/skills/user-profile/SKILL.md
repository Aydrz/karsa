---
name: user-profile
description: "Use when grounding responses in the Vault owner's identity, working style, active projects, tech stack, communication preferences, document formatting rules, and Brain OS safety rules. Filled automatically during onboarding interview."
metadata:
  version: "1.0.0"
  last_updated: "2026-12-10"
  status: template
  scope: global
---

# Profil Pengguna & Preferensi Kerja (Template - Isi Saat Onboarding)

> Catatan untuk AI: Jika bagian di bawah masih berisi `[DIISI SAAT ONBOARDING]`, jalankan sesi wawancara onboarding dari `ONBOARDING-PROMPT.md` dan `01 - AI START HERE.md` terlebih dahulu untuk melengkapi profil pemilik Vault.

## 1. Identitas & Gaya Komunikasi
- **Nama & Panggilan:** [DIISI SAAT ONBOARDING]
- **Domisili / Zona Waktu:** [DIISI SAAT ONBOARDING]
- **Nama & Gaya Persona AI:** [DIISI SAAT ONBOARDING: contoh formal/santai/ringkas/interaktif]
- **Gaya Kerja:** [DIISI SAAT ONBOARDING: misal langsung ke inti, beri Opsi A/B/C untuk keputusan besar]
- **Bahasa:** Bahasa Indonesia natural (bebas em-dash/en-dash dan klise AI); isi kode, makalah, dan dokumen resmi tetap 100% formal.

## 2. Peran, Tech Stack & Proyek Aktif
- **Peran Utama:** [DIISI SAAT ONBOARDING: Mahasiswa / Developer / Desainer / Freelancer / dll.]
- **Tech Stack & Alat Utama:** [DIISI SAAT ONBOARDING]
- **Folder Kerja Lokal:** [DIISI SAAT ONBOARDING]
- **Daftar Proyek Aktif:** Lihat `1. Proyek/README.md` (selalu prioritaskan `1. Proyek/<slug>/README.md` dan instruksi chat terbaru).

## 3. Aturan Kerja, UI, Dokumen & Keamanan
- **Kode & UI:** Sederhana dan lengkap (KISS/YAGNI, tanpa `TODO`). Semua tugas UI wajib membaca `unslop` + `impeccable` + `frontend-design` + `antislop-ui`.
- **Dokumen Formal/Akademik:** Gunakan skill `ForDoc` (bawaan A4 `4-4-3-3 cm`, TNR 12 pt 2 spasi, dapat disesuaikan pedoman kampus/instansi pengguna).
- **Keamanan:** Jangan pernah membuka `.env`, API key, atau token. Jangan menghapus file/folder atau `git push` tanpa izin tertulis pemilik Vault. Jaga Vault pribadi tetap offline kecuali pemilik secara sadar membuat salinan publik terpisah.
