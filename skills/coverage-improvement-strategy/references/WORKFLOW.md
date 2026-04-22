# Coverage improvement — workflow and branch patterns

## Core Principles

- **Systematic Approach**: Identify gaps → Analyze code paths → Add targeted tests → Verify improvement.
- **Focus on Branches**: Line coverage is often insufficient; focus on covering all logical branches (branch coverage).
- **Target Uncovered Paths**: Every `if`, `when`, `?:`, and `?.` represents branches that need to be tested.
- **Incremental Improvement**: Improve coverage in small, verifiable steps.

## Coverage Improvement Process

### Step 1: Generate a Coverage Report

Run your project's test coverage task. For a typical Gradle project using **Kotlin Kover**, this would be:

```bash
./gradlew koverXmlReport
./gradlew koverHtmlReport
# For non-Gradle projects, use the equivalent command, e.g., `npm test -- --coverage`
```

Then, open the generated HTML report:

```bash
open build/reports/kover/html/index.html
```

### Step 2: Identify Low-Coverage Classes

1.  Open the HTML report.
2.  Navigate to your target package or module.
3.  Identify classes with coverage below your team's target (e.g., < 90%).
4.  Prioritize classes with the lowest coverage or the most critical business logic.

### Step 3: Analyze Uncovered Code

1.  Click on a low-coverage class in the report.
2.  Review lines and branches marked in **red (uncovered)** or **yellow (partially covered)**.
3.  Understand *why* that code is not being executed by existing tests.
4.  Identify the specific missing test scenarios (e.g., null inputs, exceptions, specific conditions).

### Step 4: Add Test Cases Systematically

1.  Write tests for the "happy path" or normal execution flow if not already present.
2.  Write tests for each identified uncovered branch (e.g., exception flow, null branches).
3.  Write tests for boundary conditions (e.g., empty lists, min/max values).
4.  Re-run the coverage report to verify the improvement.

## Identifying Uncovered Paths in Kotlin

### Chain Call Branches

**Pattern**: `a?.b?.c?.d`

A single line like this contains multiple branches.

**Uncovered Branches**:
- `a` is null.
- `a` is not null, but `b` is null.
- `b` is not null, but `c` is null.
- The full chain succeeds.

**Test Strategy**:
Write a separate test for each null case to ensure the fallback behavior is correct.
```kotlin
@Test fun `should handle when a is null`() { ... }
@Test fun `should handle when b is null`() { ... }
@Test fun `should handle when c is null`() { ... }
@Test fun `should execute successfully when all are not null`() { ... }
```

### Elvis Operator Branches

**Pattern**: `value ?: defaultValue`

**Uncovered Branches**:
- The `value` is null, causing the `defaultValue` to be used.
- The `value` is not null.

**Test Strategy**:
```kotlin
@Test fun `should use default value when input is null`() { ... }
@Test fun `should use input value when it is not null`() { ... }
```

### Safe Call Operators

**Pattern**: `value?.let { }` or `value?.apply { }`

**Uncovered Branches**:
- `value` is null, so the block is skipped.
- `value` is not null, so the block is executed.

**Test Strategy**:
```kotlin
@Test fun `should skip block when value is null`() { ... }
@Test fun `should execute block when value is not null`() { ... }
```

### `runCatching` Branches

**Pattern**: `runCatching { ... }.getOrElse { ... }`

**Uncovered Branches**:
- The `runCatching` block executes successfully.
- The block throws an exception, causing the `getOrElse` block to execute.

**Test Strategy**:
```kotlin
@Test fun `should return result when execution succeeds`() { ... }
@Test fun `should return default when an exception is thrown`() { ... }
```

### Conditional Branches

**Pattern**: `if (condition) { ... } else { ... }`

**Uncovered Branches**:
- The `condition` is `true`.
- The `condition` is `false`.

