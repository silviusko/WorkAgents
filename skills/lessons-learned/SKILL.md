---
name: lessons-learned
description: "Optional: append lessons_learned.md entries when the team wants a dated journal. Template: Date, Phase, Symptom, Root cause, Actionable rule. Trigger for: lesson learned, lessons learned, error to wisdom."
license: Proprietary
compatibility: Android DDD; pairs with coverage-verification.
metadata:
  author: Luke Kao
  version: "1.5"
  pattern: generator
  domain: android-ddd
---

# Android DDD Lessons Learned

Ensures that process learnings can be recorded in a single artifact when the team wants a journal. Also use after Phase 11 when a repeated defect class or process gap was found.

## When to Use This Skill

- After Phase 11 when a **repeated defect class** or **process gap** was found.
- When the user asks to **record a lesson**, **error to wisdom**, or a **team rule** from DDD work.

**When to load which file**: Use this `SKILL.md` for rules and handoff. Copy **[assets/lesson-entry-template.md](assets/lesson-entry-template.md)** when appending to **`lessons_learned.md`** (legacy **`LESSONS_LEARNED.md`** still accepted by **`scripts/verify_lessons_learned.sh`**) so every entry includes Phase, Symptom, Root cause, and Actionable rule.

## How It Works

### File location

- Prefer: **`$VERIFY_DIR/lessons_learned.md`** (e.g. `document/<feature>/lessons_learned.md` when **`VERIFY_DIR`** points at the feature folder). **`scripts/verify_lessons_learned.sh`** resolves: `lessons_learned.md` → `LESSONS_LEARNED.md` → repo root fallbacks (same order under **`VERIFY_DIR`** then **`PROJECT_ROOT`**).

### Entry template (every entry MUST include)

Use **[assets/lesson-entry-template.md](assets/lesson-entry-template.md)** — same table fields as below (do not omit).

Optional: **Evidence** (link to PR, test class, verification_matrix row, or **`phase_verification.json`** / **`document/<feature>/phase_verification.json`** gate id per repo).

### Rules

- Append **at least one** new section per retrospective or per agreed "close the loop" moment; do not only summarize in chat.
- The **actionable rule** must be **testable** (e.g. "Data layer must have *RepositoryImplTest covering business rules, edge cases, and critical path; task.md Notes cite **GREEN verified** or **Waiver:** per **feature-planning**").
- If the same rule already exists, **merge** into one stronger rule and add a date note instead of duplicating.

### Handoff

- Reference **`lessons_learned.md`** from project **walkthrough.md** (machine-readable section) when process rules change.

### Upstream skills (cross-cutting rules)

When a closure review produces rules that **agents will hit on every feature** (e.g. Kover **scheme A**, **`SavedStateHandle`** for ephemeral UI state, RED test quality), update the relevant **android-ddd-*** skills **in the same batch** as any **lessons_learned** entry (if you write one) — typically **coverage-verification**, **android-layer-implementation**, **workflow-orchestrator**, **feature-planning**, and **android-data-testing** — so orchestrator-driven runs do not rediscover the same gaps from chat-only advice alone.

## Enforcement

Each `## YYYY-MM-DD` section body must contain the literals `**Phase**`, `**Symptom**`, `**Root cause**`, and `**Actionable rule**` (see template). **scripts/verify_lessons_learned.sh** (invoked by **`verify_verification.sh`**): if **lessons_learned** file is missing, pass; if present, the script validates every dated section.

## Contract (Input / Output / Evidence)

### Input
- A retrospective outcome or repeated process issue with a validated rule.

### Output
- A new or merged dated entry in `document/<feature>/lessons_learned.md` (or project convention).

### Evidence
- Entry contains required fields (`Phase`, `Symptom`, `Root cause`, `Actionable rule`).
- If file exists in verification flow, `verify_lessons_learned.sh` passes.
