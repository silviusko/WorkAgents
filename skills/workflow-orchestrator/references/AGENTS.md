# Agent prompts for Android DDD (provider-agnostic)

**Canonical source** for prompt files is **`agents/*.md`** at the repository root. **`./scripts/setup.sh --with-agents`** (with **`--providers`**) installs symlinks to:

- **`.agent/agents/`** — generic; paste into any host or docs that reference this path.
- **`.cursor/agents/`** — when **`cursor`** is in `--providers` (Cursor discovers agents here).
- **`.claude/agents/`** — when **`claude-code`** is in `--providers` ([Claude Code project agents](https://code.claude.com/docs/en/agents)).

**Project-local** agent / delegated-session prompts are the same Markdown under those paths. Any host that supports **custom agents**, **agents**, or **pasted system prompts** can load these files; they are **not** tied to a single vendor UI.

They follow the same idea as workflow libraries that use **fresh context + explicit handoff** (focused system prompt + structured inputs), and are **bound to the Workflow Orchestrator** and **`document/<feature>/`** artifacts.

## When to use which file

| File under `.agent/agents/` | Workflow role | Orchestrator use |
|-----------------------------|---------------|------------------|
| **android-layer-implementer.md** | Single-task **implementer** | **Gates 5–7**: one layer per invocation; pass **feature slug**, **pinned Gradle task**, and **`task.md` rows** |
| **unit-test-reviewer.md** | Test-focused **reviewer** | After JVM tests for a layer, before **`verify_*`**: **unit-test-writing-standards** + **TDD-GATES.md** |
| **gate-artifact-reviewer.md** | **Spec / artifact reviewer** | **Gates 1–4**: markdown artifacts vs **`verify_*.sh`** expectations |
| **android-code-reviewer.md** | **Code reviewer** (diff-based) | **Gate 8**: ANR/crash + Clean Architecture; supply **BASE_SHA / HEAD_SHA** and **`document/<feature>/`** paths |
| **android-qa-runner.md** (optional) | **QA gate** helper | **Gate 9**: **android-qa**, `verify_qa.sh` alignment |
| **coverage-verification-reviewer.md** (optional) | **Verification gate** helper | **Gate 10**: **coverage-verification**, matrix / coverage / traceability |
| **doc-gardener.md** | **Garden/Closure agent** | **Gate 11**: Reducing entropy, formalizing ADRs, and final cleanup |

## Dispatch checklist (orchestrator / lead session)

1. **Do not** paste full session history. Include only: **feature name**, **current gate**, **file paths**, **relevant `task.md` excerpt**, **commands already run**.
2. **Commit-then-Review**: The Implementer Subagent MUST perform a `git commit` immediately upon completion of its task (e.g., successful surgery). The Reviewer Subagent then evaluates the results based on this commit.
3. After **android-code-reviewer**, merge findings into **`document/<feature>/code_review.md`** (human sign-off / **`CODEREVIEW_PASS`** still per **android-code-review**).
4. For strict test-first discipline on critical paths, use your environment’s **test-driven-development**-style skill or checklist before claiming green.
5. After **`verify_<gate>.sh` exits 0** and **`phase_verification.json`** shows that gate **passed**: Ensure the final state is committed. **Stage only** files touched for **this gate** (artifacts + JSON slice for that gate; **`task.md`** updates if they belong to this gate only), then **`git commit`** with a [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/) message — **`type(feature-scope): short imperative description`**, optional body/footers; **`!`** or **`BREAKING CHANGE:`** for breaking changes. **One commit per gate** so each gate can be reverted independently. See **workflow-orchestrator** `SKILL.md` for a **gate → example title** table.
5. Do **not** mix gate 5 and gate 6 in one commit unless the team has an explicit ADR; default is **strictly one commit per passed gate**. If impossible, add **Commit boundaries (audit)** to **`session_checkpoint.md`** per **workflow-orchestrator** `SKILL.md`.

## Related repo docs

- **Gate order**: **workflow-orchestrator** `SKILL.md`
- **Unit test ↔ gate map**: **[UNIT-TEST-SKILL-MAP.md](UNIT-TEST-SKILL-MAP.md)**
