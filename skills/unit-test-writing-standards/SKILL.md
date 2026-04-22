---
name: unit-test-writing-standards
description: "Mandatory for any new unit test. Apply whenever adding, creating, or writing unit tests. Defines the AAA pattern (with required section comments), clear test naming conventions, assertion quality standards, and forbidden practices. Trigger for: add tests, create tests, new test, write test, add test for, unit test, review tests, AAA, test standards."
license: Proprietary
compatibility: The examples use Kotlin and JUnit, but the principles are universal for unit testing. On **Android** JVM unit tests, prefer **MockK** + **MockWebServer** (data/API) per **mockk-testing** and **android-data-testing**; **Robolectric** is exceptional only (see **Compatibility** below).
metadata:
  author: Luke Kao
  version: "1.5"
  pattern: tool-wrapper + reviewer
  severity-levels: error, warning, info
---

# Unit Test Writing Standards

> **Trigger rule**: This skill MUST be applied whenever a task requires **adding, creating, or writing** unit test code. Treat these standards as **required for any new test**.

## When to Use This Skill

**Always apply (no exception) when:**
- The task involves **adding, creating, or writing** unit tests. Any phrasing like "add tests for X," "create a test," "write unit tests," etc., means **apply this skill**.
- You are about to write or generate any new test class or test method.

**Also apply when:**
- A user asks to **review** unit tests, check test code, or improve test quality.
- A user mentions **AAA (Arrange-Act-Assert)**, **unit test standards**, or test naming.
- A user requests to **fix** or **improve** existing tests (apply these standards to the modified tests).

**Rule of thumb**: If the task touches unit test code, load and follow this skill by default.

## How It Works

1.  **Load** this skill automatically when the task involves writing tests.
2.  **Structure** every single test with explicit `// Arrange`, `// Act`, and `// Assert` comments. This is mandatory.
3.  **Apply** the naming convention (backticks, `should … when …`).
4.  **Ensure** every test has at least one meaningful assertion (no `assertTrue(true)`).
5.  **Check** your work against **[references/review-checklist.md](references/review-checklist.md)** before finishing.

## Compatibility (Android)

- **Default**: **MockK** for mocks/spies; **MockWebServer** for HTTP clients in Data-layer tests. Do **not** add **Robolectric** to new `src/test` classes unless the user or project ADR explicitly requires it and the reason is documented.
- **Forbidden as default**: `@RunWith(RobolectricTestRunner::class)` for tests that only need **mocked** `Context` / `AssetManager` — use MockK instead (**mockk-testing**).

## Workflow Orchestrator alignment

When the project follows **workflow-orchestrator**, JVM unit tests you write belong to **one layer gate** at a time:

| Orchestrator gate | Layer | When this skill applies |
|-------------------|--------|-------------------------|
| **5** | Domain | New/changed **domain** `*Test.kt` before **`verify_domain.sh`** passes |
| **6** | Data | New/changed **data** `*Test.kt` before **`verify_data.sh`** passes |
| **7** | Presentation | New/changed **presentation** `*Test.kt` before **`verify_presentation.sh`** passes |

**Gate 9 (QA)** is **instrumented / Compose** scope — use **android-qa**, not this skill as the primary guide. **Gate 10** adds coverage/matrix — load **test-coverage** / **coverage-verification** as documented in the feature **`walkthrough.md`**.

Full skill map: **workflow-orchestrator** [references/UNIT-TEST-SKILL-MAP.md](../workflow-orchestrator/references/UNIT-TEST-SKILL-MAP.md). Layer runbook: **android-layer-implementation** [references/TDD-GATES.md](../android-layer-implementation/references/TDD-GATES.md).

Optional **delegated session**: after tests for a layer, run an agent or fresh session with **`.agent/agents/unit-test-reviewer.md`** (see **workflow-orchestrator** [references/AGENTS.md](../workflow-orchestrator/references/AGENTS.md)).

## Core Principles

All unit tests should adhere to these standards:
- **AAA Pattern**: Every test must have an explicit Arrange-Act-Assert structure.
- **Meaningful Assertions**: Every test must prove something. No `assertTrue(true)` or empty assertion blocks.
- **Clear Naming**: Test method names must be descriptive, using backticks to form a readable sentence.
- **Single Responsibility**: Each test should verify one specific behavior or outcome.
- **Independence**: Tests must be independent and not rely on the execution order of other tests.
- **One top-level test class per file (Component-Test Pair 1:1)**: Each **top-level** `class …Test` must live in its own file named `{Name}Test.kt` matching the class name. Every testable component (e.g., Use Case, RepositoryImpl, ViewModel) MUST have a corresponding unit test file. For example, `GetWeatherUseCase` MUST have a `GetWeatherUseCaseTest.kt` file. Do not bundle multiple unrelated `*Test` classes in one file. Helpers may be `private` in the same file. Aligns with **android-pldd-tdd** scoped `--tests` and RED/GREEN traceability.

**When to load which file**: Use this `SKILL.md` for triggers and mandatory rules summary. Load **[references/UNIT-TEST-STYLE.md](references/UNIT-TEST-STYLE.md)** for AAA examples, naming samples, assertion rules, forbidden practices, and independence patterns. When **reviewing** tests, load **[references/review-checklist.md](references/review-checklist.md)** and output **Summary** → **Findings** (**error** / **warning** / **info**) → **Top 3** actions.

## Mandatory rules (summary)

- **AAA + comments**: `// Arrange`, `// Act`, `// Assert` on every test.
- **Naming**: backticks, `` `method should … when …` ``.
- **Assertions**: at least one meaningful check; never `assertTrue(true)`.
- **DBC (Design by Contract)**: Assert **Pre-conditions** (in Arrange) and **Post-conditions** (in Assert). Verify that the system state is valid before and after the action.
- **Coverage Requirements**: Every feature must have tests for:
  - **Happy Path**: Expected success scenarios.
  - **Edge Cases**: Boundary conditions (e.g., empty lists, null results).
  - **Error Handling**: Failure scenarios (e.g., network timeout, API 500).
- **Performance/ANR Awareness**: If testing data-heavy operations (e.g., large JSON parsing, DB I/O), verify that threading is explicitly handled (e.g., via `CoroutineDispatcher` check or test dispatcher injection).
- **One top-level test class per file** (PLDD/TDD alignment) unless waived.

## Detailed style and examples

**[references/UNIT-TEST-STYLE.md](references/UNIT-TEST-STYLE.md)** — AAA, naming, assertions, forbidden practices.

**[references/REFERENCE.md](references/REFERENCE.md)** — advanced callbacks, Flow/MockK notes, ViewModel deep dive, coverage pointers.

## Review checklist

**[references/review-checklist.md](references/review-checklist.md)**
