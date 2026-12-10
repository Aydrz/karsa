# XMP Schema, Calibration Ranges & Lightroom Import Guide

Referensi parameter Adobe Camera Raw (`crs:*`) yang dihasilkan oleh skill `malingwarna`.

## 1. Struktur Inti `.xmp` (ProcessVersion 15.4)
- **Header Wajib:** `crs:PresetType="Normal"`, `crs:Version="17.4"`, `crs:ProcessVersion="15.4"`, `crs:SupportsAmount="True"`, `crs:SupportsAmount2="True"`, `crs:UUID="<32-HEX-UPPERCASE>"`, `crs:HasSettings="True"`.
- **Exposure Non-Destruktif:** Saat `basic.exposure === 0`, atribut `crs:Exposure2012` sengaja tidak ditulis agar Lightroom tidak menimpa pengaturan exposure asli tiap foto.
- **White Balance (Non-RAW vs RAW `.ARW`):**
  - Saat `tempDelta` dan `tintDelta` bernilai `0`, `crs:WhiteBalance`, `crs:IncrementalTemperature`, dan `crs:IncrementalTint` tidak ditulis sehingga foto tetap mempertahankan WB `As Shot`. Ini **opsi paling aman untuk preset universal RAW (Sony `.ARW`, `.CR3`, `.DNG`)** karena Lightroom pada file RAW memakai nilai Kelvin mutlak (`crs:Temperature`/`crs:Tint`), bukan incremental WB.
  - Saat `tempDelta` atau `tintDelta` non-nol, `renderXmp` menulis `crs:WhiteBalance="Custom"` bersama `crs:IncrementalTemperature` / `crs:IncrementalTint` agar Lightroom menerapkannya dengan konsisten pada file non-RAW (JPG/PNG/TIFF). Untuk file RAW `.ARW`, simpan mood hangat/dingin utama lewat `colorGrading`, `toneCurve` (kanal Red/Blue), dan `calibration` lalu set `tempDelta = 0` dan `tintDelta = 0`.

## 2. Rentang Parameter Aman
| Grup | Parameter | Rentang Penuh | Rentang Aman Default |
| :--- | :--- | :---: | :---: |
| **Basic Tone** | `Contrast2012`, `Highlights2012`, `Shadows2012`, `Whites2012`, `Blacks2012` | `-100..+100` | `-60..+50` |
| **Presence** | `Texture`, `Clarity2012`, `Dehaze`, `Vibrance`, `Saturation` | `-100..+100` | `-40..+30` |
| **Tone Curve** | `ToneCurvePV2012` (Luma, Red, Green, Blue) | `x, y` in `0..255` | Lifted black `y0: 0..38`, highlight roll-off `y255: 215..255` |
| **HSL (8 Kanal)** | `Hue/Sat/Lum` (`Red`, `Orange`, `Yellow`, `Green`, `Aqua`, `Blue`, `Purple`, `Magenta`) | `-100..+100` | Skin Guard: `Orange Hue -12..+12`, `Orange Sat -20..+18` |
| **Color Grading** | `SplitToningShadowHue/Sat`, `ColorGradeMidtoneHue/Sat`, `SplitToningHighlightHue/Sat`, `ColorGradeShadow/Midtone/HighlightLum`, `ColorGradeBlending`, `SplitToningBalance` | Hue `0..360`, Sat `0..100`, Lum/Bal `-100..+100` | Shadow/Highlight Sat `5..35`, Blending `60..85` |
| **Calibration** | `ShadowTint`, `RedHue/Sat`, `GreenHue/Sat`, `BlueHue/Sat` | `-100..+100` | `-25..+25` untuk look filmic halus |
| **Effects** | `GrainAmount/Size/Frequency`, `PostCropVignetteAmount` | Grain `0..100`, Vig `-100..+100` | Grain `10..35`, Vignette `-20..0` |

## 3. Catatan Profil Kamera (Sony A7 II / FX30 & JPG Umum)
- Untuk file RAW Sony (`.ARW`) yang memiliki base skin tone agak kuning/hijau pada profil standar, gunakan `CameraProfile="Adobe Color"` atau `"Adobe Standard"`, set `tempDelta = 0` & `tintDelta = 0`, lalu pakai `calibration.redHue` `+5..+15` dan `hsl.yellow.hue` `-5..-15` agar kulit bersih natural.
- Untuk foto outdoor/liputan lapangan dengan dedaunan terang, turunkan `hsl.green.sat` (`-25..-55`) dan geser `hsl.green.hue` ke arah emerald (`+10..+25`) atau warm olive (`-15..-30`) sesuai referensi.

## 4. Cara Impor Cepat
- **Lightroom Classic (Windows):** Develop Module -> panel **Presets** -> klik `+` -> **Import Presets...** -> pilih file `.xmp` (otomatis masuk grup `Malingwarna`). Atau salin langsung ke `%APPDATA%\Adobe\CameraRaw\Settings\`.
- **Lightroom CC / Desktop:** Panel Presets -> menu `...` -> **Import Presets** -> pilih `.xmp` (otomatis sinkron ke Lightroom Mobile jika akun Adobe login).
- **DaVinci Resolve / CapCut (`.cube`):** Salin file `.cube` ke folder LUT proyek atau `C:\ProgramData\Blackmagic Design\DaVinci Resolve\Support\LUT\` (DaVinci) / menu **Adjustment -> LUT -> Import** (CapCut).
