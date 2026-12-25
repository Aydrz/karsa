---
trigger: model_decision
description: "Sinkronisasi 57 skill terverifikasi Vault ke global, update 21 repo upstream, dan opsi -FullSetup"
---
# Sinkronisasi Skill, MCP, dan Global Rules Vault

- Sumber skill Vault berada di `.agents/skills/` (`7` skill lokal & jembatan wajib incl. `ForDoc`, `yama`, `codegraph`, `context-mode` + `50` skill upstream terverifikasi `0` skip + `3` `sync_reference` dari `21` repo GitHub di `5. Sistem/1. Konfigurasi/skill-sources.json`).
- Pasang seluruh skill pihak ketiga saat setup awal secara aman dengan `5. Sistem/3. Otomasi/Bootstrap-Skills.ps1` (tambahkan flag opt-in `-FullSetup` bila ingin sekalian memasang CLI pendamping, menautkan MCP `~/.gemini/config/mcp_config.json`, dan mendaftarkan jadwal mingguan `Karsa-AutoUpdate`).
- Perbarui berkala seluruh 21 repo, 3 referensi auto-sync, dan CLI pendamping dengan `Update-KarsaSkills.ps1` (atau kelola jadwal otomatis lewat `Register-KarsaAutoUpdate.ps1`).
- Sinkronkan Global Rules `.agents/global-rules/*.md` dan preset skill (`core`, `efficiency`, `academic`, `frontend`, `video`, `all`) ke target runtime memakai `Install-KarsaSkills.ps1`.
