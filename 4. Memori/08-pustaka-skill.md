---
title: "Skill Registry - Karsa Skill Routing Directory"
type: system
status: aktif
area: sistem
created: 2026-12-10
updated: 2026-12-26
tags: [jenis/system, topik/skill-routing, topik/ai]
aliases: [skill registry, skill matrix]
source_of_truth: true
review_cycle: monthly
---

# Skill Registry - Karsa (57 Verified Active Skills After Bootstrap)

Direktori routing untuk **57 active skills terverifikasi (`0` `[SKIP]`)**: **`7`** skill lokal & jembatan wajib bawaan di `.agents/skills/` (`ForDoc`, `codegraph`, `context-mode`, `user-profile`, `malingwarna`, `learn`, `yama`) + **`50`** skill upstream terverifikasi yang dipasang via `5. Sistem/3. Otomasi/Bootstrap-Skills.ps1` dari **`21`** repo GitHub, termasuk `3` catatan referensi auto-update via `sync_reference`: [[3. Referensi/katalog-skill-video]], [[3. Referensi/codegraph]], dan [[3. Referensi/context-mode]]. Lihat kredit & lisensi lengkap di [[CREDITS-AND-LICENSES]].

## 1. Alur Pemakaian Skill & Skill Wajib Auto-Pakai
1. Cocokkan tugas ke skill yang relevan di tabel berikut, lalu baca penuh `.agents/skills/<skill>/SKILL.md` (`<= 800` baris) sebelum bekerja.
2. Baca ulang jika domain tugas berubah.
3. **Skill Wajib Auto-Pakai:**
   - **`codegraph`** (`colbymchenry/codegraph`, MIT): auto-pakai sebelum grep/read berulang pada codebase (pemasangan CLI & MCP opsional via `Bootstrap-Skills.ps1 -FullSetup`; referensi auto-update di [[3. Referensi/codegraph]]).
   - **`context-mode`** (`mksglu/context-mode`, Elastic License 2.0 / ELv2): auto-pakai untuk keluaran command/log/web `>= 5 KB` (paket lokal OSS bila Node `>= 24.15.0`, fallback filter lokal bila Node `< 24.15.0`; dilarang `npx @context-mode/cli`; referensi auto-update di [[3. Referensi/context-mode]]).
   - **`caveman-commit`, `caveman-review`, `caveman-compress`, `caveman`** (`juliusbrussee/caveman`, Apache-2.0): auto-pakai untuk commit, review diff, kompresi memori `.md`, dan sesi hemat token (kode, makalah, PRD, dan dokumen resmi tetap 100% formal).
4. Untuk mencari repo skill video eksternal tanpa membebani konteks prompt, buka [[3. Referensi/katalog-skill-video]] (`zhuyansen/awesome-claude-video-skills`, diperbarui otomatis saat `Update-KarsaSkills.ps1` berjalan).

## 2. Process & Meta Skills (18 Skills)
| Kondisi | Skill |
| :--- | :--- |
| Profil & aturan umum | `using-superpowers`, `user-profile` |
| Uji realitas, audit PRD & MVP | `yama` |
| Desain & rencana | `brainstorming`, `writing-plans` |
| Eksekusi & paralel | `executing-plans`, `subagent-driven-development`, `dispatching-parallel-agents` |
| Branch Git | `using-git-worktrees`, `finishing-a-development-branch` |
| Debug & TDD | `test-driven-development`, `systematic-debugging` |
| Review & verifikasi | `requesting-code-review`, `receiving-code-review`, `verification-before-completion` |
| Meta skill & pembelajaran | `writing-skills`, `diagnosing-superpowers`, `learn` |

## 3. Domain & Mandatory Efficiency Skills (39 Skills)
| Domain | Skill Terikat | Fokus & Kredit Upstream |
| :--- | :--- | :--- |
| **Efisiensi Konteks, Code Graph & Token *(Wajib Auto-Pakai)*** | `codegraph`, `context-mode`, `caveman`, `caveman-compress`, `caveman-commit`, `caveman-review` | Graf kode semantik AST (`colbymchenry/codegraph`, MIT -> [[3. Referensi/codegraph]]), sandbox SQLite FTS5 penghemat konteks ~98% (`mksglu/context-mode`, ELv2 -> [[3. Referensi/context-mode]]), serta 4 skill efisiensi token (`juliusbrussee/caveman`, Apache-2.0). |
| **UI & Design System** | `impeccable`, `frontend-design`, `shadcn` | Craft UI, kualitas visual, dan komponen shadcn/ui. |
| **Logo & Brand Identity** | `logo-design`, `brand-identity` | Desain logo SVG & sistem identitas merek terukur. |
| **React & Next.js** | `vercel-react-best-practices` | Optimasi performa React dan Next.js. |
| **Anti-Slop & Bahasa** | `unslop` *(wajib UI)*, `antislop`, `antislop-ui`, `antislop-copywriting`, `antislop-human`, `antislop-layoutmobile`, `antislop-code`, `antislop-pixel`, `humanizer`, `stop-slop` | Audit 9-pass UI anti-slop (`heydamir/unslop`), WCAG AA, reproduksi pixel 1:1, bahasa natural & rubrik 50 poin. |
| **Backend & Database** | `supabase`, `supabase-postgres-best-practices` | RLS, migrasi SQL, indeks & tuning Postgres. |
| **Dokumen Formal & Akademik** | `ForDoc`, `naskah-id` | Mesin dokumen formal/akademik native `.docx`/`.pdf` (`ForDoc` `v0.2.0` 6 preset) + penyunting EYD V/KBBI & verifikasi DOI OpenAlex/Crossref (`naskah-id` MIT inti). |
| **Dokumen Office & PDF** | `docx`, `xlsx`, `pdf` | Baca, buat, dan edit dokumen Office & PDF secara terprogram. |
| **Foto & Color Grading** | `malingwarna` | Analisis warna foto referensi -> preset Lightroom `.xmp` & 3D LUT `.cube` offline. |
| **Video & Motion** | `hyperframes`, `hyperframes-cli`, `hyperframes-registry`, `media-use`, `reverse-any-video`, `style-sampling`, `video-shotcraft`, `remotion-best-practices` | Mesin video HTML-to-MP4 (`hyperframes`) dan Remotion/shot cards; katalog 600+ repo video tersimpan ringan di [[3. Referensi/katalog-skill-video]]. |
| **Persona & Pendamping** | `sakha` *(opsional)* | Skill pendamping AI bernama mandiri berbasis `SOUL.md` lokal (`Aydrz/sakha` `v0.10`). |
