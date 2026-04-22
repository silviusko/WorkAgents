# Gate verification record and script contract

## Record path and format

- **Path**: `document/<feature>/phase_verification.json` (or project `VERIFY_DIR` when scripts export it). See [PROJECT_DOC_LAYOUT.md](PROJECT_DOC_LAYOUT.md).
- **Schema**: Root has `feature` (string) and `phases` (object). Each key is a **gate id** (stable string), not a sequence number. Canonical gate ids:

| Gate id | Meaning |
|---------|---------|
| `problem_frames` | Problem Frames + RBF artifact |
| `event_storming` | Event Storming artifact |
| `context_spec` | Pattern Language + BDD + DBC |
| `planning` | Implementation plan + task.md |
| `domain` | Domain layer complete (tests pass) |
| `data` | Data layer complete (requires `domain` passed) |
| `presentation` | Presentation layer complete (requires `data` passed) |
| `code_review` | Human-led review artifact (ANR/crash prevention + Clean Architecture); requires `presentation` passed |
| `qa` | Test case register + instrumented (or CI sign-off) or `qa_closure` manual; requires `code_review` passed |
| `verification` | Matrix, walkthrough, coverage, etc. (orchestrator: after **`qa`**) |

## Orchestrator canonical order (10 gates)

Single dependency chain for **workflow-orchestrator** (see `SKILL.md` gate table):

1. `problem_frames`
2. `event_storming`
3. `context_spec`
4. `planning`
5. `domain`
6. `data`
7. `presentation`
8. `code_review`
9. `qa`
10. `verification`

**Tail:** `presentation` → `code_review` → `qa` → `verification` (no reordering within this tail for the default orchestrator run).

**Git (orchestrator policy):** Prefer **one commit per gate** after each **`verify_<gate>.sh`** passes. If that is **not** possible, document **Commit boundaries (audit)** in **`document/<feature>/session_checkpoint.md`** (intended vs actual commits) — see **workflow-orchestrator** `SKILL.md` → **Commit hygiene**.

**Value** per gate:

```json
{
  "status": "passed",
  "timestamp": "2025-03-19T10:00:00Z",
  "checks": [
    { "id": "file_exists", "passed": true, "detail": "..." }
  ],
  "command": "verify_event_storming.sh weather"
}
```

## Ordered flow

The **orchestrator** owns the ordered list of gates (which step comes first) — see **Orchestrator canonical order (10 gates)** above. The JSON file only stores the **last result per gate id**. Reordering the flow does not require renaming scripts.

## Legacy keys (migration)

Older projects may use **RED/GREEN** gate ids (`domain_red`, `domain_green`, …) or numeric keys. Migrate to **`domain`**, **`data`**, **`presentation`** and run the new **`verify_<layer>.sh`** scripts.

| Legacy gate id | Replacement |
|----------------|---------------|
| `domain_red`, `domain_green` | `domain` |
| `data_red`, `data_green` | `data` |
| `presentation_red`, `presentation_green` | `presentation` |
| `refactor` | *(removed as gate; full test pass is part of `verification`)* |

Legacy numeric keys (historic):

| Old key | Gate id |
|---------|---------|
| `"1"` | `event_storming` |
| `"2"` | `context_spec` |
| `"3"` | `planning` |
| `"4"`–`"5"` | use **`domain`** |
| `"6"`–`"7"` | use **`data`** |
| `"8"`–`"9"` | use **`presentation`** |
| `"10"` | *(refactor — superseded)* |
| `"11"` | `verification` |

After migration, add `problem_frames` by producing `document/<feature>/problem_frames.md` and running `verify_problem_frames.sh`. New work should use the **10** semantic gate ids (**`code_review`**, **`qa`** are first-class keys between **`presentation`** and **`verification`**).

## Script contract

- **Location**: Each script lives in the **corresponding skill's `scripts/` directory** (e.g. `event-storming/scripts/verify_event_storming.sh`).
- **Naming**: Use **semantic names** (`verify_<gate>.sh`), not `verify_phaseN.sh`, so inserting gates does not force renames.
- **Invocation**: From **project root**: `bash <skill-root>/android-ddd-<skill>/scripts/verify_<gate>.sh <feature> [project_root]`. Second arg optional; default is current directory.
- **Exit**: 0 only when all DoD checks pass; non-zero otherwise.
- **Output**: One-line JSON to stdout, e.g. `{"gate":"domain","status":"passed","checks":["..."]}`. Progress or errors to stderr.
- **--help**: All scripts accept `--help` or `-h` and print usage then exit 0.
- **Side effect**: Script updates `document/<feature>/phase_verification.json` for **one gate key** only; other gates unchanged.
- **Orchestrator**: After running the script, read the JSON and require `phases[<gate_id>].status == "passed"` to advance.

## Gate dependencies (enforced in scripts)

**Full chain (layer + review + QA + verification):**

- `verify_data.sh` requires `phases.domain.status == passed`
- `verify_presentation.sh` requires `phases.data.status == passed`
- `verify_code_review.sh` requires `phases.presentation.status == passed`
- `verify_qa.sh` requires `phases.code_review.status == passed`
- `verify_verification.sh` — **orchestrator / default product flow:** run **after** **`qa`** has passed (same order as **`code_review` → `qa` → `verification`** above). Individual repos may relax checks via env (below).

**Optional strictness (legacy / repo-tunable):**

- `verify_verification.sh` may require `phases.code_review.status == passed` when **`VERIFY_VERIFICATION_REQUIRES_CODE_REVIEW=1`** (default **off**)
- `verify_verification.sh` may require `phases.qa.status == passed` when **`VERIFY_VERIFICATION_REQUIRES_QA=1`** (default **off**)

**Orchestrator (gates 1–10):** Recommend **`VERIFY_VERIFICATION_REQUIRES_QA=1`** so gate **`verification`** cannot pass if gate **`qa`** is missing or not **passed** in JSON (enforces **9 → 10** order in machine checks). Optionally set **`VERIFY_VERIFICATION_REQUIRES_CODE_REVIEW=1`** for the same pattern on **`code_review`**. Document exports in **`walkthrough.md`** / CI; see **coverage-verification** → *Orchestrator: strict gate 9 → gate 10*.
