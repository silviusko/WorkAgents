# Android DDD Failure Playbook

This playbook lists common gate failures and the fastest recovery path.

## 1) Gate script failed (`verify_<gate>.sh` exit non-zero)

- Confirm current gate and command from `task.md` Gate trace.
- Re-run the same command once to rule out transient environment errors.
- Read stderr checks, fix only the failed checks, and rerun.
- Advance only after JSON shows `phases["<gate_id>"].status == "passed"`.

## 2) `phase_verification.json` not passed after a successful run

- Verify you are reading the correct feature path: `document/<feature>/phase_verification.json`.
- Confirm gate id key is correct (`problem_frames`, `event_storming`, etc.).
- Re-run the gate verifier from project root.
- If still inconsistent, stop and investigate script path resolution (`scripts/` vs `$SKILLS_ROOT`).

## 3) Presentation gate false negatives with scoped tests

- Set explicit `GRADLE_PRES_TASK` from `task.md` Gate trace before `verify_presentation.sh`.
- If using `--tests`, avoid fallback whole-project `test` resolution.
- Re-run `verify_presentation.sh` with the pinned task.

## 4) QA gate blocked due to no emulator/device

- If Phase 0 selected automated QA, keep `VERIFY_QA_INSTRUMENTED=1`.
- Record blocker and pending commands in `document/<feature>/session_checkpoint.md`.
- Resume once device/emulator is available.
- Use manual closure only when the team explicitly chose `qa_closure: "manual"`.

## 5) Coverage gate fails due to wrong Kover XML path

- For app-only projects, set `KOVER_XML_GLOB=app/build/reports/kover/report.xml`.
- Ensure `GRADLE_KOVER_TASK` matches the path-producing task.
- Keep thresholds on by default; avoid `VERIFY_COVERAGE_THRESHOLD=0` unless documented waiver is approved.

## 6) Repeated failures on the same gate

- Stop and investigate. Identify and document the root cause in `session_checkpoint.md`.
- Capture the adjustment and exact resume command.
- Resume from the failed gate only; do not skip forward.

## Required evidence before reporting recovery

- Exact command executed.
- Exit code.
- JSON gate status (`passed`).
- Artifact path touched.

