---
trigger: model_decision
description: "Sinkronisasi skill Vault ke global, update repo GitHub upstream, dan pemeliharaan aturan"
---
# Sinkronisasi Skill dan Global Rules Vault

- Sumber skill Vault berada di `.agents/skills/` (5 skill lokal + 58 skill pihak ketiga dari 26 repo GitHub di `5. Sistem/1. Konfigurasi/skill-sources.json`).
- Pasang seluruh skill pihak ketiga saat setup awal dengan `5. Sistem/3. Otomasi/Bootstrap-Skills.ps1`, dan perbarui berkala dengan `Update-VaultAndSkills.ps1`.
- Sinkronkan Global Rules `.agents/global-rules/*.md` ke `%USERPROFILE%\.gemini\config\rules\` memakai `Install-AntigravitySkills.ps1`.
