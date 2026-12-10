---
name: malingwarna
description: "Use when creating Adobe Lightroom presets (.xmp) or matching 3D LUTs (.cube) from a reference photo (with or without a target raw/sample photo), extracting color grading, tone curves, 8-channel HSL, and film grain locally without paid APIs. Triggers on: malingwarna, preset lightroom, buat preset, tiru warna foto, photo reference preset, .xmp preset, color match foto, lut dari foto."
metadata:
  version: "1.0.1"
  last_updated: "2026-11-27"
  status: active
---

# Malingwarna - Pembuat Preset Lightroom (`.xmp`) & 3D LUT (`.cube`)

Skill lokal 100% offline untuk menyalin karakter warna, tone curve, HSL 8 kanal, 3-way Color Grading, Camera Calibration, dan grain dari foto referensi menjadi file preset **Adobe Lightroom `.xmp`** valid (Lightroom Classic, CC, Mobile, Camera Raw) serta opsional **3D LUT `.cube`** (`33x33x33`) untuk DaVinci Resolve dan CapCut.

---

## 1. Dua Mode Kerja

1. **Mode 1 - Hanya 1 Foto Referensi:** Jalankan `analyze_ref.mjs` pada foto referensi, baca data piksel + amati foto secara visual via `read_file`, poles resep JSON, lalu jalankan `generate_preset.mjs` untuk menghasilkan `.xmp` (+ opsional `.cube`).
2. **Mode 2 - Foto Referensi + 1 Foto Target Pengguna (Disarankan):** Jalankan `analyze_ref.mjs --ref <ref> --target <target>`, hasilkan `.xmp` + strip visual `preview_compare.png` (`REFERENCE | BEFORE | AFTER`), inspeksi `preview_compare.png` secara fisik via `read_file`, lalu lakukan 1 kali fine-tune resep jika warna kulit, shadow tint, atau fade belum cocok.

---

## 2. Alur Eksekusi Wajib (4 Langkah)

### Langkah 1: Analisis Piksel Terukur + Inspeksi Visual
Jalankan skrip analisis lewat `node` (zero external dependency, contoh sintaks PowerShell Windows):

```powershell
node .agents/skills/malingwarna/scripts/analyze_ref.mjs `
  --ref "<path-foto-referensi>" `
  --target "<opsional-mode-2-foto-target>" `
  --name "<Nama Preset>" `
  --group "Malingwarna" `
  --out "<temp-dir>/analysis.json"
```

Flag opsional:
- `--no-skin-guard`: matikan pembatas warna kulit hanya jika Pengguna secara eksplisit meminta gaya warna ekstrem/stylized.
- `--lock-exposure`: ikut kunci `Exposure2012` (bawaan **mati** agar preset fleksibel di berbagai pencahayaan).

Wajib baca foto referensi secara fisik dengan `read_file` agar pembacaan visual (genre, mood, kualitas cahaya, warna kulit, karakter film) melengkapi angka histogram di `analysis.json`.

### Langkah 2: Kalibrasi Resep JSON
Buka `<temp-dir>/analysis.json` dan sesuaikan objek `recipe` sebelum merender `.xmp`:
- **Tone Curve (`toneCurve.luma`, `red`, `green`, `blue`):** pastikan titik `x` naik ketat `0..255`. Lifted black filmic umumnya `y0 = 15..32`; highlight matte roll-off `y255 = 220..244`.
- **Skin-Tone Guard (Aktif Default):** untuk foto manusia/liputan humas, jaga `hsl.orange.hue` di `[-12, +12]` dan `hsl.orange.sat` di `[-20, +18]` agar kulit tidak oranye neon atau pucat kehijauan.
- **Exposure & WB Aman:** pertahankan `basic.exposure = 0` (tidak ditulis ke XML). Untuk preset universal RAW (`.ARW`/`.CR3`/`.DNG`), biarkan `tempDelta = 0` dan `tintDelta = 0` (WB tetap `As Shot`) lalu simpan mood hangat/dingin di `colorGrading`, `toneCurve`, dan `calibration`. Untuk preset khusus JPG/non-RAW, `tempDelta`/`tintDelta` tipis (`-12..+12`) otomatis menulis `crs:WhiteBalance="Custom"` + `IncrementalTemperature`/`IncrementalTint`.
- **Camera Calibration (`calibration`):** pakai pergeseran kecil `redHue`, `greenHue`, `blueHue` (`-25..+25`) untuk look Kodak/Fuji/teal-orange yang halus tanpa merusak HSL (tersimulasi langsung di preview & `.cube` LUT).

### Langkah 3: Generate `.xmp`, `.cube` (Opsional), & Strip Preview (Mode 2)
```powershell
node .agents/skills/malingwarna/scripts/generate_preset.mjs `
  --recipe "<temp-dir>/analysis.json" `
  --out-xmp "<output-dir>/<Nama_Preset>.xmp" `
  --out-cube "<opsional-output-dir>/<Nama_Preset>.cube" `
  --ref "<opsional-mode-2-foto-referensi>" `
  --target "<opsional-mode-2-foto-target>" `
  --out-preview "<opsional-mode-2-temp-dir>/preview_compare.png"
```

### Langkah 4: Audit Visual & Validasi Output
1. Jika `--out-preview` dibuat (Mode 2), buka `preview_compare.png` lewat `read_file` dan bandingkan panel `REFERENCE`, `BEFORE`, dan `AFTER`:
   - Cek black point (apakah terlalu pekat/terlalu pudar dibanding referensi).
   - Cek keseimbangan shadow tint vs highlight tint.
   - Cek naturalitas warna kulit (tidak pecah atau bergeser hijau/magenta).
   - Jika meleset, revisi resep JSON lalu render ulang sekali lagi.
2. Pastikan berkas `.xmp` valid XML (`ProcessVersion="15.4"`, `SupportsAmount="True"`, 32-hex `UUID`) dan jika `.cube` dibuat, pastikan berformat `LUT_3D_SIZE 33` (`35.937` baris RGB).
3. Hapus berkas sementara di `%TEMP%` setelah selesai, lalu beri ringkasan slider kunci + panduan singkat impor ke Lightroom.

---

## 3. Referensi Teknis & Batasan
- Detail lengkap rentang parameter `crs:*`, perbedaan perilaku WB non-RAW vs RAW `.ARW`, catatan profil kamera Sony A7 II / FX30, dan lokasi folder impor Lightroom Classic / CC / Mobile ada di [`references/xmp-schema-and-calibration.md`](./references/xmp-schema-and-calibration.md).
- **Kejujuran Akurasi:** Dari 1 foto referensi tanpa foto mentahnya, preset adalah *starting point* akurat (~75-85% mood/warna); pengguna tetap bebas menggeser **Exposure**, **White Balance**, dan slider **Preset Amount (0-200%)** di Lightroom sesuai cahaya foto masing-masing.
- **Uji Mandiri Skrip:** `node --test .agents/skills/malingwarna/tests/*.test.mjs`.
