# Code review — `<feature>`

> Replace `<feature>` in filename: `document/<feature>/code_review.md`

**Tier 1 (below — ANR/Crash + Clean Architecture):** Required for **`verify_code_review.sh`**. **Tier 2 (end of file):** Optional **release / merge** depth — **not** a machine minimum for gate 8; see **android-code-review** `SKILL.md` → **Two tiers**.

## ANR / Crash 預防

請對照 **android-code-review** → **references/ANR_CRASH_REVIEW.md**，於實作中掃描下列項目並勾選／補 **Notes**。

**Pipe table（`VERIFY_CODE_REVIEW_CHECKLIST=1` 時必填至少一列；預設可略過並只用勾選）:**

| 檢查項目 | 實際概況 | 是否完成 |
|----------|----------|----------|
| 對照下列 A–J 勾選之摘要 | … | ☐ |

### A. Null Safety（避免 NPE）

- [ ] 是否使用 `!!`？可以避免嗎？
- [ ] nullable 是否有處理（`?.` / `?:`）？
- [ ] API response 是否有 null 檢查？
- [ ] ViewBinding / findView 是否可能為 null？

### B. Lifecycle 安全

- [ ] Fragment 是否在 safe state 操作 UI？（避免 `requireContext()` 在未 attach）
- [ ] 是否使用 lifecycle-aware API？（`viewLifecycleOwner.lifecycleScope`）
- [ ] async callback 是否考慮畫面已關閉？
- [ ] Flow / LiveData 是否正確 observe？
- [ ] transient state 是否有保存/還原策略？（`onSaveInstanceState` / `onRestoreInstanceState` 或等價做法）
- [ ] 需要釋放的資源是否在離開生命週期時釋放？（例如 `onPause` / `onStop` 釋放 camera / recorder / listener）

### C. Thread / Coroutine（ANR 重點）

- [ ] 是否有任何 IO 在 main thread？（DB / file / network）
- [ ] heavy computation 是否在 background？
- [ ] coroutine dispatcher 是否正確？（`Dispatchers.IO` / `Default`）
- [ ] 是否有 blocking call？（`Thread.sleep`、`runBlocking` ⚠️）

### D. Concurrency / Lock

- [ ] 是否有使用 synchronized / lock？
- [ ] 是否可能造成 main thread wait？
- [ ] 是否有 shared mutable state？

### E. Collection 安全

- [ ] 是否有 index 越界風險？
- [ ] loop 中是否修改 collection？
- [ ] list 是否可能為 empty/null？

### F. UI / Rendering（ANR）

- [ ] RecyclerView bind 是否過重？
- [ ] 是否在 onBind 做 DB query / heavy calculation？（應避免）
- [ ] layout 是否過深（nested view）？

### G. Memory（OOM 預防）

- [ ] 是否直接載入大圖？
- [ ] 是否使用 image library（Glide / Coil）？
- [ ] 是否持有 context reference（可能 leak）？

### H. Network / I/O

- [ ] network 是否在 background thread？
- [ ] 是否有 timeout / retry 機制？
- [ ] response parsing 是否在主執行緒？

### I. Exception Handling

- [ ] 是否有 try-catch 適當包住？
- [ ] 是否吞掉 exception（log 但不處理）？
- [ ] 是否有記錄錯誤（例如 Crashlytics / logger）？

### J. Initialization（啟動 ANR）

- [ ] Application / Activity onCreate 是否過重？
- [ ] 是否初始化太多 SDK？
- [ ] 是否可 lazy load？

- **Notes / findings**:
  - …

### Tier 1 Evidence（可稽核證據，建議每段至少 2 筆）

> 目的：避免只有勾選沒有證據。每筆至少填「位置 + 判斷 + 風險」。

| 檢查主題 | 程式位置（file / symbol） | 實際觀察 | 結論（OK / Risk） | Action / Owner |
|----------|----------------------------|----------|-------------------|----------------|
| Thread / IO | `...` | `...` | OK / Risk | `...` |
| Lifecycle / Resource | `...` | `...` | OK / Risk | `...` |

---

## Clean Architecture

以下 1–13 為 CA 審查主體；**檢查** 為勾選項，**常見錯誤** 為 anti-pattern 對照。

**Pipe table（`VERIFY_CODE_REVIEW_CHECKLIST=1` 時必填至少一列；預設可略過並只用勾選）:**

| 檢查項目 | 實際概況 | 是否完成 |
|----------|----------|----------|
| 對照下列 1–13 之摘要 | … | ☐ |

### 🧱 1. Dependency Rule（最優先）

#### 檢查

- [ ] 是否所有依賴方向都是「外 → 內」
- [ ] Domain 不依賴任何外層（UI / DB / Framework）
- [ ] UseCase 不依賴 framework（如 Android / Spring / Express）

#### 常見錯誤

❌

```kotlin
class UseCase(
    private val context: Context
)
```

❌

```kotlin
class DomainModel(
    val json: JSONObject
)
```

---

### 🧠 2. Domain Layer（核心）

#### 檢查

- [ ] 是否存在清晰的 Domain model
- [ ] 是否沒有 framework / DB / API 型別
- [ ] 是否沒有 UI concept（如 ViewState / UiFilter）
- [ ] Business rule 是否集中在 Domain / UseCase

#### 常見錯誤

❌

```kotlin
data class User(
    val isSelected: Boolean
)
```

👉 UI state 滲入 Domain

---

### ⚙️ 3. UseCase（Application / Interactor）

#### 檢查

- [ ] 每個 UseCase 是否只做「一件 business 行為」
- [ ] 是否不包含 UI / framework 邏輯
- [ ] 是否不直接操作 DB / API（透過 interface）

