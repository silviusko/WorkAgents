# ANR / Crash 預防 — 審查參考

實作 code review 時對照 **assets/code-review-checklist-template.md** 內「ANR / Crash 預防」區塊；以下為條列說明，便於掃程式碼時對焦。

**Scope:** Tier 1 **gate `code_review`** (`verify_code_review.sh`). **WebSocket / real-time** lifecycle and ordering are summarized under template **Tier 2 — Release / merge** and **android-code-review** `SKILL.md` → **Two tiers**.

---

## A. Null Safety（避免 NPE）

- [ ] 是否使用 `!!`？可以避免嗎？
- [ ] nullable 是否有處理（`?.` / `?:`）？
- [ ] API response 是否有 null 檢查？
- [ ] ViewBinding / findView 是否可能為 null？

---

## B. Lifecycle 安全

- [ ] Fragment 是否在 safe state 操作 UI？
  - 避免 `requireContext()` 在未 attach
- [ ] 是否使用 lifecycle-aware API？
  - `viewLifecycleOwner.lifecycleScope`
- [ ] async callback 是否考慮畫面已關閉？
- [ ] Flow / LiveData 是否正確 observe？
- [ ] transient state 是否有保存/還原策略？
  - `onSaveInstanceState` / `onRestoreInstanceState` 或等價方案
- [ ] 需要釋放的資源是否在離開生命週期時釋放？
  - 例如 `onPause` / `onStop` 釋放 camera / recorder / listener

---

## C. Thread / Coroutine（ANR 重點）

- [ ] 是否有任何 IO 在 main thread？
  - DB / file / network
- [ ] heavy computation 是否在 background？
- [ ] coroutine dispatcher 是否正確？
  - `Dispatchers.IO` / `Default`
- [ ] 是否有 blocking call？
  - `Thread.sleep`
  - `runBlocking`（⚠️ 大地雷）

---

## D. Concurrency / Lock

- [ ] 是否有使用 synchronized / lock？
- [ ] 是否可能造成 main thread wait？
- [ ] 是否有 shared mutable state？

---

## E. Collection 安全

- [ ] 是否有 index 越界風險？
- [ ] loop 中是否修改 collection？
- [ ] list 是否可能為 empty/null？

---

## F. UI / Rendering（ANR）

- [ ] RecyclerView bind 是否過重？
- [ ] 是否在 onBind 做：
  - DB query ❌
  - heavy calculation ❌
- [ ] layout 是否過深（nested view）？

---

## G. Memory（OOM 預防）

- [ ] 是否直接載入大圖？
- [ ] 是否使用 image library（Glide / Coil）？
- [ ] 是否持有 context reference（可能 leak）？

---

## H. Network / I/O

- [ ] network 是否在 background thread？
- [ ] 是否有 timeout / retry 機制？
- [ ] response parsing 是否在主執行緒？

---

## I. Exception Handling

- [ ] 是否有 try-catch 適當包住？
- [ ] 是否吞掉 exception（log 但不處理）？
- [ ] 是否有記錄錯誤（例如 Crashlytics / logger）？

---

## J. Initialization（啟動 ANR）

- [ ] Application / Activity onCreate 是否過重？
- [ ] 是否初始化太多 SDK？
- [ ] 是否可 lazy load？
