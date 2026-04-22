# PLDD — Data layer testing (detail)

Load when applying **android-pldd-data-testing** for **RepositoryImpl** / Retrofit work. Shared tactics (MockWebServer, DTO vs Kover thresholds, Flow transparency) also appear in **android-data-testing** [DATA-TESTING.md](../../android-data-testing/references/DATA-TESTING.md) — prefer one source of truth for overlapping rules.

## Minimum bar per Repository implementation

| Approach | When to use |
|----------|-------------|
| **MockWebServer** (OkHttp) | Happy path + 4xx/5xx + malformed JSON for `*RepositoryImpl` |
| **Fake implementation** | When API is thin and domain needs fast fakes (still add one integration test if feasible) |

Do **not** mark **Green** on `task.md` for a Repository row until **at least one** test class exists (e.g. `WeatherRepositoryImplTest`), referenced in **verification_matrix** or task Notes.

## Test scope

- **Mapper / DTO → domain**: assert field mapping (units, null safety).
- **Error paths**: `Result.failure` or thrown mapping to contract behavior.
- **No real network** in unit tests; **no sleep** for async—use `runTest` and test dispatchers where needed.

## Module placement

- Prefer `:core:data/src/test/...` JVM tests with MockWebServer.
- If Android APIs are required (Context, assets), use `androidTest` or Robolectric per project policy—document in walkthrough.

## Red → Green (strict gates)

When using the DDD orchestrator scripts:

1. **Red verified**: run test → **FAIL** → note command in `task.md`.
2. **Green verified**: implement → same run → **PASS** → note command.
3. **Refactor**: full module tests pass.

## Traceability

- In test KDoc: **BDD IDs** affected.
- **verification_matrix** **Type** must be **Auto** or **Waiver** with Owner/Expiry/Reason — never Manual (**traceability-matrix** / **verify_verification_matrix_auto.sh**).
