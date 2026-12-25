---
title: "SOP - Membaca Skill Fisik & Verifikasi QA"
type: sop
status: aktif
area: sistem
created: 2026-12-10
updated: 2026-12-26
tags: [jenis/sop, area/sistem]
source_of_truth: true
review_cycle: monthly
---

# SOP - Membaca Skill Fisik & Verifikasi QA

1. Cek `4. Memori/08-pustaka-skill.md` lalu baca penuh `.agents/skills/<skill>/SKILL.md` (`<= 800` baris) sebelum bekerja.
2. Jika domain berubah di tengah percakapan, baca ulang skill domain baru tersebut.
3. Aktifkan otomatis skill wajib sesuai domain: `codegraph` (repo kode + auto-install CLI), `context-mode` (output command/log/web `>= 5 KB`), `caveman-commit`/`caveman-review`/`caveman-compress`, `unslop` (semua tugas UI), `ForDoc` (dokumen formal/akademik), dan `yama` (uji realitas ide/PRD/MVP).
4. Untuk menjaga seluruh 24 repo upstream, 3 referensi `sync_reference`, dan CLI pendamping tetap mutakhir, jalankan `Update-KarsaSkills.ps1` atau aktifkan jadwal mingguan lewat `Register-KarsaAutoUpdate.ps1`.
5. Setelah pekerjaan selesai, jalankan `Tidy-Karsa.ps1`, `Audit-Karsa.ps1`, dan `Test-Karsa.ps1` hingga seluruhnya lulus dengan `Exit Code 0`.
