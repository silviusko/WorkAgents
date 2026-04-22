# Event Storming — Analysis Process

Step-by-step discovery process for identifying domain events, commands, and bounded contexts.

## Sticky Colors & Intent

- **Orange (Domain Event)**: Facts that have already happened (Past Tense).
- **Blue (Command)**: User or system intent that triggers an event (Present Tense).
- **Yellow (Actor)**: Who or what issued the command (User, System, Admin).
- **Pink (External System)**: External dependencies (API, GPS, DB).
- **Lilac (Policy)**: Reactive rules ("Whenever [Event], then [Command]").
- **Purple (Aggregate)**: Consistency boundary / business logic core.
- **Green (Read Model)**: Data the user needs to see for UI display.
- **White (UI)**: Screens and forms where interactions occur.
- **Red (Hotspot)**: Risks, uncertainties, or open questions.

## Step-by-Step Discovery

1.  **Orange Events**: Identify all system facts. Past tense only.
2.  **Command Flow**: Pair events with their triggering Blue commands and Yellow actors.
3.  **External dependencies**: Map Pink systems involved in the flow.
4.  **Policies**: Identify automatic Lilac reactions between events and commands.
5.  **Aggregates & Read Models**: Group related items and define Purple boundaries and Green display models.
6.  **UI Screens**: Place White entry points for the flow.
7.  **Bounded Contexts**: Draw boundaries around consistent language and models.
8.  **Hotspots**: Mark Red areas for follow-up and resolution.

For how these map to Android implementation, see [ANDROID_MAPPING.md](ANDROID_MAPPING.md).
