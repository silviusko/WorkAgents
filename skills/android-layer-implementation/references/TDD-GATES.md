# TDD spirit, layer gates, and architecture runbook

Supplement to **android-layer-implementation** `SKILL.md`.

**Testing skill map**: Which skills to load per orchestrator gate (5–7, 10) — see **workflow-orchestrator** [UNIT-TEST-SKILL-MAP.md](../../workflow-orchestrator/references/UNIT-TEST-SKILL-MAP.md). **Style** for every new JVM test: **unit-test-writing-standards**.

## Default workflow (AI-assisted implementation)

**TDD spirit**: You MUST implement production code and automated tests using a **Small-Step (Surgical)** approach. 
1. **One BDD Scenario at a time**: Implement the logic and tests for a single BDD ID (e.g., `SC-WEATHER-01`) across all layers before moving to the next.
2. **Component-Test Pair (1:1)**: Every testable component (e.g., Use Case, RepositoryImpl, Mapper, ViewModel) MUST have a corresponding unit test file. For example, `GetWeatherUseCase` MUST have a `GetWeatherUseCaseTest` file with comprehensive tests.
3. **Comprehensive Coverage**: For every component, tests must prove:
   - **Happy Path**: The critical success path.
   - **Edge Cases**: Boundary conditions, empty states, and nullability.
   - **Error Handling**: Network failures, server errors, and invalid data.
4. **State Management (Reactive)**: For UI-bound or persistent state, use **`StateFlow`** with an explicit initial state instead of `SharedFlow` to prevent blocking the UI during initial loads.
5. **Dispatcher Injection**: ViewModels MUST inject **`CoroutineDispatcher`** (defaulting to `Dispatchers.Default`) via their constructor. Hardcoding `Dispatchers.IO` or `Dispatchers.Main` inside business logic is strictly forbidden to ensure testability.
6. **Performance Awareness**: Identify data-heavy operations (e.g., large JSON parsing) during implementation and ensure they are offloaded from the main thread (verify with tests).

**Same-layer delivery**: For each layer gate (`domain` → `data` → `presentation`), every in-scope component must have **corresponding unit tests** (new or extended) **before** advancing; the layer’s Gradle test task must **PASS**. Do not land production-only changes for a layer and add tests only at **`verification`**. **`Waiver:`** in **`task.md`** cannot excuse an entire untested layer — only a **specific** component with documented justification.

**Still required**: Layer order (Domain → Data → Presentation), **Clean Architecture** dependency rules, and **Hilt** / DI patterns below. **Forbidden**: synthetic placeholder tests (`fail("RED gate…")`, `*RedGatePlaceholder*` — see **`verify_red_placeholder_ban.sh`**).

## Layer gates (scripts)

One gate per layer — **tests must PASS** (no separate RED/GREEN):

| Gate id | Script | Prerequisite |
|---------|--------|--------------|
| `domain` | **`verify_domain.sh [feature]`** | — |
| `data` | **`verify_data.sh [feature]`** | `phases.domain.status == passed` |
| `presentation` | **`verify_presentation.sh [feature]`** | `phases.data.status == passed` |

**`task.md`**: For each in-scope row, **Done ☑** (legacy label **Green ☑**) means the component is done for that layer (or **`Waiver:`** in Notes with a **specific** scope — not “skip all tests for this layer”). The **Red** column is legacy/optional; **`verify_task_md_tdd_sync.sh`** checks **Done** for scopes `domain` / `data` / `presentation`.

**Evidence**: Append `GREEN verified: <gradlew command> → PASSED` in **Notes** when a layer gate passes.

**Optional scoped runs**: **`document/<feature>/layer_test_scope.json`** with per-layer **`tests`** arrays → Gradle **`--tests`** patterns. Empty/missing → full layer test task.

**Env**: **`GRADLE_DOMAIN_TASK`**, **`GRADLE_DATA_TASK`**, **`GRADLE_PRES_TASK`** — document in **`task.md` → Gate trace**. For **`verify_presentation.sh`** with scoped `--tests`, pin **`GRADLE_PRES_TASK`** (whole-project `test` + `--tests` is unsafe on many Android repos).

