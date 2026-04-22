# Project document layout (`document/<feature>/`)

When the user chooses **requirement change (same project)** in **Phase 0** ([GREENFIELD-INTAKE.md](GREENFIELD-INTAKE.md)), **keep** the existing `document/<feature>/`; only **incremental** edits.

Gate scripts resolve artifacts under **`$PROJECT_ROOT/document/<feature>/`** using **stable filenames** (no `_<feature>` postfix in the filename; the slug appears only as the folder name), for example:

- `document/<feature>/problem_frames.md`
- `document/<feature>/phase_verification.json`
- `document/<feature>/test_case_register.md`
- `document/<feature>/code_review.md`
- etc.

The **`[feature]`** CLI argument must match the folder name (`document/<feature>/`).

## Compatibility with verify scripts

- **`VERIFY_DIR`**: Scripts set `VERIFY_DIR` to `document/<feature>/` via `lib_verify_env.sh` (see repo `scripts/`). Avoid duplicating JSON or markdown outside that folder unless the repo documents an explicit exception.

## Relationship to orchestrator

The **`[feature]`** token is the slice / product identifier for **`document/<feature>/phase_verification.json`** and for all `verify_<gate>.sh <feature>` invocations.

**Unit tests vs gates**: See **[UNIT-TEST-SKILL-MAP.md](UNIT-TEST-SKILL-MAP.md)** for which testing skills apply at gates **5–7** and **10**.
