# WorkAgents

Agent **skills** (`skills/`), **agent** prompts (`agents/`), and Cursor **rules** (`rules/`) live in this repository as the canonical source.

## Installation

Install into tool-specific paths (for example `.agents/skills`, `.agent/agents`, `.cursor/rules` when using Cursor) using the provided setup script.

```bash
# Quick start for Cursor (Project Scope)
./scripts/setup.sh -y --scope project --with-agents --with-rules
```

For more options (global install, other providers like Claude Code, etc.), see [docs/ai-setup.md](docs/ai-setup.md) or run `./scripts/setup.sh -h`.

## Workflow

This repository implements a **10-Gate Android DDD Workflow**. The workflow is orchestrated by the `workflow-orchestrator` skill and executed by specialized agents.

### Phase 0: Setup & Initialization
**Primary Agent:** `project-initializer.md`
**Goal:** Bootstrap the project environment and baseline.
- **Actions:** Generates `init.sh`, scaffolds `document/` directories, and prepares the session state.

### Phase 1: Planning (Gates 1–4)
**Primary Agent:** `feature-planner.md`
**Support Agent:** `gate-artifact-reviewer.md`
**Goal:** Define requirements and architecture before writing any code.

| Gate | Name | Skill | Verification Script |
| :--- | :--- | :--- | :--- |
| **1** | Problem Frames | `problem-frames` | `verify_problem_frames.sh` |
| **2** | Event Storming | `event-storming` | `verify_event_storming.sh` |
| **3** | BDD Spec | `bdd-specification` | `verify_context_spec.sh` |
| **4** | Task Planning | `feature-planning` | `verify_planning.sh` |

> **Handoff:** After Gate 4, stop for human review of the generated `task.md`.

### Phase 2: Execution (Gates 5–7)
**Primary Agent:** `android-layer-implementer.md`
**Review Agent:** `unit-test-reviewer.md`
**Goal:** TDD-based implementation of Clean Architecture layers.

| Gate | Name | Skill | Verification Script |
| :--- | :--- | :--- | :--- |
| **5** | Domain Layer | `android-layer-implementation` | `verify_domain.sh` |
| **6** | Data Layer | `android-layer-implementation` | `verify_data.sh` |
| **7** | Presentation | `android-layer-implementation` | `verify_presentation.sh` |

- **Rules:** Strictly `Domain` → `Data` → `Presentation`.
- **Review:** Use `unit-test-reviewer.md` with `unit-test-writing-standards` after each layer.

### Phase 3: Verification (Gates 8–10)
**Agents:** `android-code-reviewer.md`, `android-qa-runner.md`, `coverage-verification-reviewer.md`
**Goal:** Quality assurance, code review, and final coverage verification.

| Gate | Name | Skill | Verification Script |
| :--- | :--- | :--- | :--- |
| **8** | Code Review | `android-code-review` | `verify_code_review.sh` |
| **9** | QA | `android-qa` | `verify_qa.sh` |
| **10** | Final Verification| `coverage-verification` | `verify_verification.sh` |

---

## Utility Skills & Agents

These tools support the workflow during remediation, maintenance, or specialized development tasks.

### 🛡️ Remediation & Unblocking
- **`remediator.md`**: Automatically fixes issues flagged by verification scripts or code reviews.

### 🧪 Advanced Testing & Standards
- **`unit-test-writing-standards`**: Mandatory rules for writing high-quality AAA tests.
- **`mockk-testing` & `coroutine-testing`**: Deep knowledge for mocking and async testing in Kotlin.
- **`test-data-builder-pattern`**: Strategy for simplifying complex test data creation.

### 🔍 Diagnostics & Maintenance
- **`observability`**: Tools for log analysis, memory leak detection, and performance profiling.
- **`doc-gardener.md`**: Background agent to reduce documentation entropy and boilerplate.
- **`traceability-matrix`**: Ensures BDD requirements are mapped to automated tests.
- **`lessons-learned`**: Repository for capturing team wisdom from past errors.

### 🛠️ Toolkit Development
- **`agent-skill-creation`**: Standards for creating new skills in this repository.

## How to Start Using

Once installed, you can trigger these capabilities in your AI assistant:

### 🛠️ Using Skills (Agentic Actions)

Skills provide specialized knowledge and tools.

- **Gemini CLI / Antigravity**: Use the `activate_skill` tool with the skill name (e.g., `activate_skill("workflow-orchestrator")`).
- **Cursor / Claude Code**: Rules are automatically active if linked to `.cursor/rules/` or `.claude/rules/`. For specific skill instructions, you can reference the `SKILL.md` file directly (e.g., `@SKILL.md` in Cursor).

### 🤖 Using Agents (Role-based Prompts)

Agents are specialized personas for specific tasks.

- **Cursor**: If using `.cursor/agents/`, you can select them from the agent dropdown or reference them via `@agent-name.md`.
- **Claude Code**: Reference them using the agent protocol or by reading the prompt file into context.
- **Manual**: You can always copy-paste the content of `agents/*.md` into your system prompt or a new chat session to "boot" that specific agent persona.

> **Note:** This workflow uses symlinks to keep your tool-specific paths in sync with this repository. It does **not** use `npx skills`.
