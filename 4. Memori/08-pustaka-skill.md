---
title: "Skill Registry - Karsa Skill Routing Directory"
type: system
status: aktif
area: sistem
created: 2026-12-10
updated: 2026-12-22
tags: [jenis/system, topik/skill-routing, topik/ai]
aliases: [skill registry, skill matrix]
source_of_truth: true
review_cycle: monthly
---

# Skill Registry - Karsa (55 Active Skills After Bootstrap)

Direktori routing untuk **55 active skills** (`6` skill lokal bawaan di `.agents/skills/` + `49` skill upstream yang dipasang via `5. Sistem/3. Otomasi/Bootstrap-Skills.ps1` dari `21` repo GitHub, termasuk `1` katalog video referensi auto-update via `sync_reference` di [[3. Referensi/katalog-skill-video]]). Lihat kredit & lisensi lengkap di [[CREDITS-AND-LICENSES]].

## 1. Alur Pemakaian Skill
1. Cocokkan tugas ke skill yang relevan di tabel berikut, lalu baca penuh `.agents/skills/<skill>/SKILL.md` (`<= 800` baris) sebelum bekerja.
2. Baca ulang jika domain tugas berubah.
3. Untuk mencari repo skill video eksternal tanpa membebani konteks prompt, buka [[3. Referensi/katalog-skill-video]] (`zhuyansen/awesome-claude-video-skills`, diperbarui otomatis saat `Update-KarsaSkills.ps1` berjalan).

## 2. Process & Meta Skills (19 Skills)
| Kondisi | Skill |
| :--- | :--- |
| Profil & aturan umum | `using-superpowers`, `user-profile` |
| Uji realitas, audit PRD & MVP | `yama` |
| Desain & rencana | `brainstorming`, `writing-plans` |
| Eksekusi & paralel | `executing-plans`, `subagent-driven-development`, `dispatching-parallel-agents` |
| Branch Git | `using-git-worktrees`, `finishing-a-development-branch` |
| Debug & TDD | `test-driven-development`, `systematic-debugging` |
| Review & verifikasi | `requesting-code-review`, `receiving-code-review`, `verification-before-completion` |
| Meta skill & sesi | `writing-skills`, `diagnosing-superpowers`, `handoff`, `learn` |

## 3. Domain Skills (36 Skills)
| Domain | Skill Terikat | Fokus |
| :--- | :--- | :--- |
| **UI & Design System** | `impeccable`, `frontend-design`, `design-md-catalog`, `shadcn` | Craft UI, katalog 134 brand `DESIGN.md`, komponen shadcn/ui. |
| **Logo & Brand Identity** | `logo-design`, `brand-identity` | Desain logo SVG & sistem identitas merek terukur. |
| **React & Next.js** | `vercel-react-best-practices`, `framer-motion-react` | Optimasi React/Next.js dan animasi SSR-safe. |
| **Anti-Slop & Bahasa** | `unslop` *(wajib UI)*, `antislop`, `antislop-ui`, `antislop-copywriting`, `antislop-human`, `antislop-layoutmobile`, `antislop-code`, `antislop-pixel`, `humanizer`, `stop-slop` | Audit 9-pass UI anti-slop (`heydamir/unslop`), WCAG AA, reproduksi pixel 1:1, bahasa natural & rubrik 50 poin. |
| **Backend & Database** | `supabase`, `supabase-postgres-best-practices` | RLS, migrasi SQL, indeks & tuning Postgres. |
| **Dokumen Formal & Akademik** | `ForDoc`, `naskah-id` | Mesin dokumen formal/akademik native `.docx`/`.pdf` (`ForDoc` `v0.2.0` 6 preset) + penyunting EYD V/KBBI & verifikasi DOI OpenAlex/Crossref (`naskah-id` MIT inti). |
| **Dokumen Office & PDF** | `docx`, `xlsx`, `pdf` | Baca, buat, dan edit dokumen Office & PDF secara terprogram. |
| **Foto & Color Grading** | `malingwarna` | Analisis warna foto referensi -> preset Lightroom `.xmp` & 3D LUT `.cube` offline. |
| **Video & Motion** | `hyperframes`, `hyperframes-cli`, `hyperframes-registry`, `media-use`, `reverse-any-video`, `style-sampling`, `video-shotcraft`, `remotion-best-practices` | Mesin video HTML-to-MP4 (`hyperframes`) dan Remotion/shot cards; katalog 600+ repo video tersimpan ringan di [[3. Referensi/katalog-skill-video]]. |
| **Reverse Engineering** | `craft-anything` | Analisis dan rebuild aplikasi, biner, maupun web berbasis bukti. |
| **Persona & Pendamping** | `sakha` *(opsional)* | Skill pendamping AI bernama mandiri berbasis `SOUL.md` lokal (`Aydrz/sakha` `v0.10`). |
