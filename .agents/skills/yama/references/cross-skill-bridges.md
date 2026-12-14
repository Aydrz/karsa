# Cross-Skill Bridges & Workflow Precedence

Load this file when coordinating `yama` with downstream planning, PRD drafting, academic rubric constraints, or skill authoring skills.

## 1. Upstream & Downstream Precedence Chain

Run skills in strict order so architecture cuts survive into implementation:
1. **`yama` (Validation & Exorcism Gate):** Runs **first** on new pitches, bloated in-flight projects, build-vs-buy dilemmas, or pre-PRD / pre-skill requests before exploring full feature designs.
2. **`brainstorming` / Design Phase:** Receives the countersigned `Scope Lock (Yama Pact)` as immutable constraints (`BURN` stays out of design proposals; `DEFER` stays locked).
3. **`writing-plans` / PRD Drafting:** Embed `Scope Lock (Yama Pact)` verbatim into `## Global Constraints` (or the PRD `Scope & Out-of-Scope` section) before writing tasks or scaffolding code.
4. **Build & QA:** Follow `test-driven-development` and `verification-before-completion` against the active `KEEP` flows and Clause IV stop rules.

## 2. Interface With Sibling Skills

| Sibling Skill | Relationship to `yama` | Concrete Contract |
| :--- | :--- | :--- |
| **`writing-skills`** | Authoring sibling when a new skill survives Gate 2 (`>=5` uses or real agent failure) | `yama` guards necessity, `<500w` budget, and reuse checks; `writing-skills` executes **RED -> GREEN -> REFACTOR** subagent testing and SDO frontmatter checks. |
| **Academic / Rubric PRD Skills (e.g. `nalar-ti`, `ForDoc`)** | Upstream scope filter before PRD & report generation | Binding rubric items (e.g. mandatory role auth or `>=5` printed/PDF reports) enter Cut Table as **`KEEP (Rubric-Locked)`**; optional AI/multi-service bloat still moves to `DEFER`/`BURN`. Forward final verified `.docx`/`.pdf` generation to document skills after milestone QA. |
| **Governance Review Workflows (e.g. `egm-brainstorm`)** | Light-vs-heavy scope separation | Use `yama` alone for rapid solo/MVP viability cuts (`<1` turn, zero workspace edits); hand over to multi-persona governance reviews only when a large multi-module codebase already exists and passes Gate 1. |

## 3. Renegotiation Rules at Clause V

Users may challenge **at most one** Clause II/III cut before countersigning:
- Admitting a `BURN` item requires proving a concrete `v1` functional blocker (not *"might need later"*).
- Even after renegotiation, non-rubric flows remain capped at `<=3`; adding one flow requires cutting or merging another unless tagged `KEEP (Rubric-Locked)`.
