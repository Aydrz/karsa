---
trigger: model_decision
description: "Protokol QA, perawatan memori rolling buffer, dan pencatatan telemetri Vault"
---
# Protokol QA & Memori Vault

- Setiap perubahan besar pada Vault wajib diperbarui di `4. Memori/01-inti-karsa.md`, `06-konteks-kini.md`, `07-jejak-sesi.md` (jaga buffer 5-6 sesi dengan `Trim-SessionLog.ps1`), dan `13-jejak-capaian.md`.
- Jalankan `Tidy-Karsa.ps1`, `Audit-Karsa.ps1`, dan `Test-Karsa.ps1` sampai lulus `Exit Code 0`.
