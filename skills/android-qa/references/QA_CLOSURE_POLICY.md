# Android QA — Closure & Instrumented Policy

Rules for closing the QA gate using automated instrumented tests or manual sign-off.

## QA Closure Modes (`qa_config.json`)

| Mode | Behavior |
|------|----------|
| **`automated`** (Default) | Runs Gradle instrumented task (`androidTest`). Requires all tests to pass. |
| **`manual`** | Skips automated instrumented check. Requires `MANUAL_QA_ALL_PASSED=1` in register. |

## Instrumented Task Resolution

When `qa_closure` is `automated` and `VERIFY_QA_INSTRUMENTED=1`, the script resolves the task in this order:
1. `GRADLE_QA_INSTRUMENTED_TASK` (Environment variable)
2. `instrumented_task` (Field in `qa_config.json`)
3. `:app:connectedDebugAndroidTest` (Default fallback)

## Skip & Sign-off Markers

If local instrumented runs are skipped (e.g. CI already ran them), use these markers in `test_case_register.md`:
- **`COMPOSE_UI_TESTS_PASSED=1`**: For Compose-based UI tests.
- **`INSTRUMENTED_SUITE_PASSED=1`**: For non-Compose or full suite.
- **`MANUAL_QA_ALL_PASSED=1`**: Mandatory if mode is `manual`.

## Blocker Handling

If no device or emulator is available:
1.  Do NOT silently skip with env vars.
2.  List the required tests as **Blockers**.
3.  Update `session_checkpoint.md` for continuation on a device-enabled station.

## Diagnostic Capabilities

When instrumented tests fail, prioritize native diagnostics:
- **Test Reports**: Open `app/build/reports/androidTests/connected/index.html` to view failure stack traces and per-test logs.
- **Logcat**: Capture `adb logcat -d > failure_log.txt` during or immediately after a test failure to identify race conditions or system-level crashes.
- **Screenshots**: If tests use `takeScreenshot()` or Paparazzi, check `build/reports/paparazzi/` or device `/sdcard/` for visual evidence of layout issues.
