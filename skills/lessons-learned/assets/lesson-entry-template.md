# LESSONS_LEARNED entry template

Append to `document/LESSONS_LEARNED.md` (or project convention).

```markdown
## YYYY-MM-DD — <short title>

| Field | Content |
|-------|---------|
| **Phase** | 1–12 or Retrospective |
| **Symptom** | One sentence: what went wrong or was missing |
| **Root cause** | e.g. unclear spec, weak DBC, skipped phase, flaky tests, tooling |
| **Actionable rule** | Imperative: what agents MUST do next time |
```

Optional **Evidence**: PR, test class, `verification_matrix` row, `document/<feature>/phase_verification.json` gate id.
