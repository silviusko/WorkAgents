# Manual QA sign-off (when not using full instrumented automation)

Use when **Phase 0** chose **手動測試簽核** (see [GREENFIELD-INTAKE.md](../workflow-orchestrator/references/GREENFIELD-INTAKE.md)) or when **`VERIFY_QA_INSTRUMENTED=0`** + **`COMPOSE_UI_TESTS_PASSED=1`** is used for CI-only bypass after instrumented ran elsewhere.

## Machine-checkable minimum (verify_qa.sh)

- **`document/<feature>/test_case_register.md`** with **Business rules**, **Edge cases**, **Critical path** sections (`##` headings).
- **Without Compose UI tests** in `androidTest`: one line exactly **`MANUAL_QA_ALL_PASSED=1`** in the register (honor system — script does not verify that a human ran the cases).
- **With Compose tests but skipping Gradle instrumented in this invocation**: **`COMPOSE_UI_TESTS_PASSED=1`** in the register (per **android-qa** `SKILL.md`).

## Auditable evidence (team policy — optional but recommended)

`verify_qa.sh` does **not** validate these; add them if your org needs traceability:

| Field | Example |
|-------|---------|
| **Date** | `YYYY-MM-DD` in a `## Manual QA sign-off` subsection or `qa_signoff.md` next to the register |
| **Owner** | Name or account |
| **Evidence** | Link to CI job (instrumented on another runner), Test Lab, screenshot path, or ticket ID |

Keep **human** steps **out** of **`walkthrough.md`** (see **coverage-verification** `verify_walkthrough_auto.sh` — it forbids device-manual-phrasing patterns). If you must document device steps for humans, use **`test_case_register.md`**, **`qa_signoff.md`**, or **`document/<feature>/`**, not the machine-oriented walkthrough.

## Relation to walkthrough_auto

- **`walkthrough.md`** — CI commands, env, coverage paths only.
- **Manual QA narrative** — register / sign-off file, **not** walkthrough (avoids failing `verify_walkthrough_auto.sh`).
