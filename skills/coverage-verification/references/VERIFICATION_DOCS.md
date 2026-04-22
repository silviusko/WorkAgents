# Coverage Verification — Documentation Standards

Requirements for the Verification Matrix and Walkthrough documents.

## Verification Matrix

- **Path**: `document/<feature>/verification_matrix.md`
- **Format**: `BDD ID | Scenario | Test (class#method) | Type | Contract`
- **Policy**:
    - **No `Manual` types**. All tests must be `Auto` or `Waiver`.
    - **Waivers**: MUST include `Owner`, `Expiry`, and `Reason` in the same row.
- **Auto Validation**: `verify_verification_matrix_auto.sh` enforces these rules.

## Walkthrough

- **Path**: `walkthrough.md`
- **Purpose**: Machine-readable evidence of feature correctness.
- **Requirements**:
    - MUST include a fenced code block with the `./gradlew` command used for CI.
    - MUST NOT include human-QA markers (e.g. "tap button", "manual steps").
- **Auto Validation**: `verify_walkthrough_auto.sh` enforces these rules.

## Synchronization (task.md)

`verify_task_md_tdd_sync.sh` ensures that all Domain, Data, and Presentation layers in `task.md` are marked as **Done ☑** or have a **Waiver:**.