**Test Strategy**:
```kotlin
@Test fun `should execute 'if' block when condition is true`() { ... }
@Test fun `should execute 'else' block when condition is false`() { ... }
```

## Systematic Coverage Improvement Example

### Example: Improving from 75% to 90%

**Initial State**: A class has 75% line coverage.

**Analysis**:
1.  Review the Kover HTML report for the class.
2.  Identify the red and yellow lines.
3.  Categorize the uncovered code by pattern:
    - Null-related branches (`?.`, `?:`).
    - Exception branches (`runCatching`).
    - Conditional logic (`if`, `when`).

**Action Plan**:
1.  Add tests for all null-related branches. This often provides the biggest and easiest improvement. (e.g., aim for +10%)
2.  Add tests that cause exceptions to be thrown to cover `catch` or `getOrElse` blocks. (e.g., aim for +5%)
3.  Add tests for any remaining `if/else` or `when` branches. (e.g., aim for +5%)
4.  Re-run the report to verify the target has been reached.

### Coverage Improvement Checklist

- [ ] **Null Branches**: Are all `?.` safe calls tested for the null case?
- [ ] **Elvis Branches**: Are all `?:` operators tested for both the null and non-null cases?
- [ ] **Exception Branches**: Are all `runCatching`, `try/catch` blocks tested for their failure paths?
- [ ] **Conditional Branches**: Are all `if-else` and `when` branches fully tested?
- [ ] **Collection Branches**: Is the code tested with empty, null, and single-element collections?
- [ ] **Boundary Values**: Are you testing with min/max values, empty strings, or zero?

## Common Uncovered Patterns & Solutions

### Pattern 1: Chained Safe Calls

**Code**:
```kotlin
data.user?.profile?.address?.street
```
**Uncovered**: The case where `user` is null, `profile` is null, or `address` is null.
**Solution**:
```kotlin
@Test fun `should return null when user is null`() { ... }
@Test fun `should return null when profile is null`() { ... }
```

### Pattern 2: `firstOrNull` on a Collection

**Code**:
```kotlin
fun findImportantEvent(events: List<Event>?) = events
    ?.firstOrNull { it.isImportant }
    ?.takeIf { it.isPublic }
```
**Uncovered**:
- `events` is null.
- `events` is empty.
- No event is important (`firstOrNull` returns null).
- The important event is not public (`takeIf` returns null).
**Solution**:
```kotlin
@Test fun `should return null when events list is null`() { ... }
@Test fun `should return null when events list is empty`() { ... }
@Test fun `should return null when no important events are found`() { ... }
@Test fun `should return null when important event is not public`() { ... }
```

### Pattern 3: `runCatching` an external call

**Code**:
```kotlin
fun parseData(input: String): Data = runCatching {
    val externalData = jsonParser.decodeFromString(input)
    // ... more processing
    return@runCatching mappedData
}.getOrElse {
    logger.error("Failed to parse", it)
    Data.default() 
}
```
**Uncovered**: The `getOrElse` block.
**Solution**: Write a test where the parser is mocked to throw an exception.
```kotlin
@Test fun `should return default data and log error when parsing fails`() {
    // Arrange
    coEvery { jsonParser.decodeFromString(any()) } throws JsonParseException()

    // Act
    val result = service.parseData("invalid json")

    // Assert
    assertEquals(Data.default(), result)
    verify { logger.error(any(), any<JsonParseException>()) }
}
```

## Best Practices

1.  **Be Systematic**: Don't randomly add tests. Follow a clear plan based on the coverage report.
2.  **Verify Incrementally**: Check the coverage report after adding a few related tests to confirm you're on the right track.
3.  **Focus on Branches**: Don't be fooled by high line coverage. A single line can have many untested branches.
4.  **Prioritize High Impact**: Start with the easiest and most impactful areas, which are often null-related branches.
5.  **Set Clear Targets**: Define a realistic target coverage for your project (e.g., 90%) and work towards it.
