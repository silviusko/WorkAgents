# Unit tests ↔ Workflow Orchestrator

Maps **orchestrator gates** to **which unit-test / testing skills apply** and **what must be green** before advancing. Use this when the agent chooses skills during **gates 5–7** (and when interpreting **gate 10** coverage).

## Gate → skill map

| Gate | Layer / focus | `verify_*.sh` | Unit-test scope | Load these skills (typical) |
|------|----------------|---------------|------------------|-----------------------------|
| 1–4 | Discovery & spec | `verify_problem_frames` … `verify_planning` | No production unit tests required yet; BDD / `task.md` rows **define** what gates 5–7 must prove | **feature-planning** (`task.md` TDD table), **bdd-specification** |
| **5** | Domain | **`verify_domain.sh`** | Use cases, entities, domain rules; **JVM unit tests**; no placeholder / synthetic RED tests | **android-layer-implementation** + **references/TDD-GATES.md**, **unit-test-writing-standards**, **mockk-testing** (collaborators), **coroutine-testing** (suspend / Flow in domain) |
| **6** | Data | **`verify_data.sh`** | `RepositoryImpl`, mappers, data sources; **MockWebServer** / fakes per data-testing guide | **android-data-testing** + **DATA-TESTING.md**, **unit-test-writing-standards**, **mockk-testing** |
| **7** | Presentation | **`verify_presentation.sh`** | ViewModels, UI logic; **strict**: VM → Use Case only; **SavedStateHandle** tests where required | **android-layer-implementation** + **TDD-GATES.md**, **unit-test-writing-standards**, **mockk-testing**, **coroutine-testing** |
| **8** | Code review | **`verify_code_review.sh`** | Validates **`code_review.md`** artifact; not a test runner | **android-code-review** |
| **9** | QA | **`verify_qa.sh`** | **Instrumented / Compose `androidTest`** (and register), not JVM unit scope | **android-qa** |
| **10** | Verification | **`verify_verification.sh`** | Coverage thresholds, matrix, walkthrough; may aggregate **domain + data + presentation** tests | **coverage-verification**, **traceability-matrix**, **test-coverage**, **coverage-improvement-strategy** |

## Supporting skills (optional, any layer)

| Skill | When |
|--------|------|
| **test-data-builder-pattern** | Complex fixtures / builders reduce noise in domain or data tests |
| **android-pldd-data-testing** | Only if the repo follows PLDD data-testing conventions instead of or alongside DDD data gate |

## Orchestrator rules (reminder)

- **Gates 5–7**: Each layer’s **Gradle test task must PASS** and **`task.md`** rows for that layer must be **Done ☑** (or documented **Waiver:**) per **`verify_task_md_tdd_sync.sh`** — see **android-layer-implementation** `SKILL.md`.
- **Unit-test-writing-standards** applies to **any new or materially changed JVM test** in gates **5–7** (AAA comments, naming, assertions).
- **Gate 10** quality bar (Kover, exclusions) must match **`walkthrough.md`** / env documented in **Gate trace** — see **coverage-verification**.

## Agent prompts

Project **`.agent/agents/`** holds Markdown prompts for delegated sessions; see **[AGENTS.md](AGENTS.md)**.

## Skill naming (normalization)

Cross-cutting test skills keep **generic** names (`mockk-testing`, `coroutine-testing`, …); DDD **gate** binding is defined **here**, not by renaming folders. Rationale: **[SKILL-TAXONOMY.md](SKILL-TAXONOMY.md)**.
