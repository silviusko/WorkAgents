# Feature Planning — Implementation Plan Specification

Standards for creating the `implementation_plan.md` artifact.

## File Location
`document/<feature>/implementation_plan.md`

## Structure Rules

- **Layer Order**: Domain → Data (+ Hilt Modules) → orchestration Use Cases → Presentation.
- **CA (Clean Architecture) Rules**: 
    - ViewModels MUST only call Use Cases (never repositories).
    - New data requirements = new/extended Use Case.
- **Traceability**: Every component must link to BDD ID(s) and contract references.
- **MVP Scope**: Define the first-ship boundary clearly.

## Template
Use the official template from **[assets/implementation-plan-template.md](../assets/implementation-plan-template.md)**.
