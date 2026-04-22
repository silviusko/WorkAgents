# Data layer testing — detailed guidance

Load when **writing, reviewing, or debugging** `RepositoryImpl` / API client tests for the **Data layer** (gate **`verify_data.sh`**).

## JVM stack (default)

- **MockK** for collaborators (`Context`, `AssetManager`, `DataStore` test doubles, etc.) when the unit under test is **`RepositoryImpl`** or mappers; **MockWebServer** for OkHttp/Retrofit.
- **Avoid Robolectric** for new **`src/test`** classes unless MockK cannot model the surface and the exception is documented. Prefer **mocking** narrow Android APIs over `@RunWith(RobolectricTestRunner::class)` + `ApplicationProvider`.

## Minimum bar per RepositoryImpl

- **MockWebServer** (OkHttp): Use for happy path, 4xx/5xx, and malformed JSON in `*RepositoryImpl` tests.
- **Fake implementation**: Acceptable when the API is thin and domain needs fast fakes; still add at least one integration-style test if feasible.

Do **not** mark **Green** in task.md for a Data row until at least one test class exists (e.g. `WeatherRepositoryImplTest`) and the row has **`GREEN verified: ... → PASSED`** in Notes when the gate runs.

## Test scope

- **Mapper / DTO → domain**: Assert field mapping, units, null safety.
- **Error paths**: Result.failure or thrown mapped to contract behavior.
- **No real network** in unit tests; use `runTest` and test dispatchers for coroutines.

## DTO / DAO packages vs `RepositoryImpl` coverage

Gson **response DTOs** and **Room** types often explode **branch** count on coverage tools (Kover). **Preferred**: dedicated packages for DTOs and Room; merged thresholds may **exclude** prefixes via **`KOVER_EXCLUDE_PACKAGE_PREFIXES`** (**coverage-verification**). Focus tests on **`RepositoryImpl`** with **MockWebServer** for mapping and error handling.

## Flow exception transparency (Critical)

When using `flow { ... }` in a Repository:

- **Rule**: DO NOT wrap the entire block in a `try-catch` that intercepts `Exception`.
- **Reason**: Violates Flow's **exception transparency** (e.g. `AbortFlowException` from `first()`).
- **Action**: Use **`.catch { ... }`** to map upstream exceptions to `Result` or domain errors. If using `try-catch`, only wrap the specific network/DB call.

## Layer gate `data` (aligned with `verify_data.sh`)

- **verify_data.sh**: Data layer **tests pass**; **`domain`** gate must already be passed in **`document/<feature>/phase_verification.json`**. Notes: `GREEN verified: <command> → PASSED`.

## Traceability

Reference **BDD ID(s)** in test KDoc or method name. Matrix **Type** must be **Auto** with this test referenced (**traceability-matrix**); **Manual** is forbidden.

## Alignment with Hilt

Production code should **bind** `*RepositoryImpl` through **Hilt modules** (**android-layer-implementation**). Data-layer **unit tests** may construct impls directly with test doubles.
