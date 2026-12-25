---
trigger: model_decision
description: "Sinkronisasi 61 skill Vault ke global, update 24 repo GitHub upstream, MCP auto-wiring, dan jadwal auto-update"
---
# Sinkronisasi Skill, MCP, dan Global Rules Vault

- Sumber skill Vault berada di `.agents/skills/` (`8` skill lokal & jembatan wajib incl. `ForDoc`, `yama`, `codegraph`, `context-mode` + `53` skill upstream + `3` `sync_reference` dari `24` repo GitHub di `5. Sistem/1. Konfigurasi/skill-sources.json`).
- Pasang seluruh skill pihak ketiga, CLI pendamping (`codegraph` MIT & `context-mode` ELv2), entri MCP Antigravity (`~/.gemini/config/mcp_config.json`), serta jadwal mingguan Windows (`Karsa-AutoUpdate`) saat setup awal dengan `5. Sistem/3. Otomasi/Bootstrap-Skills.ps1`.
- Perbarui berkala seluruh 24 repo, 3 referensi auto-sync, dan CLI pendamping dengan `Update-KarsaSkills.ps1` (atau kelola jadwal otomatis lewat `Register-KarsaAutoUpdate.ps1`).
- Sinkronkan Global Rules `.agents/global-rules/*.md` dan preset skill (`core`, `efficiency`, `academic`, `frontend`, `video`, `all`) ke target runtime memakai `Install-KarsaSkills.ps1`.
