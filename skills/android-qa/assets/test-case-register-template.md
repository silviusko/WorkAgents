# Test case register — `<feature>`

> Filename: `document/<feature>/test_case_register.md`

## Overview

| Field | 說明 |
|-------|------|
| **ID** | 清冊編號（可對應 BDD / SC） |
| **Scenario** | 可驗證情境描述 |
| **Type** | `business rule` / `edge case` / `critical path` |
| **Mapped test** | 單元 / instrumented / Compose 測試錨點（類別或 `#method`） |
| **Status** | `pending` / `passed` / `waived` |

---

## Business rules

| ID | Scenario | Type | Mapped test | Status | Notes |
|----|----------|------|-------------|--------|-------|
| BR-001 | … | business rule | … | pending | … |

---

## Edge cases

| ID | Scenario | Type | Mapped test | Status | Notes |
|----|----------|------|-------------|--------|-------|
| EC-001 | … | edge case | … | pending | … |

---

## Critical path

| ID | Scenario | Type | Mapped test | Status | Notes |
|----|----------|------|-------------|--------|-------|
| CP-001 | … | critical path | … | pending | … |

**Critical path ↔ BDD ↔ instrumented：** 至少一列 **Critical path** 應使用與 **`context_spec` / verification_matrix** 一致的 **BDD ID**（例如 **SC-…**），且 **Mapped test** 指向 **`androidTest`** 內之 **instrumented** 錨點（**`FooScreenTest#when_then`** 或類別名）。**verification_matrix.md** 中對應 **Scenario** 列應為 **Type = Auto**，**Test** 欄與本表 **Mapped test** 指向同一主測試類／方法（見 **traceability-matrix**）。

---

## Compose UI tests + instrumented（純 Compose 專案必填對應）

- **Compose UI 測試**：**`androidTest`** 內使用 **`createComposeRule`** 等之原始碼。
- **Instrumented**：**`qa_closure` automated** 時 **`verify_qa.sh`** 在 **`VERIFY_QA_INSTRUMENTED=1`** 下**一律嘗試** **`connectedDebugAndroidTest`**（或 **`qa_config.instrumented_task`**），跑完整 **`androidTest`**（含 Compose 與非 Compose）。

若 **`document/<feature>/qa_config.json`** 中 **`pure_compose`: true**，此區應列出與上表 **Critical path #1** 對應之 Compose 案例。

| Register ID | Compose test class#method | Status |
|---------------|---------------------------|--------|
| … | … | pending |

---

## QA sign-off（結案條件擇一）

### 無 Compose UI 測試（人工依清冊執行）

測試人員完成清冊並確認 **all passed** 後，將下行改為 **`MANUAL_QA_ALL_PASSED=1`**：

`MANUAL_QA_ALL_PASSED=0`

### 有 Compose UI 測試，且改由 CI／他處已跑完 instrumented（本機略過 Gradle）

將下行改為 **`COMPOSE_UI_TESTS_PASSED=1`**（並設定 **`VERIFY_QA_INSTRUMENTED=0`** 執行腳本）：

`COMPOSE_UI_TESTS_PASSED=0`

### 無 Compose、僅 Espresso／Activity 等 instrumented，且改由 CI 已跑完

將下行改為 **`INSTRUMENTED_SUITE_PASSED=1`**（並設定 **`VERIFY_QA_INSTRUMENTED=0`**）：

`INSTRUMENTED_SUITE_PASSED=0`

---

**Reviewer / Tester**:

**Date** (UTC):
