# Saga Specification: [Saga Name]

## 1. Overview
- **Goal**: [What business value does this Saga deliver?]
- **Orchestrator**: [Which component coordinates this Saga?]
- **Participants**: [List of Bounded Contexts or Services involved]

## 2. Happy Path (Success Flow)
| Step | Trigger | Action (Command) | Success Event | Next Step |
| :--- | :--- | :--- | :--- | :--- |
| 1 | [Initial Event] | [Command 1] | [Event 1] | 2 |
| 2 | [Event 1] | [Command 2] | [Event 2] | 3 |
| ... | ... | ... | ... | COMPLETED |

## 3. Failure & Compensation (Rollback Path)
| Failure Point | Reason | Compensation Command | Target State |
| :--- | :--- | :--- | :--- |
| Step 2 Fail | [Error 2] | [Undo Command 1] | INITIAL |
| Step 3 Fail | [Error 3] | [Undo Command 2] -> [Undo Command 1] | INITIAL |

## 4. State Transitions
- **State: INITIAL** -> (Command 1) -> **PENDING_1**
- **State: PENDING_1** -> (Command 2) -> **COMPLETED**
- **State: PENDING_1** -> (Error 1) -> **ROLLBACK_1** -> **INITIAL**

## 5. Idempotency & Persistence
- **State Persistence**: [How is the Saga's current state stored?]
- **Idempotency Key**: [How are duplicate events handled?]