#### 常見錯誤

❌

```kotlin
fun execute() {
    api.call()   // ❌
}
```

---

### 🔌 4. Port / Interface（關鍵）

#### 檢查

- [ ] Domain 是否只透過 interface 與外界互動
- [ ] interface 是否定義在 inner layer
- [ ] interface 是否只使用 Domain model

#### 常見錯誤

❌

```kotlin
interface Repo {
    fun get(): ProductDto
}
```

👉 DTO leak

---

### 🗄️ 5. Data Layer（Infrastructure）

#### 檢查

- [ ] 是否只負責「資料取得 + mapping」
- [ ] 是否沒有 business logic
- [ ] 是否沒有 UI state
- [ ] 是否正確做 DTO → Domain mapping

#### 常見錯誤

❌

```kotlin
if (user.isPremium) { ... }  // business logic
```

---

### 🧩 6. Presentation Layer（UI / ViewModel）

#### 檢查

- [ ] UI 是否只負責 render
- [ ] UI 是否不包含 business logic
- [ ] ViewModel 是否只負責 state management
- [ ] 是否沒有直接呼叫 data layer

#### 常見錯誤

❌

```kotlin
Composable {
    val data = api.get() // ❌
}
```

---

### 🔄 7. Data Flow（非常重要）

#### 檢查

- [ ] 是否為單向資料流（Unidirectional Flow）

```text
UI → ViewModel → UseCase → Repository → Data
```

- [ ] 是否沒有 bypass（跳層）

#### 常見錯誤

❌

```text
UI → Repository
```

❌

```text
ViewModel → API
```

---

### 📦 8. Model 分層（超容易出錯）

#### 檢查

- [ ] Domain model / DTO / UI model 是否分離
- [ ] 是否沒有 DTO leak 到 UI 或 Domain

#### 常見錯誤

❌

```kotlin
ViewModel 使用 ProductDto
```

---

### 🔍 9. Query / Command 設計

（適用於有查詢條件的系統）

#### 檢查

- [ ] 是否使用 Query Object（而非多參數）
- [ ] Query 是否在 Domain
- [ ] Query 是否不包含 UI / API 細節

#### 常見錯誤

❌

```kotlin
fun search(
    keyword: String,
    page: Int,
    sort: String
)
```

---

### 🔁 10. State 管理

#### 檢查

- [ ] UI state 是否集中（single source of truth）
- [ ] 是否沒有 duplicated state
- [ ] 是否沒有 state mismatch

#### 常見錯誤

❌

```text
UI 有一份 state
ViewModel 有一份 state
Repository 又 cache 一份
```

---

### 🧪 11. Testability（CA 的核心價值）

#### 檢查

- [ ] UseCase 是否可以單獨測試
- [ ] 是否可以 mock repository
- [ ] 是否不需要 DB / API 就能測試 business logic

#### 常見錯誤

❌

```text
測試 UseCase 需要啟動 DB
```

---

### 🔧 12. 可替換性（Replaceability）

#### 檢查

- [ ] Repository 是否可替換（API ↔ DB）
- [ ] 是否沒有 framework lock-in
- [ ] 是否容易切換 implementation

#### 常見錯誤

❌

```kotlin
UseCase 直接依賴 Retrofit
```

---

### 🚫 14. Layer Leakage (Strict)

#### 檢查

- [ ] ViewModels / UI 是否完全沒有 `import .*data.*` 或 `import .*remote.*`（除了 `repository.Interface`）？
- [ ] 是否完全沒有 `Gson` / `Moshi` / `JSON` 邏輯在 Presentation？
- [ ] 是否沒有 Repository Impl 的 typecast (`as XxxRepositoryImpl`)？

#### 常見錯誤

❌

```kotlin
import com.app.data.remote.dto.UserDto // ❌
```

---

## Hard rules（速記）

1. 禁止 DTO 出現在 Domain / ViewModel
2. 禁止 UseCase 依賴 framework
3. 禁止 Repository method explosion

---

## Tier 2 — Release / merge（選填，非 gate 8 機器門檻）

Use when the PR needs **production** depth beyond Tier 1. **Does not** change **`verify_code_review.sh`**. Skip sections that do not apply.

### Real-time / WebSocket（若適用）

- [ ] Reconnect / backoff / teardown 是否清楚？（lifecycle、structured concurrency）
- [ ] 訊息 **順序** / idempotency 是否與產品一致？
- [ ] Socket / job 是否在離開畫面或登出時取消，避免 leak？

### Security / privacy

- [ ] TLS / certificate pinning 需求是否滿足？
- [ ] Secrets 是否離開原始碼（BuildConfig / env / 後端）？
- [ ] Log / Crashlytics 是否避免 **PII**？

### Observability

- [ ] 錯誤如何呈現給使用者與除錯（logging、非技術訊息）？
- [ ] API / DTO 與合約是否一致（漂移風險）？

### Compose / UI-heavy PRs（選填）

- [ ] Recomposition 熱點是否可接受？
- [ ] a11y / i18n 是否需要補強？

**Notes（Tier 2）**:

- …

---

## Sign-off

- **Reviewer**:
- **Date** (UTC):

**Status**: `PENDING` | `PASS` | `WAIVED` (若 WAIVED，Notes 須含 Owner / Expiry / Reason)

When **`Status`** is **`PASS`**, set **`CODEREVIEW_PASS=1`** below (strict CI reads this line, not the Status field alone).

**Notes**:

---

When review is complete, set **`CODEREVIEW_PASS=1`** on its own line (required for `VERIFY_CODE_REVIEW_STRICT=1`).

CODEREVIEW_PASS=0
