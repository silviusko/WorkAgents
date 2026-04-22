---
name: mockk-testing
description: "Comprehensive guide for using the MockK framework in Kotlin unit tests. Covers mocking, spying, relaxed mocks, and verification. Trigger for: mock, spy, mockk, verify, every, coEvery, mock dependencies, unit test mocking, verify calls, workflow gates 5 6 7."
license: Proprietary
compatibility: Requires the MockK framework in a Kotlin project.
metadata:
  author: Luke Kao
  version: "1.3"
  pattern: tool-wrapper
---

# MockK Testing Guide

## When to Use This Skill

Apply this skill when the task involves **mocking in Kotlin unit tests**: creating mocks, stubbing behavior, verifying calls, or using MockK APIs (`every`, `coEvery`, `verify`, `coVerify`, `mockk`, `spy`). Use it when writing or reviewing tests that depend on MockK or when the user asks about mocking dependencies, suspend functions, or verification.

## How It Works

1. **Load** this skill when the task involves MockK or Kotlin unit test mocking.
2. **Use** `every`/`verify` for regular functions and **`coEvery`/`coVerify`** for suspend functions.
3. **Prefer** explicit behavior over `relaxed = true` where possible; use relaxed mocks to reduce boilerplate when many methods are unused.
4. **Follow** the patterns in this guide for mock creation, slot capture, and verification.

## Core Principles

- Suspend functions **MUST** use `coEvery` and `coVerify` (not `every`/`verify`).
- All external dependencies of a class under test should be mocked.
- Mock behavior should be explicitly and clearly defined for the test's context.
- Use `relaxed = true` judiciously to simplify setup for mocks with many methods.


**When to load which file**: Use this `SKILL.md` for core principles and How It Works. Load **[references/MOCKK-DETAIL.md](references/MOCKK-DETAIL.md)** when writing, reviewing, or debugging MockK (stubs, `coEvery`/`coVerify`, slots, spies, relaxed mocks).

## Android DDD — JVM unit tests (default stack)

- **Prefer MockK** for dependencies: **`mockk`**, **`coEvery` / `coVerify`** for **`suspend`** APIs, **`every` / `verify`** for blocking APIs. Use **MockWebServer** (OkHttp) for Retrofit/`RepositoryImpl` integration-style tests (**android-data-testing**).
- **Robolectric** (`@RunWith(RobolectricTestRunner::class)`, `ApplicationProvider`, Robolectric shadows) is **not** the default for Domain/Data unit tests. Use it **only** when MockK + fakes cannot model the dependency **and** the exception is documented in **`task.md`** Notes or an **ADR**. New tests must **not** default to Robolectric “just because” the code is under `android.*`.
- **Context / AssetManager / ContentResolver**: Prefer **mocking** with MockK (`mockk<Context>`, `every { assets.open(...) } returns …`) over spinning a full Robolectric environment when the unit under test only needs a narrow Android API surface.

**Orchestrator gates**: For **workflow-orchestrator**, MockK is the default collaborator tool in **gates 5–7** (domain, data, presentation JVM tests). Gate ↔ skill matrix: **[UNIT-TEST-SKILL-MAP.md](../workflow-orchestrator/references/UNIT-TEST-SKILL-MAP.md)**. Style rules: **unit-test-writing-standards**.

## Detailed patterns

All extended examples and advanced APIs: **[references/MOCKK-DETAIL.md](references/MOCKK-DETAIL.md)**.
