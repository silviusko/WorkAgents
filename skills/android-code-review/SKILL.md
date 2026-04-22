---
name: android-code-review
description: "Gate code_review — ANR/crash prevention + Clean Architecture review after presentation, before qa and verification (orchestrator gates 9–10). DoD via verify_code_review.sh. Trigger for: code review, clean architecture review, ANR, DDD gate."
license: Proprietary
compatibility: Android DDD; runs after presentation; before qa / verification (orchestrator gates 9–10).
metadata:
  author: Luke Kao
  version: "1.5"
  pattern: pipeline + reviewer
  domain: android-ddd
---

# Android DDD Code Review (Gate `code_review`)

**Human-led review** with a **machine-checkable artifact**: `document/<feature>/code_review.md`. Run **`scripts/verify_code_review.sh [feature]`** after **`presentation`** passes and **before** **`qa`** / **`verification`** (see **workflow-orchestrator** gate order).

**Orchestrator gate map:** This skill is **gate 8** — id **`code_review`**. **Gates 9–10** are **`qa`** then **`verification`** (the next steps after this gate). Saying “before gates 9–10” means **before** those two gates, not that this gate is numbered 9 or 10.

## Two tiers: gate (machine) vs release / merge (human)

**Tier 1 — Gate `code_review` (this skill + `verify_code_review.sh`):** Artifact **structure**, ANR/crash + Clean Architecture sections (template **checklists** and/or **tables**), **machine-checkable** DoD. Purpose: **consistent gate** and **cheap CI** — **structure + presence** of review, not full production PR depth.

**Tier 2 — Release / merge (not a `verify_*` minimum):** Before merge to production or high-risk surfaces, reviewers use **judgment** (see template **Tier 2 — Release / merge**). Typical topics: **real-time / WebSocket** (reconnect, teardown, ordering), **security / privacy** (TLS, secrets, PII in logs), **observability** (how errors surface to users/ops), **optional** Compose performance / a11y / i18n for UI-heavy PRs. Many items are **not** automatable.

**Anti-bloat:** Tier 2 is **checklist + judgment**. Do **not** increase **`code_review.md`** minimum size, heading count, or **`verify_code_review.sh`** criteria to “encode” Tier 2 — that would bloat the gate.

**Traceability:** Which **BDD / business rules** have **automated tests** is owned by **gate `verification`** — **`verification_matrix.md`**, **traceability-matrix**, **`test_case_register.md`** — not by expanding Tier 1 tables to prove coverage %.

### What CI does *not* check (Tier 1)

**`verify_code_review.sh` exit 0** means **structure and configured checks passed**, not that every checkbox was thoughtfully completed. It does **not** prove: substantive review depth, that all `- [ ]` items were considered, that table cells are non-placeholder, or that **`VERIFY_CODE_REVIEW_MIN_CHARS`** (default **200**) is anything beyond a **minimum artifact size** — teams still rely on **human discipline** and Tier 2 for merge risk.

### 🛡️ Layer Leakage Policy (Agent Mandatory)

Before setting `CODEREVIEW_PASS=1`, agents **MUST** explicitly verify:
1. **No Data/Remote imports in Presentation**: ViewModels and UI must not import DTOs or implementation classes (e.g. `*.data.*`, `*.remote.*`).
2. **No JSON/Parsing in Presentation**: ViewModels must not use `Gson`, `Moshi`, or handle raw JSON strings.
3. **No Repository Impl Typecasts**: ViewModels must not cast interfaces to implementations.

Evidence of these checks should be included in the **Clean Architecture Tier 1 Evidence** table.

### Tier 1 heading patterns (`verify_code_review.sh`)

The script looks for **top-level** `##` headings (first word of the line after `##`):

1. **ANR / crash block:** The `##` line must match **one** of: **`ANR`**, **`Null Safety`**, **`Crash`**, **`NPE`** (case-insensitive), e.g. **`## ANR / Crash 預防`**.
2. **Clean Architecture block:** The `##` line must contain **`Clean`** + **`Architecture`**, e.g. **`## Clean Architecture`**.

Do **not** rename these sections to unrelated titles without updating the artifact — the gate will fail **`sections_anr_crash_and_clean_arch`**. Tier 2 **`##`** sections (e.g. **Hard rules**, **Tier 2 — Release / merge**) are ignored by the default checks.

## When to Use This Skill

- After **Domain / Data / Presentation** layers are implemented and **`verify_presentation.sh`** has passed.
- When the user asks for **Clean Architecture** compliance review, **ANR / crash** risk review, or an explicit **code review** gate in the DDD pipeline.

