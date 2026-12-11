# AI Onboarding Interview Prompt (Copy and Paste in Your First Session)

Open your Vault folder in your AI assistant (**Antigravity / Claude Code / Cursor / Windsurf**), then copy and send this prompt:

```text
Hi! I just installed this Karsa starter kit and want to initialize my personal Vault from scratch.
Read `01 - AI START HERE.md` and `AGENTS.md` first, then run one structured onboarding interview (maximum 8 concise questions in a single batch) to collect:
1. Full name, preferred nickname, city/timezone.
2. Preferred AI assistant name and communication style (casual/formal/concise/interactive).
3. Primary roles and background (university/major, job, freelance work, or side businesses).
4. Tech stack, programming languages, and creative tools I use regularly.
5. Active projects and their local folder paths (if any).
6. Special formal/academic document formatting rules (if different from the ForDoc preset: A4, 4-4-3-3 cm margins, Times New Roman 12 pt, double spaced).
7. Preferred UI design tastes (accent palette, fonts, dark/light default).
8. Primary Vault folder path and optional cloud mirror path for Dual-Sync.

Once I reply, populate my details cleanly into:
- `01 - AI START HERE.md`
- `.agents/global-rules/karsa-core.md`
- `.agents/skills/user-profile/SKILL.md` (and mirror to `%USERPROFILE%\.gemini\config\skills\user-profile\SKILL.md`)
- `4. Memori/01-inti-karsa.md`, `03-jati-diri.md`, `04-gaya-kerja.md`, `05-karya-proyek.md`, `06-konteks-kini.md`
- `1. Proyek/README.md` and my initial project folders
Then run `Tidy-Karsa.ps1`, `Install-KarsaSkills.ps1`, `Audit-Karsa.ps1`, and `Test-Karsa.ps1` until all checks finish with `Exit Code 0`.
```
