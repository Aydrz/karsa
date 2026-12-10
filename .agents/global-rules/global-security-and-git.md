---
trigger: model_decision
description: "Batas keamanan rahasia, aturan Git, dan pemisahan Vault pribadi vs publik"
---
# Keamanan, Git, & Pemisahan Data

- Dilarang keras membaca, mencetak, atau menaruh file `.env`, API key, token, password, atau data sensitif ke dalam catatan Vault maupun commit Git.
- Jangan menghapus file/folder atau menjalankan `git push` tanpa persetujuan tertulis pengguna.
- Pisahkan tegas Vault pribadi (offline / private) dari repositori publik agar nol kebocoran data pribadi.