**When to load which file**: Use this `SKILL.md` for gate policy. Copy **[assets/code-review-checklist-template.md](assets/code-review-checklist-template.md)** into the repo as `document/<feature>/code_review.md` and fill checklists. Load **[references/ANR_CRASH_REVIEW.md](references/ANR_CRASH_REVIEW.md)** for the ANR/crash review prompt list.

## How It Works

**Tier 1 (required for gate 8):**

1. **Review** implementation against:
   - **ANR / Crash 預防**: Null safety, lifecycle, threading/coroutines, concurrency, collections, UI rendering, memory, network, exceptions, startup init（見 **references/ANR_CRASH_REVIEW.md** 與模板）。
   - **Clean Architecture**: 依 **1–13** 主題審查（Dependency Rule → Domain → UseCase → Port → Data → Presentation → Data Flow → Model → Query/Command → State → Testability → Replaceability → Anti-pattern；含 **檢查** 與 **常見錯誤** 對照；完整內容見 **assets/code-review-checklist-template.md**）。
2. **Record** findings in `document/<feature>/code_review.md` (from template). **Default:** use the template **checkbox** lists under each Tier 1 heading. **Optional:** summarize in **Markdown tables** (columns **檢查項目** | **實際概況** | **是否完成**). **If** **`VERIFY_CODE_REVIEW_CHECKLIST=1`**, each Tier 1 section **must** contain at least one **pipe table** row (`| … | … |`) — the template includes minimal **summary** tables for that mode.
   - **Evidence-first (required by policy):** For each Tier 1 section, add at least **2 evidence entries** in the template's **Tier 1 Evidence** table with:
     - **code location** (`file / symbol`)
     - **observation** (what was checked)
     - **conclusion** (`OK` or `Risk`)
     - **action owner** when `Risk`
   - This keeps gate artifacts auditable without changing `verify_code_review.sh` machine criteria.
3. **Sign-off**: When review is complete, set **`CODEREVIEW_PASS=1`** on its **own line** anywhere in the file (required when **`VERIFY_CODE_REVIEW_STRICT=1`** — the script matches this line, not prose). Align **`Status`** in the Sign-off block with **`PASS`** when the review is complete; **`CODEREVIEW_PASS=1`** is the **machine** source of truth for strict CI.

**Tier 2 (optional for merge / release):** Use the template section **Tier 2 — Release / merge** when the change touches real-time channels, security-sensitive surfaces, or needs production PR depth. **Does not** change **`verify_code_review.sh`** exit criteria.

### DoD (automated)

**`verify_code_review.sh`** (see script **`--help`**):

- Requires **`phases.presentation.status == passed`** in `document/<feature>/phase_verification.json`.
- Requires **`document/<feature>/code_review.md`** with minimum structure (headings for **ANR / Crash** + **Clean Architecture** sections).
- **Optional strict mode**: **`VERIFY_CODE_REVIEW_STRICT=1`** requires **`CODEREVIEW_PASS=1`** in the artifact.
- **Optional checklist mode**: **`VERIFY_CODE_REVIEW_CHECKLIST=1`** requires a **pipe table** (`| … | … |`) in **each** of the ANR/crash and Clean Architecture **##** sections (machine-checked).

Tier 2 content in **`code_review.md`**, if present, is **not** part of these checks unless the project adds **custom** CI (not default).

On **failure** (exit **non-zero**), the script prints **which checks failed** to **stderr** (human/agent triage); **`phase_verification.json`** still records the same check list.

## Scripts

- **`scripts/verify_code_review.sh`** — Dependency on `presentation`; validates artifact; updates `document/<feature>/phase_verification.json` (gate `code_review`); stderr summary when failing.

## Integration with verification

- **`verify_verification.sh`** can require **`code_review`** first when **`VERIFY_VERIFICATION_REQUIRES_CODE_REVIEW=1`** (see **coverage-verification**). Default **off** so existing repos without the gate keep passing until they opt in.
- **Matrix / BDD ↔ tests:** Use **`document/<feature>/verification_matrix.md`** and **traceability-matrix** to show **which scenarios have Auto tests** (or **Waiver**). Gate 8 proves **review happened** (Tier 1); traceability proves **test intent** for scenarios.

## Enforcement

Advance **only** when **`verify_code_review.sh`** exits **0** and **`phases.code_review.status == "passed"`** in `document/<feature>/phase_verification.json`.

## Contract (Input / Output / Evidence)

### Input
- Feature slug.
- Presentation-passed implementation and review scope.

### Output
- `document/<feature>/code_review.md` with Tier 1 required sections and sign-off data per mode.

### Evidence
- `verify_code_review.sh <feature>` exits `0`.
- `document/<feature>/phase_verification.json` shows `phases["code_review"].status == "passed"`.
