<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="brand/svg/karsa-banner-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="brand/svg/karsa-banner-light.svg">
    <img alt="Karsa - AI Personal Memory Vault" src="brand/svg/karsa-banner-dark.svg" width="100%">
  </picture>
</p>

<p align="center">
  <strong>Offline-First AI Personal Memory Vault &amp; 63-Skill Ecosystem</strong><br>
  Satu sistem memori jangka panjang, aturan anti-slop, skill dokumen <code>ForDoc</code>, dan 63 skill lintas AI coding assistant.
</p>

---

# Karsa - AI Personal Memory Vault & 63-Skill Ecosystem

Starter kit (bibit) **offline-first AI Memory Vault** siap pakai untuk membangun sistem pengetahuan pribadi, manajemen proyek, memori sesi AI, aturan kerja anti-slop, dan ekosistem **63 agent skills** lintas AI coding assistant (**Antigravity, Claude Code, Cursor, Windsurf, Copilot, Cline, ChatGPT**).

Cukup clone repositori ini, jalankan 1 skrip bootstrap untuk menarik seluruh skill open-source langsung dari author aslinya, lalu tempel prompt wawancara onboarding agar AI mengisi seluruh Vault sesuai identitas, pekerjaan, kampus, dan proyek milikmu.

## Fitur Utama
- **Struktur Vault Rapi Berurutan (`1..6`):** Topologi bersih tanpa angka lompat (`01 - AI START HERE.md`, `02 - MASTER DIRECTORY.md`, `1. Proyek/` s.d. `6. Arsip/`).
- **Wawancara Onboarding Otomatis (`ONBOARDING-PROMPT.md`):** AI akan mewawancarai pemilik baru secara terstruktur lalu mengisi identitas, preferensi, gaya bahasa, dan daftar proyek secara otomatis.
- **Skill `ForDoc` Bawaan:** Mesin dokumen formal/akademik native `.docx`/`.pdf` (standar pengetikan karya ilmiah `A4`, margin `4-4-3-3 cm`, TNR 12 pt, 5-Tier QA) + alur pembuatan & eksekusi PRD tugas aplikasi, dapat disesuaikan dengan pedoman kampus/instansi mana pun.
- **Ekosistem 63 Skill Terkurasi + Atribusi Transparan:** 5 skill lokal bawaan (`ForDoc`, `user-profile`, `malingwarna`, `learn`, `framer-motion-react`) + **58 skill open-source dari 26 repo GitHub** (`unslop` wajib UI, `hyperframes` 6 Core Skills video, `superpowers` 15 skill engineering, `impeccable`, `antislop` 7/7, `design-md-catalog` 134 brand, `shadcn`, `playwright-cli`, `supabase`, `craft-anything`, `logo-design`, `brand-identity`, `manim`, `remotion`, `onetake`, dll.). Lihat kredit lengkap di [CREDITS-AND-LICENSES.md](CREDITS-AND-LICENSES.md).
- **Auto-Update & QA Otomatis:** Skrip PowerShell portabel (`$env:USERPROFILE`, skip Git LFS otomatis, anti-BOM, anti-jargon, cek broken links, dan paritas global).
- **Zero Vendor Lock-In:** Satu sumber aturan utama di `AGENTS.md` dengan adapter tipis untuk `GEMINI.md`, `CLAUDE.md`, `.cursorrules`, `.windsurfrules`, `.clinerules`, dan `.github/copilot-instructions.md`.

## Struktur Folder
| Lokasi | Fungsi |
| :--- | :--- |
| `01 - AI START HERE.md` | Pintu masuk utama yang pertama dibaca AI setiap sesi baru. |
| `02 - MASTER DIRECTORY.md` | Peta indeks otomatis seluruh catatan Vault (digenerate `Tidy-Vault.ps1`). |
| `1. Proyek/` | Sumber fakta primer setiap proyek (`README.md`, `CONTEXT.md`, arsitektur). |
| `2. Kerja/` | Catatan operasional kerja, layanan, klien, atau perencanaan pribadi. |
| `3. Referensi/` | Glosarium istilah kanonis dan referensi teknis lintas proyek. |
| `4. Memori/` | Memori inti AI (`01`..`13`), audit, ringkasan proyek, dan template. |
| `5. Sistem/` | Konfigurasi (`skill-sources.json`, konstitusi), SOP, dan skrip otomasi PowerShell. |
| `6. Arsip/` | Penyimpanan riwayat sesi lama & skill lama (tidak dibaca sebagai status aktif). |
| `.agents/` | Skill lokal (`ForDoc`, `user-profile`, dll.), aturan Vault, dan template Global Rules. |

## Quickstart (3 Langkah)

### 1. Clone Repositori
```powershell
git clone https://github.com/Aydrz/karsa.git "My-Karsa-Vault"
cd "My-Karsa-Vault"
```

### 2. Pasang Seluruh 58 Skill Pihak Ketiga & Global Rules
Jalankan sekali lewat PowerShell (membutuhkan Git):
```powershell
powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Bootstrap-Skills.ps1"
powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Install-KarsaSkills.ps1"
```
> Detail instalasi, prasyarat, cara update berkala, dan troubleshooting ada di [INSTALL.md](INSTALL.md).

### 3. Jalankan Wawancara Onboarding dengan AI
Buka folder Vault ini di **Antigravity / Cursor / Claude Code / Windsurf**, lalu salin prompt di [ONBOARDING-PROMPT.md](ONBOARDING-PROMPT.md). AI akan menanyakan data dirimu dalam 1 batch singkat dan langsung mengisi seluruh file memori serta `user-profile`.

## Perawatan & QA Bawaan
- **Update seluruh 26 repo skill GitHub:** `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Update-KarsaSkills.ps1"`
- **Rapikan indeks & whitespace:** `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Tidy-Vault.ps1"`
- **Audit broken link & metadata:** `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Audit-Karsa.ps1"`
- **Validasi integritas Vault:** `powershell -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Test-Karsa.ps1"`

## Kredit & Lisensi
- Kerangka kerja starter kit, skrip otomasi, dan 5 skill lokal dirilis di bawah **MIT License** ([LICENSE](LICENSE)).
- Seluruh **58 skill pihak ketiga** dari **26 repositori upstream** tetap tunduk pada lisensi dan hak cipta masing-masing pembuat aslinya. Daftar lengkap kredit, tautan resmi, dan lisensi tercantum di [CREDITS-AND-LICENSES.md](CREDITS-AND-LICENSES.md).

## Identitas Visual & Logo Kit
Seluruh aset logo resmi **Karsa** (SVG, PNG resolusi tinggi, dark/light/mono, favicon & web icons) serta panduan pemakaian tersedia di folder [brand/](brand/) dan [BRAND-GUIDELINES.md](brand/BRAND-GUIDELINES.md).
