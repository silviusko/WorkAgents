---
name: workflow-orchestrator
description: "DDD Android feature orchestrator ROUTER. Uses progressive disclosure. Do not read this whole skill at once; switch to the correct phase reference (Planning, Execution, or Verification)."
license: Proprietary
compatibility: Android DDD; semantic scripts verify_problem_frames.sh … verify_verification.sh;
metadata:
  author: Luke Kao
  version: "6.0"
  pattern: progressive-router
  domain: android-ddd
  steps: "10"
---

# Android DDD Orchestrator (Router)

Welcome to the **Harness Engineering Orchestrator**. To prevent context bloat and token exhaustion, this monolithic manual has been decomposed into progressive micro-skills.

Depending on the current feature phase, you **MUST** load and read the corresponding file before proceeding:

## 🧭 1. Are you researching or defining the feature?
Load **[references/ORCHESTRATOR_PLANNING.md](references/ORCHESTRATOR_PLANNING.md)**.
- **Gates 1 to 4**: Problem Frames, Event Storming, Context Spec (BDD), and Task Planning.
- *Includes the required HALT constraint before coding.*

## ⚙️ 2. Are you writing Kotlin code for the layers?
Load **[references/ORCHESTRATOR_EXECUTION.md](references/ORCHESTRATOR_EXECUTION.md)**.
- **Gates 5 to 7**: Domain, Data, Presentation implementations.
- *Includes rules for Gradle pinning, Layer sequences, and Hard Sprints.*

## 🛡️ 3. Are you reviewing quality, testing, or finalizing?
Load **[references/ORCHESTRATOR_VERIFICATION.md](references/ORCHESTRATOR_VERIFICATION.md)**.
- **Gates 8 to 10**: Code Review, QA (test register + UI tests), and Final Coverage Verification.

## 📜 4. Need cross-cutting rules?
Load **[references/ORCHESTRATOR_POLICIES.md](references/ORCHESTRATOR_POLICIES.md)** for:
- Git Commit boundaries (One commit per gate).
- Session checkpoints / Resume state.
- Remediation loops.

## 🗺️ 5. What Agent to use?
Refer to **[references/AGENTS.md](references/AGENTS.md)** to find the explicit subagent prompt (Planner, Layer Implementer, Code Reviewer, Remediator, Gardener, etc.) needed for your executing gate.

---
> **Zero-Config Script Execution**: 
> Run verification scripts from the `$SKILLS_ROOT` path directly (`bash ~/.agents/skills/android-ddd-*/scripts/verify_<gate>.sh <feature>`) to keep the target repo clean, unless `scripts/` exists locally. 
> To check your JSON status: `cat document/<feature>/phase_verification.json`
