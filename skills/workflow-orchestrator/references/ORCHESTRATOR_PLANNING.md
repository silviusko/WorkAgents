# Orchestrator Phase 1: Planning (Gates 1–4)

This document contains the execution rules for **Gates 1 to 4** of the Android DDD Orchestrator. 

## Gate Order & Verification

| Step | Name | Skill | Verification script |
|------|------|---------|---------------------|
| 1 | Problem Frames + RBF | problem-frames | `verify_problem_frames.sh [feature]` |
| 2 | Event Storming | event-storming | `verify_event_storming.sh [feature]` |
| 3 | Pattern Language + BDD | bdd-specification | `verify_context_spec.sh [feature]` |
| 4 | Planning | feature-planning | `verify_planning.sh [feature]` |

## Behavior
- **Phase 0 (Intake)**: Before Gate 1, you must determine if this is a New Feature (A) or Requirement Change (B) using `references/GREENFIELD-INTAKE.md`.
- **Option B (Requirement Change)**: Gates 1–4 **must** be executed incrementally under the existing `document/<feature>/`. **No exceptions:** no skipping via ADR, task.md Waiver, or “code-only” changes.
- **Planner Handoff**: The **Feature Planner** agent handles this phase. Once Gate 4 is verified successfully, execution must halt for a **human review** of `task.md`. Do not proceed to Gate 5 (Domain) automatically.
