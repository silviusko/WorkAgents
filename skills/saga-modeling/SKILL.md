---
name: saga-modeling
description: "Design and implement Sagas for distributed transactions and eventual consistency in Android DDD. Trigger for: Saga, compensation event, long-running process, transaction, eventual consistency."
license: Proprietary
metadata:
  author: Luke Kao
  version: "1.0"
  pattern: tool-wrapper
---

# Saga Modeling & Eventual Consistency Guide

This skill provides a structured framework for designing and implementing Sagas in Android DDD. Sagas manage complex, long-running processes where ACID transactions are impossible, ensuring eventual consistency through a sequence of local transactions and compensation events.

## When to Use This Skill

**Apply whenever:**
- Designing a process that spans multiple Bounded Contexts or micro-services.
- A business rule requires multiple steps that can fail independently (e.g., "Order -> Payment -> Shipping").
- Implementing a "Long-Running Process" or "Process Manager" in DDD.
- Designing error handling and rollback logic for distributed systems.

## How It Works

### Step 1: Identification
Identify the "Saga Orchestrator" or "Process Manager." In Android DDD, this is often a Domain Service or a dedicated Saga class.

### Step 2: Modeling (Choreography vs. Orchestration)
- **Choreography**: Each step emits an event that triggers the next. No central coordinator.
- **Orchestration**: A central class manages the state and tells participants what to do next. **Preferred** for complex Android business flows.

### Step 3: Compensation Design
For every **Command** that changes state, there MUST be a corresponding **Compensation Event** or **Reverting Command** that returns the system to a stable state if a subsequent step fails.

## Core Principles

1.  **Atomicity via Sagas**: Sagas don't provide ACID atomicity. They provide **Eventual Consistency**.
2.  **Idempotency**: All participants in a Saga MUST be idempotent (can handle the same event multiple times without side effects).
3.  **No Deadlocks**: Ensure cycles are impossible in the event flow.
4.  **Observability**: Every state transition in a Saga MUST be logged or persisted.

## Templates

- [assets/saga-specification-template.md](assets/saga-specification-template.md) — Standard template for documenting a Saga.

## Workflow Integration

- **Gate 2 (Strategic Design)**: Identify Sagas during Event Storming.
- **Gate 3 (Process Design)**: Create the `saga_specification.md`.
- **Gate 5 (Domain Implementation)**: Implement the Saga logic and its state machine.

## Summary

Sagas are essential for maintaining reliability in complex systems. By planning for failure and designing explicit compensation paths, you ensure the system remains consistent even in the face of partial failures.
