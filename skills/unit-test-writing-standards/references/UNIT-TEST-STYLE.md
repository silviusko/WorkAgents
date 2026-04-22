# Unit test style — AAA, naming, assertions, forbidden practices

## The AAA Pattern (Mandatory Structure)

Every test **must** follow the AAA (Arrange-Act-Assert) pattern, and **every test MUST include the section comments** `// Arrange`, `// Act`, `// Assert` to make the structure explicit and easily reviewable.

```kotlin
@Test
fun `myMethod should return expected result when given specific input`() = runTest {
    // Arrange - Set up test data, mocks, and expectations.
    val useCase = createUseCase(this)
    val input = "some input"
    val expectedResult = "expected output"
    coEvery { dependency.someSuspendMethod(any()) } returns expectedResult
    
    // Act - Execute the method or operation under test.
    val result = useCase(input)
    
    // Assert - Verify the outcome. Must have at least one meaningful check.
    assertEquals(expectedResult, result)
    coVerify { dependency.someSuspendMethod(input) }
}
```

### `// Arrange`
- Prepare all test data (inputs and expected outputs).
- Create and configure mock objects.
- Define the behavior of dependencies (e.g., `every { ... } returns ...`).

### `// Act`
- Execute the single method or operation being tested.
- This section should be as short as possible, ideally a single line.
- Capture the result or state change.

### `// Assert`
- Verify that the actual result matches the expected result.
- Check for expected state changes.
- Verify interactions with dependencies (e.g., `verify { ... }`).
- **This section must contain at least one meaningful assertion.**

## Test Naming Convention

Use backticks (`) to write a descriptive sentence.

### Naming Pattern
` `methodName should [expected behavior] when [condition]` `

### Good Examples
```kotlin
@Test
fun `getUserData should return a user when the userId is valid`()

@Test
fun `calculateTotal should return zero when the items list is empty`()

@Test
fun `login should throw AuthenticationException when the credentials are invalid`()
```

### Avoid These Patterns
```kotlin
@Test fun testLogin() // Not descriptive
@Test fun loginTest() // Wrong pattern
@Test fun `test login`() // Missing "should...when"
```

## Assertion Quality Rules

### Meaningful Assertions

**✅ Good Assertions:**
```kotlin
// Verify a return value
assertEquals(expectedValue, actualValue)

// Verify a state change
assertEquals(1, user.loginAttempts)

// Verify a specific type
assertTrue(result is Result.Success)

// Verify interactions with mocks
verify { notificationService.sendEmail(any()) }
coVerify(exactly = 1) { repository.save(any()) }

// Verify collection contents
assertTrue(users.isNotEmpty())
assertEquals(3, users.size)
```

**❌ Forbidden Assertions:**
These provide no value and are strictly forbidden.
```kotlin
// An always-true assertion
assertTrue(true)

// Asserting that a newly created object is not null
val service = MyService()
assertNotNull(service) // Of course it's not null, you just created it.

// A test that only passes if no exception is thrown
// The assertion block is empty or contains a meaningless check.
```

### Fixing Meaningless Tests
If a test seems to have no meaningful assertion to make, it might be a candidate for deletion. Before deleting, consider what it *should* be testing.

**Before**:
```kotlin
@Test
fun `initialization should succeed`() {
    // Arrange
    val viewModel = MyViewModel()
    // Act
    // (no action)
    // Assert
    assertTrue(true) // Just checks that initialization didn't crash.
}
```

**After**:
```kotlin
@Test
fun `should have a correct initial state upon initialization`() {
    // Arrange
    // (no setup needed)
    // Act
    val viewModel = MyViewModel()
    // Assert
    assertEquals(MyState.Initial, viewModel.uiState.value) // Asserts the actual initial state.
}
```

## Forbidden Practices

### Empty or Commented-Out Tests
A test with no code or where the code is commented out provides no value. Delete it.

### Meaningless Tests
A test must have a real assertion. A test that only "passes" by not throwing an exception is not a valid test.

**❌ FORBIDDEN: Test with only comments in the assert block**
```kotlin
@Test
fun `should initialize correctly`() = runTest {
    // Arrange & Act - Done in setUp
    
    // Assert - Test passes if initialization succeeds without exception.
    // (This is not a real assertion and provides no verification)
}
```
**Action**: If a test cannot provide an actual verification, **delete the entire test case**. Do not keep empty assertion blocks.

## Test Independence

- Tests must not depend on the execution order of other tests.
- Each test must be able to run in isolation.
- Do not share mutable state between tests.
- Use `@Before` and `@After` (or `@BeforeEach`/`@AfterEach` in JUnit 5) for setup and teardown of the test *environment*, not for creating test data shared across tests.

```kotlin
class MyTest {
    @BeforeEach
    fun setup() {
        // Good: Set up the environment (e.g., dispatchers for coroutines)
        Dispatchers.setMain(StandardTestDispatcher())
    }
    
    @AfterEach
    fun tearDown() {
        // Good: Clean up the environment
        Dispatchers.resetMain()
    }
    
    @Test
    fun `my test`() = runTest {
        // Good: Create test-specific data here, not in setup()
        val myTestData = createTestDataForThisTest()
        // ...
    }
}
```
