# Panduan Instalasi & Pemakaian Brain OS Starter

## Prasyarat
- **Windows 10/11** dengan PowerShell 5.1+ (atau macOS/Linux untuk penggunaan manual folder `.agents/skills/`).
- **Git** terpasang dan dapat diakses di terminal (`git --version`).
- Opsional: **Obsidian** (untuk membaca/mengelola Vault secara visual), **Node.js 22+** & **FFmpeg** (untuk skill video seperti `hyperframes` dan `remotion`), **Python 3.11+** (untuk `malingwarna`, `pdf`, `docx`, dan skrip analisis).

## Langkah Instalasi Lengkap

### 1. Clone atau Unduh Starter Kit
```powershell
git clone https://github.com/Aydrz/brain-os-starter.git "My-Brain"
cd "My-Brain"
```
*(Saran: hapus folder `.git` starter atau ubah `origin` ke repositori **Private** milikmu sendiri jika ingin mem-backup catatan pribadimu. Jangan pernah mem-push catatan pribadi atau `.env` ke repo publik!)*

### 2. Tarik 58 Skill Pihak Ketiga dari Author Aslinya
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Bootstrap-Skills.ps1"
```
Apa yang dilakukan skrip ini?
- Membaca daftar 26 repositori GitHub resmi di `5. Sistem/1. Konfigurasi/skill-sources.json`.
- Melakukan shallow clone ringan (`--depth 1`, otomatis menonaktifkan Git LFS & mengaktifkan `core.longpaths=true`).
- Menyalin seluruh skill bersih (`UTF-8 No-BOM`, `<= 800` baris per `SKILL.md`, tanpa folder demo raksasa) ke `.agents/skills/` dan mencerminkannya ke `%USERPROFILE%\.gemini\config\skills\` (otomatis melewati duplikat jika plugin `superpowers` sudah terpasang).

### 3. Sinkronkan Global Rules & Konfigurasi Antigravity
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Install-AntigravitySkills.ps1"
```
Skrip ini menyalin 5 Global Rules modular dari `.agents/global-rules/` ke `%USERPROFILE%\.gemini\config\rules/` dan membuat `.agents/skills.json` dengan format UTF-8 tanpa BOM.

### 4. Lakukan Wawancara Onboarding AI
Buka folder Vault di AI editor pilihanmu dan kirim prompt dari [ONBOARDING-PROMPT.md](ONBOARDING-PROMPT.md).

### 5. Verifikasi Integritas Vault
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Tidy-Vault.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Audit-BrainOS.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Test-BrainOS.ps1"
```
Pastikan seluruh skrip selesai dengan `Exit Code 0`.

## Pembaruan Skill Berkala
Kapan pun ingin mengecek pembaruan dari 26 repo upstream:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Update-VaultAndSkills.ps1"
```
Gunakan `-CheckOnly` jika hanya ingin melihat repo mana yang punya commit baru tanpa menimpa file lokal.

## Dual-Sync Lokal <-> Cloud Backup (Opsional)
Jika kamu menyimpan Vault utama di SSD/disk lokal dan ingin mencerminkannya ke Google Drive / OneDrive:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\5. Sistem\3. Otomasi\Sync-BrainOS.ps1" -SourcePath "D:\My-Brain" -MirrorPath "G:\My Drive\My-Brain"
```
