---
title: "SOP - Membaca Skill Fisik & Verifikasi QA"
type: sop
status: aktif
area: sistem
created: 2026-12-10
updated: 2026-12-10
tags: [jenis/sop, area/sistem]
source_of_truth: true
review_cycle: monthly
---

# SOP - Membaca Skill Fisik & Verifikasi QA

1. Cek `4. Memori/08-skill-registry.md` lalu baca penuh `.agents/skills/<skill>/SKILL.md` (`<= 800` baris).
2. Jika domain berubah di tengah percakapan, baca ulang skill domain baru tersebut.
3. Setelah pekerjaan selesai, jalankan `Tidy-Vault.ps1`, `Audit-BrainOS.ps1`, dan `Test-BrainOS.ps1` hingga `Exit Code 0`.
