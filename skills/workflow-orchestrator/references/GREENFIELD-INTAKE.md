# Greenfield / unclear scope — intake (Inversion)

Use **before** producing gate-1 artifacts (`document/<feature>/problem_frames.md`) when the feature name, scope, or constraints are missing or contradictory. **Do not** write the Problem Frames deliverable until this intake is satisfied (or the user explicitly waives with Owner / reason in `task.md` Notes).

## Phase 0 — 新專案 vs 需求變更 (required before any gate)

**Orchestrator / agents MUST ask this first** (single choice). **Forbidden:** inferring A or B from folder names (e.g. `document/SRS-1234/`), git branch or status, ticket ids in chat, or “it looks like an existing feature.” If unclear, **ask** — do not guess.

**Exception:** Agents using **android-qa** only (or the user explicitly runs **`verify_qa.sh`** / QA gate alone) are **not** required to complete Phase 0; follow that skill’s DoD.

| 選項 | 文件／資料夾 | 行為 |
|------|----------------|------|
| **A. 新專案** | 新建 **`document/<feature>/`**（或依 repo 慣例之新路徑） | 選定新的 **`[feature]`** slug，建立產物樹；與既有專案代號分離。 |
| **B. 需求變更（同專案）** | **不**新建文件資料夾；**沿用**現有專案之 **`document/<feature>/`** | 僅在既有目錄內**增量**修改；`[feature]` 與原專案一致。**Mandatory gates 1–4 (no skip):** 仍須依序完成並通過 **`verify_problem_frames.sh`** → **`verify_event_storming.sh`** → **`verify_context_spec.sh`** → **`verify_planning.sh`**，在該目錄內**增量**更新對應產物。**Not allowed:** skipping these four gates via ADR, `task.md` Waiver, or “implementation-only” changes without updating artifacts and passing verify. |

English: **New project** → new folder + new slug. **Requirement change on same project** → **do not** add a parallel doc folder; **reuse** the existing project’s document folder and edit in place — and **still** run gates **1–4** incrementally with verify **pass**; no waiver path.

### Phase 0 — QA gate 結案方式（必問，與 A/B 一併釐清）

**Orchestrator / agents MUST ask**（單選，**預設：自動測試**）：

| 選項 | 含義 | 產物／行為 |
|------|------|------------|
| **自動測試（預設）** | Gate `qa` 以 **`qa_config.json` → `qa_closure`: `"automated"`**（**預設**）：**`VERIFY_QA_INSTRUMENTED=1`** 時 **`verify_qa.sh` 一律嘗試** instrumented task（**`connectedDebugAndroidTest`** 等，跑完整 `androidTest`）；或 CI 等價後以清冊 **`COMPOSE_UI_TESTS_PASSED=1`** / **`INSTRUMENTED_SUITE_PASSED=1`** 簽核（見 **android-qa**） | 建立／維護 **`qa_config.json`**（**`qa_closure`**、**`pure_compose`**、**`instrumented_task`**）、依需求補 **Compose `androidTest`**；**不要**在未選「手動」時依賴僅 **`MANUAL_QA_ALL_PASSED=1`**。 |
| **手動測試簽核** | 允許無 instrumented 自動全過，改以清冊 **`MANUAL_QA_ALL_PASSED=1`**（及團隊約定之可稽核證據，見 **android-qa** → **references/QA_MANUAL_SIGNOFF.md**） | 於 **`qa_config.json`** 設 **`"qa_closure": "manual"`**（或等價），並於 **`task.md` → Gate trace** 註記 **QA policy = manual**；仍須 **`test_case_register.md`** 三區段。 |

若使用者未回答，採 **自動測試**（**`qa_closure` automated**）。將選擇摘要寫入 **`task.md`**（或 intake 紀錄）以免後續默默滑入手動簽核路徑。

All other scope questions follow **Phase 1–3** below. Layout details: [PROJECT_DOC_LAYOUT.md](PROJECT_DOC_LAYOUT.md).

## Phase 1 — Identity

- **Feature id / slice name** (e.g. `weather_mvp`): stable token for filenames and `document/<feature>/phase_verification.json`.
- **One-sentence goal**: what user-visible outcome changes?
- **In-scope / out-of-scope**: bullet list; link to existing ADR if re-scoping.

## Phase 2 — Constraints

- **Modules**: `:app` only vs `:core:*` / `:feature:*` (affects Gradle pins later).
- **Non-functionals**: offline, locale, accessibility, performance budget (if any).
- **Conflicts**: existing `context_spec` / storming / matrix that this slice must not break.

## Phase 3 — Evidence

- **Inputs**: links or paths to specs, designs, or tickets the machine should honor.
- **Open questions**: list; resolve or mark **explicit deferral** before Event Storming if they change boundaries.

## Gate link

After intake: proceed to **problem-frames** and create `document/<feature>/problem_frames.md`. If intake cannot complete, stop and ask the user — do not fabricate RBF.
