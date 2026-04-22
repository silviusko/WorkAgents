# Verification gate — review checklist

Use when **authoring or reviewing** gate `verification` artifacts (`verification_matrix`, `walkthrough.md`, coverage, `task.md`).

## Errors (must fix)

- [ ] **Kover Gradle `classes` excludes** include **hand-written** production types (e.g. `*RepositoryImpl*`, `*UseCase*`, domain models) to pass threshold — **forbidden**; only **generated** code (Room/Hilt/Dagger/BuildConfig patterns) or **ADR + Owner/Expiry/Reason** for an exception. Prefer **`KOVER_EXCLUDE_PACKAGE_PREFIXES`** for whole packages (e.g. `dto` / `presentation`) when policy allows.
- [ ] Tests not run **twice** with identical pass result (when required by `verify_verification.sh`).
- [ ] **Synthetic RED** placeholders present (`fail("RED gate…")`, `*RedGatePlaceholder*`, etc.) and ban script not waived with ADR + Owner/Expiry/Reason + walkthrough link.
- [ ] **verification_matrix** missing required columns or **Manual** type present.
- [ ] **Waiver** rows missing Owner/Expiry/Reason.
- [ ] **`VERIFY_COVERAGE_THRESHOLD=0`** or **`COVERAGE_THRESHOLD_SOFT=1`** without ADR + Owner/Expiry/Reason + walkthrough reference.
- [ ] **task.md** Domain/Data/Presentation rows missing **Done ☑** without **`Waiver:`** in Notes (when script enforces).

## Warnings (should fix)

- [ ] **`KOVER_EXCLUDE_PACKAGE_PREFIXES`** not mirrored between shell/CI and **walkthrough.md** (scheme A).
- [ ] **App-only** repo without **`KOVER_XML_GLOB`** baseline documented when threshold is used.
- [ ] **Flaky** tests not investigated before closing feature.

## Info (nice to have)

- [ ] **`$VERIFY_DIR/kover_coverage_report.md`** (or **`document/<feature>/`**) linked from walkthrough — **`verify_kover_threshold.sh`** output (merged metrics + class gaps + technical notes).
- [ ] **`coverage_threshold_runs.md`** (under **`$VERIFY_DIR`** or legacy **`coverage_threshold_runs.md`**) present when supplement loop ran.
- [ ] **`lessons_learned.md`** (or legacy **`LESSONS_LEARNED.md`**) sections include Phase/Symptom/Root cause/Actionable rule when file exists.
