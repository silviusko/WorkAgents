---
name: coverage-improvement-strategy
description: "Systematic guide for improving test coverage, focusing on analyzing uncovered code paths and branches. Trigger for: improve coverage, increase test coverage, coverage gap, missing tests, branch coverage, Kover report analysis, coverage strategy, workflow gate 10."
license: Proprietary
compatibility: Suitable for projects using Kotlin Kover (Gradle) or similar JVM coverage tools. The examples are in Kotlin.
metadata:
  author: Luke Kao
  version: "1.2"
  pattern: tool-wrapper
---

# Test Coverage Improvement Strategy Guide

## When to Use This Skill

Apply this skill when the task involves **improving test coverage**: analyzing coverage reports (e.g. Kover), finding uncovered code paths or branches, adding tests to close gaps, or defining a coverage improvement strategy. Use it when the user mentions coverage gap, missing tests, branch coverage, or improving coverage from a current percentage.

## Workflow Orchestrator alignment

Use during **gate 10 (`verification`)** when **Kover** (or equivalent) shows gaps and you need a **systematic loop** (report → branches → targeted tests → re-verify) **without** lowering thresholds behind an undocumented waiver. Prefer adding tests in **gates 5–7** for the owning layer when the gap maps cleanly to domain/data/presentation.

Gate map: **[UNIT-TEST-SKILL-MAP.md](../workflow-orchestrator/references/UNIT-TEST-SKILL-MAP.md)**. Use **test-coverage** for report mechanics and **coverage-verification** for orchestrator DoD.

## How It Works

1. **Generate** a coverage report (e.g. `./gradlew koverXmlReport`) and open the HTML or XML output.
2. **Identify** uncovered packages, classes, or branches; focus on branch coverage, not only line coverage.
3. **Analyze** code paths (each `if`, `when`, `?:`, `?.`) and add targeted tests to cover missing branches.
4. **Verify** by re-running the report and confirming the improvement.


**When to load which file**: Use this `SKILL.md` for the improvement loop summary. Load **[references/WORKFLOW.md](references/WORKFLOW.md)** when drilling into branch patterns (`?.`, elvis, `when`, sealed classes) and systematic gap closure.

## Core principles (summary)

- Systematic: report → gaps → targeted tests → verify; prioritize **branch** coverage.

## Detailed workflow

**[references/WORKFLOW.md](references/WORKFLOW.md)**
