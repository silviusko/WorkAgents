# Traceability matrix — review checklist

Use when **authoring or reviewing** `document/<feature>/verification_matrix.md` and `task.md` alignment.

## Errors (must fix)

- [ ] Any **Type** column value is **`Manual`** (forbidden).
- [ ] **Waiver** row missing **Owner**, **Expiry**, or **Reason** on the same row (substring match).
- [ ] **Waiver** only in matrix **or** only in `task.md` Notes — must be **bidirectional** with same BDD/component anchor.
- [ ] **Auto** row **Test** column does not resolve to a real test anchor when `MATRIX_VERIFY_TEST_CLASS=1` is enabled.

## Warnings (should fix)

- [ ] **Test** column and **task.md Component** name drift (misleading labels vs actual `*Test` class).
- [ ] **SC-EDGE-*** scenarios mapped to Waiver without trying MockWebServer / fakes first.
- [ ] **walkthrough.md** missing fenced `./gradlew` aligned with matrix **Auto** tests.

## Info (nice to have)

- [ ] BDD ID referenced in test KDoc or method name.
- [ ] CI documents `GRADLE_DOMAIN_TASK` / `GRADLE_DATA_TASK` / `GRADLE_PRES_TASK` per orchestrator.
