---
name: coroutine-testing
description: "Advanced techniques for testing Kotlin coroutines and Flows. Covers runTest, TestDispatcher, and Flow testing patterns. Trigger for: test coroutines, test Flow, coroutine testing, async testing, suspend function test, StateFlow test, SharedFlow test, Turbine, Android DDD domain presentation tests."
license: Proprietary
compatibility: Requires a Kotlin project with kotlinx-coroutines-test.
metadata:
  author: Luke Kao
  version: "1.2"
  pattern: tool-wrapper
---

# Coroutine Testing Guide

This guide provides advanced techniques for testing asynchronous code written with Kotlin Coroutines and Flows.

## When to Use This Skill

Apply this skill when the task involves **testing Kotlin coroutines or Flows**: writing or fixing tests for code that uses `launch`, `async`, `Flow`, `StateFlow`, `SharedFlow`, suspend functions, or `TestDispatcher`. Use it when the user mentions coroutine testing, runTest, TestScope, virtual time, or Flow collection in tests.

## Workflow Orchestrator alignment

When the app repo follows **workflow-orchestrator**, load this skill during **gates 5–7** whenever the layer under test uses **suspend** or **Flow** (typical: **domain** use cases, **presentation** ViewModels). It does **not** replace **unit-test-writing-standards** or layer verify scripts.

Gate map and companion skills: **[UNIT-TEST-SKILL-MAP.md](../workflow-orchestrator/references/UNIT-TEST-SKILL-MAP.md)**. Layer rules: **android-layer-implementation** [TDD-GATES.md](../android-layer-implementation/references/TDD-GATES.md).

## How It Works

1. **Load** this skill when the task involves testing coroutines or Flows.
2. **Use** `runTest` for test bodies and inject `StandardTestDispatcher` (or `UnconfinedTestDispatcher`) into the class under test.
3. **Start** Flow collection before the action that triggers emissions; use `advanceUntilIdle()` or `advanceTimeBy()` as needed.
4. **Follow** the patterns in this guide for UseCase/ViewModel setup, suspend mocking, and Flow assertions.


**When to load which file**: Use this `SKILL.md` for workflow summary. Load **[references/COROUTINE-DETAIL.md](references/COROUTINE-DETAIL.md)** for setup patterns, virtual time, and Flow testing. Load **[references/EXAMPLES.md](references/EXAMPLES.md)** for extra worked examples.

## Core principles (summary)

- Use `runTest` and inject a **TestDispatcher** into code under test.
- Start **Flow** collection before the action that emits.
- Use `advanceUntilIdle()` / `advanceTimeBy()` as needed.

## Detailed guide

**[references/COROUTINE-DETAIL.md](references/COROUTINE-DETAIL.md)** — full patterns and code.
