---
name: learn
description: Extract and persist durable lessons, user preferences, architectural decisions, and error corrections to permanent memory to prevent repeated mistakes.
---

# Continuous Learning & Knowledge Extraction Protocol

> **Prinsip Utama:** Setiap kesalahan yang pernah diperbaiki atau preferensi yang pernah dinyatakan oleh Pengguna tidak boleh berulang di sesi-sesi berikutnya. Pengetahuan harus dipersistensikan secara konkret ke dalam memori persisten atau skill yang relevan.

---

## 1. When to Trigger /learn

Gunakan skill ini secara otomatis ketika mendeteksi salah satu kondisi berikut:
1. **User Correction / Feedback:** Pengguna mengoreksi gaya, format, kecepatan, logika, alur kerja, atau pilihan alat (contoh: "kelamaan", "jangan gunakan font X", "harus selalu 1080x1350 px").
2. **Post-Incident / Bug Fix:** Selesai menyelesaikan bug non-trivial atau rintangan sistem yang memakan waktu atau memerlukan workaround khusus.
3. **Architectural / Design Discovery:** Menemukan pola desain baru, sistem layout yang berhasil, atau konvensi kode baru yang harus dijadikan standar proyek.
4. **Tool / Runtime Quirk:** Menemukan batasan atau perilaku khusus pada tool lingkungan (seperti batasan PowerShell Windows, ImageMagick, ffmpeg, CDP, dll.).

---

## 2. The 4-Pillar Extraction Pipeline

Setiap pembelajaran diklasifikasikan ke dalam 4 pilar memori utama:

### Pilar 1: User Preferences & Interaction Rules
- **Target File:** `4. Memori/04-preference-evolution.md` dan/atau `4. Memori/03-user-identity.md`.
- **Fokus:** Preferensi komunikasi Pengguna, gaya koding yang disukai/dihindari, konvensi penamaan, dan aturan bisnis.
- **Format Catatan:**
  ```markdown
  - **[PREF-XXX] Judul Singkat:** Keterangan aturan konkret. Mengapa aturan ini ada dan bagaimana cara menerapkannya secara deterministik.
  ```

### Pilar 2: Lessons Learned & Anti-Patterns
- **Target File:** `4. Memori/10-bug-and-error-log.md`.
- **Fokus:** Kesalahan teknis, kegagalan eksekusi, asumsi yang keliru, dan tindakan pencegahannya.
- **Format Catatan:**
  ```markdown
  ### LRN-XXX: Judul Kejadian (YYYY-MM-DD)
  - **Konteks:** Apa yang sedang dikerjakan saat masalah muncul.
  - **Akar Masalah (Root Cause):** Mengapa kegagalan terjadi secara teknis.
  - **Solusi Definitif:** Cara tepat yang menyelesaikan masalah.
  - **Invarian Masa Depan:** Aturan mutlak yang harus ditaati agar tidak terulang.
  ```

### Pilar 3: Skill & Workflow Synthesis
- **Target File:** Berkas `SKILL.md` di `.agents/skills/<skill-name>/` atau skrip utilitas di folder proyek.
- **Fokus:** Jika pembelajaran berupa prosedur multi-langkah yang dapat digunakan kembali, buat skill baru via `writing-skills` atau perbarui skill yang sudah ada.
- **Prinsip:** Pastikan setiap `SKILL.md` berukuran `<= 800` baris fisik dan bebas AI slop serta tanda em dash.

### Pilar 4: Active Working Memory (`01-brain-synapse.md`)
- **Target File:** `4. Memori/01-brain-synapse.md`.
- **Fokus:** Pembaruan status terkini (`Waktu Pembaruan`, `Kondisi Vault Saat Ini`, dan `Catatan Terakhir`).
- **Prinsip:** Menjaga agar konteks aktif sesi berikutnya langsung menyerap pembaruan tanpa kehilangan riwayat penting.

---

## 3. Step-by-Step Learning Procedure

1. **Identifikasi Inti Pelajaran:**
   - Pisahkan emosi atau keluhan sesaat dari akar fakta teknis.
   - Temukan aturan deterministik yang dapat diterapkan mesin/AI.

2. **Cek Duplikasi Memori:**
   - Gunakan `grep_search` pada `4. Memori/` untuk memastikan aturan serupa belum pernah dicatat sebelumnya.
   - Jika sudah ada, perbarui dengan nuansa baru (*append-only* atau spesifikasi lebih tajam).

3. **Formulasikan Aturan Konkret:**
   - Hindari kata-kata abstrak atau klise AI.
   - Tulis instruksi langkah demi langkah atau batasan biner yang jelas (*do this, never do that*).

4. **Tulis ke Berkas Fisik (Physical File Grounding):**
   - Gunakan tools edit untuk menyimpan ke berkas memori yang tepat.
   - Pastikan format markdown rapi dan terstruktur.

5. **Verifikasi & Sinkronisasi:**
   - Jalankan `Test-BrainOS.ps1` atau `Lint-Constitution.ps1` jika memori sistem terpengaruh.
   - Jalankan `Sync-BrainOS.ps1` untuk menjaga paritas lokal dan cloud mirror.

---

## 4. Anti-Patterns in Learning

- **Dilarang mencatat hal sepele/transien:** Jangan mencatat nama file sementara atau perintah acak yang hanya berlaku satu detik.
- **Dilarang menggunakan tanda em dash:** Patuhi aturan Anti-Slop R-02. Gunakan tanda titik dua (:), koma (,), titik (.), atau tanda kurung ().
- **Dilarang berasumsi tanpa konfirmasi:** Jika maksud Pengguna ambigu, mintalah klarifikasi singkat sebelum memformulasikan aturan permanen.
- **Dilarang menunda persistensi:** Jangan biarkan pembelajaran hanya ada di konteks obrolan yang dapat terpotong ringkasan. Persistensikan seketika.