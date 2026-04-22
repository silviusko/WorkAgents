---
name: android-ui-verification
description: "Optional add-on: full automated UI verification (Compose UI tests, screenshot/Paparazzi, or androidTest). Does NOT change default verify_verification.sh DoD. Trigger for: UI coverage, Compose test, screenshot test, optional gate 12b."
license: Proprietary
compatibility: Android DDD; use after gate verification when product requires UI proof without Manual matrix rows.
metadata:
  author: Luke Kao
  version: "1.3"
  pattern: tool-wrapper
  domain: android-ddd
---

# Android DDD — UI verification (optional, not default DoD)

This skill is an **optional extension** to **workflow-orchestrator** **Step 12b**. It does **not** modify **`verify_verification.sh`** success criteria by default.

## When to Use

- Product or compliance asks for **automated** proof of navigation, cold start, or critical Composables.
- Team chooses **one** stack: **Compose UI tests** (`composeTest`), **Paparazzi** / screenshot tests, and/or **`androidTest`** instrumentation.

**Compose JVM unit tests / `collectAsStateWithLifecycle`**: lifecycle and `LocalLifecycleOwner` requirements for **Step 1–12** (default DoD) live in **android-layer-implementation** (**references/TDD-GATES.md**, presentation layer), not only in this optional Step 12b skill.

**When to load which file**: This `SKILL.md` is sufficient for optional Step **12b** policy and matrix examples; load **traceability-matrix** / **coverage-verification** when tightening matrix or walkthrough rules.

## Policy

- **No `Manual` in verification matrix**: map UI journeys to **Auto** (test class in **Test** column) or **Waiver** with **Owner**, **Expiry**, **Reason** on the same row.
- Document the exact Gradle invocation in **`walkthrough.md`** (fenced `./gradlew …`), e.g. `./gradlew :feature:foo:connectedDebugAndroidTest` or `:feature:foo:verifyPaparazziDebug`.
- Prefer **feature-module** targets so CI can run UI jobs separately from JVM unit tests.

## Suggested matrix rows

| BDD ID | Scenario | Test | Type | Contract |
|--------|----------|------|------|----------|
| SC-… | Critical path … | `CityPickerUiTest` | Auto | … |

Enable stricter traceability with **`MATRIX_VERIFY_TEST_CLASS=1`** on **`verify_verification_matrix_auto.sh`** when test classes must exist (see **traceability-matrix**).

## Diagnostic Artifacts

When UI verifications fail, do not rely solely on Gradle output. Collect the following native artifacts:
- **Test Reports**: Check `build/reports/androidTests/` or `build/reports/paparazzi/` for detailed HTML reports and screenshots.
- **Logcat**: Run `adb logcat -d` to identify runtime crashes (e.g., `FATAL EXCEPTION`, `LocalLifecycleOwner not present`).
- **Screen Captures**: Use `adb shell screencap -p /sdcard/failure.png` to capture the current state if an emulator is running.

## Relation to orchestrator

- **Steps 1–12** unchanged.
- **Step 12b**: run your UI Gradle task **after** **`verify_verification.sh`** passes; record results in **walkthrough** and matrix. If a test fails, provide the **Test Report path** and **Logcat snippet** in the failure analysis. Do not mark **Step 12** failed if only optional UI tasks fail — treat as a separate CI job unless the team adopts 12b as mandatory via ADR.

## Contract (Input / Output / Evidence)

### Input
- Feature slug.
- Team decision that optional UI full-auto verification (10b) is enabled.

### Output
- UI automation evidence (Compose UI / screenshot / androidTest) recorded in walkthrough and matrix.

### Evidence
- The selected UI Gradle task(s) pass.
- Corresponding matrix rows are `Auto` or approved `Waiver`.
- Gate 10 (`verification`) remains the default DoD gate unless ADR upgrades 10b to mandatory.
