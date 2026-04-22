---
name: test-data-builder-pattern
description: "Guide for using the Builder pattern to create complex test data. Simplifies object creation and improves test readability. Trigger for: test data builder, builder pattern, create test objects, test data factory, simplify testing, Clean Architecture layer tests."
license: Proprietary
compatibility: The examples use Kotlin, but the pattern is applicable to any object-oriented language.
metadata:
  author: Luke Kao
  version: "1.2"
  pattern: tool-wrapper
---

# Test Data Builder Pattern Guide

## When to Use This Skill

Apply this skill when the task involves **creating or simplifying test data**: building complex test objects, reducing setup duplication in tests, introducing builder functions or builder classes, or improving test readability with sensible defaults. Use it when the user mentions test data builder, builder pattern, test data factory, or simplifying test setup.

## Workflow Orchestrator alignment

**Optional** during **gates 5–7** when **`task.md`** / implementation scope produces **heavy or repeated fixtures** (domain entities, DTOs, API JSON). Does **not** replace **unit-test-writing-standards** or **`verify_domain` / `verify_data` / `verify_presentation`**.

Listed as supporting skill in **[UNIT-TEST-SKILL-MAP.md](../workflow-orchestrator/references/UNIT-TEST-SKILL-MAP.md)**.

## How It Works

1. **Identify** complex or repeated object creation in tests (nested mocks, many parameters).
2. **Introduce** a builder function or builder class with default parameters for common cases.
3. **Allow** overriding only the parameters relevant to each test so tests stay focused and readable.
4. **Follow** the patterns in this guide for Kotlin (default args, factory functions) or equivalent in other languages.


**When to load which file**: Use this `SKILL.md` for workflow. Load **[references/BUILDER-DETAIL.md](references/BUILDER-DETAIL.md)** when implementing builders (Kotlin defaults, fluent builders, nested objects).

## Core principles (summary)

- Reusable builders, sensible defaults, override only what each test needs.

## Detailed examples

**[references/BUILDER-DETAIL.md](references/BUILDER-DETAIL.md)**
