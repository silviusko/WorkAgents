# Android QA — Test Case Register Specification

Standards for the `test_case_register.md` catalog.

## File Location
`document/<feature>/test_case_register.md`

## Required Sections

- **## Business Rules**: Core logic verifications.
- **## Edge Cases**: Error handling, boundary conditions, low resources.
- **## Critical Path**: End-to-end happy path, usually mapped to `androidTest`.

## Format

Use the placeholder mapping from the template:
- `[ID] | Description | [Test Method/Class] | Status`

## Templates
Use **[assets/test-case-register-template.md](../assets/test-case-register-template.md)**.

## Validation Checks (`verify_qa.sh`)

- **register_exists**: File presence and non-empty.
- **register_sections_br_edge_critical**: Checks for required section keywords.
- **pure_compose_has_compose_tests**: If `pure_compose: true`, checks for `createComposeRule` in `androidTest`.
- **compose_instrumented_or_signoff**: Validates either a successful Gradle run or one of the sign-off markers (`COMPOSE_UI_TESTS_PASSED`, etc.).
