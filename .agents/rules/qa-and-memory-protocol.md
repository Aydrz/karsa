---
trigger: model_decision
description: "Protokol QA, perawatan memori rolling buffer, dan pencatatan telemetri Vault"
---
# Protokol QA & Memori Vault

- Setiap perubahan besar pada Vault wajib diperbarui di `4. Memori/01-brain-synapse.md`, `06-conversation-context.md`, `07-session-log.md` (jaga buffer 5-6 sesi dengan `Trim-SessionLog.ps1`), dan `13-ai-telemetry-ledger.md`.
- Jalankan `Tidy-Vault.ps1`, `Audit-BrainOS.ps1`, dan `Test-BrainOS.ps1` sampai lulus `Exit Code 0`.
