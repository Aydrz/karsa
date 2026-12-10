---
title: "Aturan Struktur Vault Brain OS"
type: system
status: aktif
area: sistem
created: 2026-12-10
updated: 2026-12-10
tags: [jenis/system, area/sistem]
source_of_truth: true
review_cycle: yearly
---

# Aturan Struktur Vault Brain OS

1. **Pembacaan Skill Fisik:** Selalu baca `SKILL.md` (`<= 800 baris`) secara utuh sebelum bekerja dan baca ulang saat domain berubah.
2. **Standar Kualitas:** Kode KISS/YAGNI tanpa `TODO`, UI wajib memuat `unslop` + `impeccable` + `frontend-design` + `antislop-ui`, dokumen formal/akademik gunakan `ForDoc`.
3. **Batas Aman:** Lindungi `.env`/secret, dilarang hapus file atau `git push` tanpa izin tertulis pemilik Vault, dan jaga catatan pribadi tetap offline atau di repo Private.
4. **Verifikasi:** Luluskan `Tidy-Vault.ps1`, `Audit-BrainOS.ps1`, dan `Test-BrainOS.ps1` (`Exit Code 0`) sebelum menyatakan selesai.
