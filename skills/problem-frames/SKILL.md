---
name: problem-frames
description: "Gate problem_frames — Problem Frames + RBF before Event Storming. Produces document/<feature>/problem_frames.md (domains, machine, shared phenomena, required behavior). DoD via scripts/verify_problem_frames.sh. Trigger for: problem frames, RBF, Jackson frames, requirements context."
license: Proprietary
compatibility: Android DDD flow; first gate before event-storming; phase_verification JSON uses gate id problem_frames.
metadata:
  author: Luke Kao
  version: "1.2"
  pattern: pipeline + generator
  domain: android-ddd
---

# Android DDD Problem Frames (Gate `problem_frames`)

Produces a **Problem Frames** analysis (Michael Jackson-style) with an explicit **Required Behavior Frame (RBF)** section. This gate runs **before** Event Storming so shared phenomena and machine boundaries inform domain events and commands.

## When to Use This Skill

- First structured analysis gate for a new feature (or when the user asks for problem frames / RBF before DDD discovery).
- Output feeds **event-storming** (Event Storming).

**When to load which file**: Use this `SKILL.md` for gate steps and DoD. Copy **[assets/problem-frames-template.md](assets/problem-frames-template.md)** into `document/<feature>/problem_frames.md` and fill every section. If scope is unknown, load [../workflow-orchestrator/references/GREENFIELD-INTAKE.md](../workflow-orchestrator/references/GREENFIELD-INTAKE.md) first and **do not** author RBF until intake is complete.

## How It Works

### Step 1: Context and domains

Identify **problem world domains** (e.g. User, Remote API, Device storage, Clock) and the **machine** (the software under design). Sketch who shares what at each interface.

### Step 2: Shared phenomena

List **shared phenomena** at each interface: observable symbols, events, states, or data that both sides agree on (e.g. "user tapped city name", "HTTP 200 JSON body", "SharedPreferences key last_city_id").

### Step 3: RBF — Required behavior

Document **required behavior of the machine** in terms of shared phenomena: under which conditions the machine must produce which phenomena (WHEN / IF → THEN). Use tables or bullet rules; avoid UI-only stories without phenomena.

**Bulk local I/O (e.g. assets → DB, first-run seed, migration)**: treat as a **shared phenomenon** at the storage boundary — state whether work is **blocking** or **background**, what **loading / progress** the user can observe, **idempotency** on repeat launch, and what happens on **failure** (partial data, empty UI, retry). These rules should later map to **commands / policies** in Event Storming and to **testable** outcomes in **context_spec** (or an explicit **Waiver** if not yet automatable).

### Step 4: Handoff to Event Storming

Note which RBF rules are likely to become **commands**, **domain events**, or **external system** dependencies in Event Storming.

---

## Deliverable

- **File**: `document/<feature>/problem_frames.md` under `document/` (or project convention).
- **Content** (minimum):
  - Machine vs problem domains (or equivalent wording).
  - Shared phenomena / interfaces.
  - Explicit **RBF** or "required behavior" section.

### DoD (automated)

Run **`scripts/verify_problem_frames.sh [feature]`** from project root. Results are written to `document/<feature>/phase_verification.json` under `phases.problem_frames`. Complete only when exit **0** and `phases["problem_frames"].status == "passed"`.

## Scripts

- **`scripts/verify_problem_frames.sh`** — Heuristic checks on `document/<feature>/problem_frames.md`; updates JSON gate `problem_frames`.
  - **Usage**: `verify_problem_frames.sh <feature> [project_root]`

## Enforcement

Gate completion is **only** `verify_problem_frames.sh <feature>` exit **0** and `document/<feature>/phase_verification.json` → `phases["problem_frames"].status == "passed"`.

## Contract (Input / Output / Evidence)

### Input
- Feature slug.
- Initial requirements/context and domain boundaries.

### Output
- `document/<feature>/problem_frames.md` with Problem Frames and explicit RBF.

### Evidence
- `verify_problem_frames.sh <feature>` exits `0`.
- `document/<feature>/phase_verification.json` shows `phases["problem_frames"].status == "passed"`.
