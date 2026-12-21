---
title: "Konteks Percakapan Aktif & Handoff Lintas-Agent"
type: doc
status: aktif
area: sistem
created: 2026-12-10
updated: 2026-12-21
tags: [jenis/doc, area/sistem, topik/handoff]
source_of_truth: false
review_cycle: on-change
---

# Konteks Percakapan Aktif

## Amplop Handoff Lintas-Agent (Mode Offer, Bukan Auto-Claim)

> **Aturan:** Jika ada handoff berstatus `open`, agent baru di sesi berikutnya cukup **menawarkan** kelanjutannya kepada pemilik Vault. Ubah ke `claimed` hanya saat pengguna memilih melanjutkan pekerjaan tersebut agar sesi lain yang topiknya berbeda tidak menghabiskan handoff ini secara keliru.

| Field | Nilai |
| :--- | :--- |
| `handoff_id` | `ho-onboarding-001` |
| `status` | `open` (`open` / `claimed` / `closed`) |
| `origin_agent` | `starter-template` |
| `target_agent` | `any` |
| `workspace` | `vault-root` |
| `next_actions` | Jalankan `Bootstrap-Skills.ps1`, `Install-KarsaSkills.ps1`, lalu wawancara `ONBOARDING-PROMPT.md`. |
| `traps_to_avoid` | Jangan jalankan `git push` atau menimpa folder skill non-Karsa tanpa memeriksa peringatan `TARGET_CONFLICT`. |

## Aktif & Menunggu Aksi
- **Onboarding Vault:** Menunggu pemilik baru menjalankan `Bootstrap-Skills.ps1`, `Install-KarsaSkills.ps1`, dan sesi wawancara dari `ONBOARDING-PROMPT.md`.