## Gate `domain` (script: `verify_domain.sh`)

- **Scope**: Domain layer (entities, use cases, repository interfaces, domain rules).
- **DoD**: Domain unit tests pass; **`no_synthetic_placeholder`**; **`verify_task_md_tdd_sync.sh` … domain** (Green ☑ or Waiver for Domain rows).

## Gate `data` (script: `verify_data.sh`)

- **Scope**: Data layer (`RepositoryImpl`, DataSource, mappers). Testing tactics: **android-data-testing** `DATA-TESTING.md`.
- **Action**: Implement Data code; **wire each `*RepositoryImpl` into Hilt** (`@Inject`, `@Module` / `@Binds` or `@Provides` to domain repository interfaces).
- **DoD**: **`verify_data.sh`** after **`domain`** passed.

## Gate `presentation` (script: `verify_presentation.sh`)

- **Scope**: Presentation (ViewModel, Composable/Screen).
- **Clean Architecture (strict)**: ViewModels depend **only** on **Use Case** abstractions, not on `*Repository` / `*RepositoryImpl` in production code.
- **UI integration**:
  - Wire the Screen into **`NavHost`**; use **`hiltViewModel()`** for ViewModels in navigation.
  - **Cold start**: If the feature affects app entry, implement in the navigation entry point (e.g. `MainActivity`).
- **Compose / `collectAsStateWithLifecycle`**: Provide **`LocalLifecycleOwner`** when needed (`CompositionLocalProvider` at root if missing).
- **DoD**: **`verify_presentation.sh`** after **`data`** passed.

## Clean Architecture (strict)

- **Dependency rule**: **ViewModel → Use Case (interface)** only. ViewModels **must not** take or call **repository interfaces** (`*Repository`) or **implementations** (`*RepositoryImpl`) in app/feature production code.
- **Orchestration** (multiple repositories, policies, aggregation) belongs in **Use Cases** (or domain services the Use Case uses), not in ViewModels.
- **Legacy deviation**: ViewModel → Repository is allowed **only** with an explicit **ADR** in the repo.

## Dependency injection (Hilt) — Domain use cases

- **Use cases** in `:core:domain`: add only **`javax.inject`** — **do not** add Hilt/Dagger dependencies to `:core:domain`.
- Prefer **`@Inject constructor`** on each use case. **`@Singleton`** optional team convention.
- When dependencies are already bound in **`SingletonComponent`**, **avoid** hand-writing a **`@Provides` factory per use case** in Data/app modules when constructor injection suffices.
- **`@ViewModelScoped` on use cases** (optional): **do not** put Hilt annotations on types in **`:core:domain`**. If the use-case class is in a Hilt-capable module, **`@ViewModelScoped`** may apply — see main SKILL for semantics (per-VM vs app-wide).

## Dependency injection (Hilt) — Data layer

- **Repository implementations** must be **constructed and provided via Hilt**: `@Inject` on impl, `@Module` + `@Binds` or `@Provides`.
- **Do not** manually `new` / assemble RepositoryImpl in Application, Composables, or ViewModels.
- **Tests**: JVM tests may construct `*RepositoryImpl` directly with fakes/MockWebServer; production wiring remains Hilt-only.

## Hilt scope choice (default rules)

- **`SingletonComponent` + `@Singleton`**: Repositories, API clients, databases, DataStore.
- **Use cases**: **`@Inject constructor`**; **`@Singleton`** optional when stateless.
- **`@ViewModelScoped` / `ViewModelComponent`**: For dependencies aligned with a **single ViewModel**. **Do not** bind **repositories** at ViewModel scope.
- **`SavedStateHandle`**: Inject via **`@HiltViewModel`** constructor.

### ViewModel transient UI state (`SavedStateHandle`)

Process-death–safe **ephemeral** UI state **must** use **`SavedStateHandle`**, not a private **`MutableStateFlow`** with no saved-state bridge. Prefer **`getStateFlow(KEY, initial)`** with a **`companion` key constant**. **Presentation tests** should construct the ViewModel with **`SavedStateHandle(initialMap)`** and assert **initial restore** and **post-interaction** values.
