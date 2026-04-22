# Event storming — `{{feature}}`

> Copy to `document/event_storming_{{feature}}.md`. Fill every section; domain events have **no minimum count** — reflect requirements only.

## Domain events (orange)

- `PastTenseEventOne` — …
- …

## Commands, actors, external systems

| Command | Actor | Triggers event(s) | Compensation / Revert | External system(s) |
|---------|-------|-------------------|----------------------|---------------------|
| … | … | … | … | … |

## Policies (lilac)

- When `SomeEvent`, then `SomeCommand` — …

## Aggregates and read models

| Aggregate | Commands / events | Read model | Notes |
|-----------|-------------------|------------|-------|
| … | … | … | … |

## UI (white)

| Screen / entry | Commands | Read models shown |
|----------------|----------|-------------------|
| … | … | … |

## Bounded contexts

- **Context A**: …
- **Boundaries / integration**: …

## Saga / cross-context (Mandatory if distributed)

- **Saga Name**: …
- **Compensation Path**: [Describe what happens when a step fails]
- **Orchestrator**: …

## Hotspots (optional)

- …

## Sticky → Android mapping

| Sticky (color) | Android mapping |
|----------------|-----------------|
| Domain Event | … |
| Command | … |
| … | … |
