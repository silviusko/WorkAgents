# Event Storming — Android Mapping

How domain discovery concepts map to Android Clean Architecture and DDD components.

| Sticky (Color)     | Android mapping                    | Purpose |
|--------------------|-------------------------------------|---------|
| Domain Event (Orange) | Result / Sealed Class emission      | Fact that occurred (past tense) |
| Command (Blue)     | Use Case input / ViewModel action   | Intent that triggers processing |
| Actor (Yellow)     | User / System / Background worker   | Who issued the command |
| External System (Pink) | DataSource / Retrofit / Service   | External dependency |
| Policy (Lilac)     | ViewModel reaction / Use Case chain | When [Event] then [Command] |
| Aggregate (Purple) | Repository or Use Case              | Processes commands, produces events |
| Read Model (Green) | UiState or UI data class            | Data needed for display |
| UI (White)         | Composable / Activity / Fragment    | Interaction entry point |
| Bounded Context    | Feature module or package root      | Model boundary |

## Architectural Rules

- **Events**: Should be emitted from Repositories or Use Cases as Flow or Sealed Results.
- **Commands**: Encapsulated as data classes passed to Use Case `execute()` or `invoke()`.
- **Read Models**: Mapped to Composable-friendly State classes in the Presentation layer.
- **Bounded Context**: Maps 1-to-1 with an Android **feature module** (e.g. `:feature:auth`).
