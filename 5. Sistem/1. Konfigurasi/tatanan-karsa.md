---
title: "Aturan Struktur Vault Karsa"
type: system
status: aktif
area: sistem
created: 2026-12-10
updated: 2026-12-25
tags: [jenis/system, area/sistem]
source_of_truth: true
review_cycle: yearly
---

# Aturan Struktur Vault Karsa

1. **Pembacaan Skill Fisik:** Selalu baca `SKILL.md` (`<= 800 baris`) secara utuh sebelum bekerja dan baca ulang saat domain berubah.
2. **Standar Kualitas & Skill Wajib:** Kode KISS/YAGNI tanpa `TODO`; wajib auto-pakai `codegraph` (codebase + auto-install CLI), `context-mode` (output `>= 5 KB`), `caveman-commit`/`caveman-review`/`caveman-compress` (`caveman` sesi hemat token tanpa merusak dokumen formal), UI wajib memuat `unslop` + `impeccable` + `frontend-design` + `antislop-ui`, dokumen formal/akademik gunakan `ForDoc`.
3. **Batas Aman:** Lindungi `.env`/secret, dilarang hapus file atau `git push` tanpa izin tertulis pemilik Vault, dan jaga catatan pribadi tetap offline atau di repo Private.
4. **Verifikasi:** Luluskan `Tidy-Karsa.ps1`, `Audit-Karsa.ps1`, dan `Test-Karsa.ps1` (`Exit Code 0`) sebelum menyatakan selesai.
