# AGENTS.md - Aturan Utama Workspace (Workspace Rules)

> Pemilik Vault: [DIISI SAAT ONBOARDING] | AI Partner: [DIISI SAAT ONBOARDING] | Rujukan: `01 - AI START HERE.md`

- **Onboarding & Dual-Sync:** Jika profil masih kosong, wawancarai pengguna mengikuti `ONBOARDING-PROMPT.md`. Jika memakai backup cloud, jalankan `5. Sistem/3. Otomasi/Sync-Karsa.ps1` setelah selesai mengedit.
- **Membaca Skill Fisik (`.agents/skills/`):** Baca penuh `SKILL.md` (`<= 800` baris, jangan memotong) sebelum bekerja, baca ulang saat domain berubah, dan jangan cetak banner skill tambahan. Tugas UI wajib memuat `unslop`, `impeccable`, `frontend-design`, `design-md-catalog`, `antislop-ui`; dokumen formal/akademik gunakan `ForDoc`; uji realitas ide, audit PRD/repo, atau pembekuan cakupan sebelum coding/PRD gunakan `yama`; teks natural gunakan `humanizer` (bebas em-dash/en-dash).
- **Kode & Kejujuran Alat:** Tulis kode sederhana dan lengkap (KISS/YAGNI, tanpa `TODO` atau placeholder). Baca file asli sebelum mengutip, isi `-` bila tanpa data pengguna, minta izin sebelum scaffold besar, dan laporkan jujur bila tool absen atau tes gagal.
- **Batas Aman:** Jangan pernah membuka `.env`, API key, atau token. Jangan menghapus file/folder atau menjalankan `git push` tanpa izin tertulis pemilik Vault. Jangan mem-push catatan pribadi ke repositori publik.
- **Update, QA, & Memori:** Saat diminta `update`, jalankan `5. Sistem/3. Otomasi/Update-KarsaSkills.ps1` lalu `Install-KarsaSkills.ps1`. Sebelum selesai, luluskan QA (`Audit-Karsa.ps1`, `Test-Karsa.ps1` -> `Exit Code 0`) dan perbarui `4. Memori/07-jejak-sesi.md` (`Trim-SessionLog.ps1`) serta `4. Memori/13-jejak-capaian.md`.
