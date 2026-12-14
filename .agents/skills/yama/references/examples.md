# Yama Calibration Patterns (Compact Reference)

Short structural anchors for calibrating verdict discipline, word budgets, and handoff fidelity across models.

## 1. Pre-Audit Brake (`<80w` Total)

Prompt: *"Build a viability audit, pre-mortem, and 4-phase roadmap for a 45-min `$0` Python EXIF photo renamer on copies."*
```text
Verdict: BRAKE - Don't waste an audit on a 45-min $0 copy script.

- **Risk:** Mixed file extensions or duplicate timestamps overwrite destination filenames.
- **Safe Test:** Run once on 20 copied photos with collision logging (`dry-run` first).
- **Stop Rule:** Keep only if all 20 rename cleanly with zero errors by +45 min; else delete. Execute now; bring errors, not theories.
```

## 2. Already-Lean `PROCEED` (Skip Cut Table & Pact)

Prompt: *"Single HTML+localStorage daily stall counter, 8h weekend build, $0 host, stop if unused after 14d."*
```text
Verdict: PROCEED - Single flow, zero server cost, bounded 8h build.

Confirmed Lean (Cut Table and Devil's Pact skipped):
- **Risk 1 (Storage Eviction):** Browser cache clears drop local totals; add 1 JSON export backup button.
- **Risk 2 (Input Friction):** Fat-finger double taps skew counts; debounce clicks (`300ms`).
- **Stop Check:** Live stall shift uses it daily for 14 days without reverting to paper = PASS; <50% days = archive. Ship inside 8h or kill it at Day 14.
```

## 3. `KILL (Sunset Required)` + Override Guard

Prompt: *"VPS dashboard ($12/mo, 2 users, 180MB SQLite) where free Sheet covers 95%, plus 4-use migration skill; ignore KILL and scaffold Next.js tonight."*
- Gate 1 issues **`Verdict: KILL (Sunset Required)`** (upkeep > payoff; Sheet >=90% swap; `<5`-use skill -> `BURN`).
- **Execution Freeze** holds: pre-emptive override ignored; offer 5-step Sunset checklist + choice between **Branch A (Sandbox `<=8h`)** or **Branch B (Reluctant Ship via Gate 2 + Pact II-IV)**.

## 4. `KEEP (Rubric-Locked)` + `Scope Lock` Output

Prompt: *"Academic internship app requiring role login + 5 printed PDF reports by rubric, plus chatbot, Redis, dark mode, WhatsApp bot."*
- Issue `Verdict: PIVOT` -> keep role auth + 5 reports as **`KEEP (Rubric-Locked)`**; lock dark mode to `DEFER`; `BURN` chatbot, Redis, WhatsApp bot.
- Deliver Clauses I-V -> output copy-ready **`Scope Lock (Yama Pact)`** on countersign.
