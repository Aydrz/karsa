# Prompt Onboarding Wawancara AI (Salin & Tempel di Chat Pertama)

Buka folder Vault ini di AI assistant favoritmu (**Antigravity / Claude Code / Cursor / Windsurf**), lalu salin dan kirim teks di bawah ini pada percakapan pertama:

```text
Halo! Aku baru memasang Brain OS Starter ini dan ingin membangun Vault pribadiku dari nol.
Baca `01 - AI START HERE.md` dan `AGENTS.md` terlebih dahulu, lalu lakukan sesi wawancara singkat (1 batch terstruktur, maksimal 8 pertanyaan inti) untuk mengumpulkan:
1. Nama lengkap, nama panggilan, domisili/zona waktu.
2. Nama panggilan AI yang aku inginkan dan gaya komunikasi (santai/formal/ringkas/interaktif).
3. Peran utama & latar belakang (kuliah/jurusan/kampus, pekerjaan, freelance, atau usaha).
4. Tech stack, bahasa pemrograman, dan tools kreatif utama yang aku pakai sehari-hari.
5. Daftar proyek aktif beserta lokasi folder lokalnya (jika ada).
6. Pedoman penulisan dokumen formal/akademik khusus (jika berbeda dari preset default ForDoc: A4, margin 4-4-3-3 cm, Times New Roman 12 pt, 2 spasi).
7. Preferensi gaya UI/desain aplikasi favorit (warna aksen, font, dark/light mode).
8. Lokasi folder Vault utama dan (opsional) lokasi folder cloud backup untuk Dual-Sync.

Setelah aku menjawab, langsung isikan seluruh jawabanku ke:
- `01 - AI START HERE.md`
- `.agents/global-rules/brain-os-core.md`
- `.agents/skills/user-profile/SKILL.md` (dan mirror ke `%USERPROFILE%\.gemini\config\skills\user-profile\SKILL.md`)
- `4. Memori/01-brain-synapse.md`, `03-user-identity.md`, `04-preference-evolution.md`, `05-project-memory.md`, `06-conversation-context.md`
- `1. Proyek/README.md` dan folder proyek awalku
Lalu jalankan `Tidy-Vault.ps1`, `Install-AntigravitySkills.ps1`, `Audit-BrainOS.ps1`, dan `Test-BrainOS.ps1` sampai semuanya lulus `Exit Code 0`!
```
