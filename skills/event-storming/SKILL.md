---
name: event-storming
description: "Gate event_storming — Event Storming. Produces document/<feature>/event_storming.md. DoD via scripts/verify_event_storming.sh. Trigger for: event storming, domain events, bounded context, DDD discovery."
license: Proprietary
compatibility: Android DDD flow; after problem-frames; input for bdd-specification.
metadata:
  author: Luke Kao
  version: "2.2"
  pattern: pipeline + generator
  domain: android-ddd
---

# Android DDD Discovery (Gate `event_storming`)

Produces the Event Storming artifact for a feature. **Domain events**: Facts that have already happened. **DoD is not checked manually**: the **orchestrator** runs `scripts/verify_event_storming.sh [feature]`.

## When to Use This Skill

- Event Storming gate in the DDD flow.
- After **problem-frames**; output feeds **bdd-specification**.

**When to load which file**: Use this `SKILL.md` for process overview and DoD. Start from **[assets/event-storming-template.md](assets/event-storming-template.md)** for `document/<feature>/event_storming.md`. Load **[references/STORMING_PROCESS.md](references/STORMING_PROCESS.md)** for the step-by-step discovery guide. Load **[references/ANDROID_MAPPING.md](references/ANDROID_MAPPING.md)** for sticky-to-Android mapping.

## How It Works: Event Storming Summary

Follow a structured sticky-note discovery process:
1.  **Orange Events**: Fact-first discovery (Past Tense).
2.  **Blue/Yellow/Pink**: Map commands, actors, and external systems.
3.  **Lilac Policies**: Identify reactive behavior.
4.  **Purple/Green**: Define Aggregates and Read Models.
5.  **Bounded Contexts**: Identify model boundaries (maps to Android modules).

For detailed steps, see **[references/STORMING_PROCESS.md](references/STORMING_PROCESS.md)**.

## Deliverable

- **File**: `document/<feature>/event_storming.md`.
- **Content**: Event list, Command table, and Android mapping table.

For the sticky-to-Android mapping table, see **[references/ANDROID_MAPPING.md](references/ANDROID_MAPPING.md)**.

## DoD (Automated Check)

The orchestrator runs `scripts/verify_event_storming.sh [feature]`. It checks:
- **file_exists**: Required file presence.
- **domain_events_present**: Presence of identified events.
- **command_table**: Presence of triggers and actors.
- **sticky_mapping**: Presence of the implementation mapping table.

## Summary

Gate complete only when `verify_event_storming.sh` exits 0 and `phase_verification.json` shows status passed.

For troubleshooting and detailed patterns, see **[references/REFERENCE.md](references/REFERENCE.md)**.
