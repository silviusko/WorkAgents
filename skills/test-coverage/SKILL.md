---
name: test-coverage
description: "Guide for test coverage analysis and metrics interpretation. Focuses on Kotlin Kover (Gradle) and strategies for maintaining high code quality. Trigger for: test coverage, kover, coverage report, code coverage, analyze coverage, metrics, quality assurance, Android DDD verification gate 10."
license: Proprietary
compatibility: Suitable for projects with coverage reporting tools, with examples for Gradle + Kotlin Kover. The principles are universal.
metadata:
  author: Luke Kao
  version: "1.3"
  pattern: tool-wrapper
---

# Test Coverage Guide

## When to Use This Skill

Apply this skill when the task involves **test coverage analysis or metrics**: generating or interpreting coverage reports (e.g. **`./gradlew koverHtmlReport`** / **`koverXmlReport`**), setting coverage thresholds, understanding line/branch/method coverage, or using coverage data for quality assurance. Use it when the user mentions test coverage, kover, coverage report, code coverage, or metrics.

## Workflow Orchestrator alignment

Use during **gate 10 (`verification`)** when interpreting **Kover** XML/HTML, thresholds, or package exclusions — in line with **`verify_verification.sh`**, **`walkthrough.md`**, and env documented in **`task.md` → Gate trace** (**`KOVER_*`**, **`GRADLE_KOVER_TASK`**). Pair with **coverage-verification** and **traceability-matrix**.

Full gate ↔ skill map: **[UNIT-TEST-SKILL-MAP.md](../workflow-orchestrator/references/UNIT-TEST-SKILL-MAP.md)**.

## How It Works

1. **Define** coverage requirements (e.g. line 90%+, branch 90%+) and ensure the build enforces them.
2. **Generate** reports with the project's tool (e.g. **`./gradlew koverXmlReport`**) and interpret the HTML/XML/CSV output.
3. **Use** the scripts in `scripts/` when you need to find coverage for a specific package or class (see Available scripts below).

## Available scripts

- **`scripts/check_package_coverage.py`** — Check coverage for a package path (e.g. `com/mycompany/feature/viewmodel`).
- **`scripts/find_class_coverage.py`** — Find coverage for a specific class name (e.g. `MyBusinessDelegate`).
- **`scripts/find_low_coverage.py`** — List classes or packages below a given coverage threshold (e.g. 80).
- **`scripts/generate_coverage_report.py`** — Generate coverage report (run with Python 3; see `--help` for usage).

Run scripts with Python 3; use each script's `--help` for details.

**When to load which file**: Use this `SKILL.md` for workflow and **scripts/** index. Load **[references/COVERAGE-DETAIL.md](references/COVERAGE-DETAIL.md)** when interpreting Kover metrics, HTML/XML reports, thresholds, and analysis steps.

## Coverage requirements (summary)

- Typical targets: high line/branch/method coverage; tune per project.
- Prefer **branch** coverage for decision quality.

## Detailed guide

**[references/COVERAGE-DETAIL.md](references/COVERAGE-DETAIL.md)** — thresholds, report layout, analysis process, troubleshooting.
