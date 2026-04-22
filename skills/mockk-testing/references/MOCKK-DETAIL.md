# MockK — detailed patterns and examples

## Basic Mock Creation

### Simple Mock
A `relaxed` mock returns default values (e.g., 0, false, empty string, new mock) for any behavior not explicitly defined.
```kotlin
val mockService = mockk<MyService>(relaxed = true)
```

### Mock with Initial Behavior
Define behavior at creation time.
```kotlin
val mockRepository = mockk<MyRepository> {
    every { findUser(any()) } returns User(id = "123", name = "Alex")
    every { defaultPort() } returns 8080
}
```

### Relaxed vs. Strict Mocks
-   **Relaxed:** `val relaxedMock = mockk<MyService>(relaxed = true)`. Good for reducing boilerplate.
-   **Strict (default):** `val strictMock = mockk<MyService>()`. Throws an exception for any un-stubbed method call. Use this when you want to be explicit about every interaction.

## Suspend Function Mocking (`coEvery`/`coVerify`)

You **must** use the `co` prefixed variants for `suspend` functions.

### ❌ Wrong: Using `every` for Suspend Functions
```kotlin
// This will not compile
every { myApi.fetchData() } returns "some data" 
```

### ✅ Correct: Using `coEvery` for Suspend Functions
```kotlin
coEvery { myApi.fetchData() } returns "some data"
```

### Common Suspend Function Patterns
```kotlin
// Return a value
coEvery { repository.getUser(any()) } returns User(id = "123")

// Just run without returning anything (for suspend functions returning Unit)
coEvery { cache.clear() } just runs

// Throw an exception
coEvery { database.connect() } throws ConnectionException("DB unavailable")

// Provide a custom coroutine answer (e.g., to introduce a delay)
coEvery { imageLoader.loadImage(any()) } coAnswers {
    delay(100) // Simulate network latency
    LoadedImage(byteArrayOf(1, 2, 3))
}
```

## Regular Function Mocking (`every`/`verify`)

### Basic Patterns
```kotlin
// Return a value
every { calculator.add(2, 2) } returns 4

// Just run (for functions returning Unit)
every { logger.log("message") } just runs

// Throw an exception
every { parser.parse(any()) } throws ParsingException()

// Property mocking
every { config.host } returns "localhost"
```

## `operator fun invoke` Mocking

Use cases and other classes implementing `operator fun invoke` need their `invoke` method mocked explicitly.

### ✅ Correct: Explicitly Mock `invoke()`
```kotlin
val myUseCase = mockk<MyUseCase>(relaxed = true)

// For regular functions
every { myUseCase.invoke(any()) } returns "Result"

// For suspend functions
coEvery { myUseCase.invoke(any()) } returns "Result"
```

## Static and Object Mocking

### Setup and Teardown
Use `mockkObject` and `unmockkObject` to manage the lifecycle of the mock.
```kotlin
@Before
fun setup() {
    mockkObject(MyStaticUtil)
    every { MyStaticUtil.getTimestamp() } returns 123456789L
}

@After
fun tearDown() {
    unmockkObject(MyStaticUtil)
}
```

### Companion Object Mocking
```kotlin
mockkObject(MyClass.Companion)
every { MyClass.Companion.create() } returns MyClass("mocked")
```

## Callback Testing with `slot` & `capture`

`slot` is used to capture an argument passed to a mocked function, which is ideal for testing callbacks.

### Basic Callback Capture
```kotlin
// 1. Create a slot to capture the callback
val listenerSlot = slot<() -> Unit>()

// 2. Capture the callback when the method is called
every { service.performAction(capture(listenerSlot)) } just runs

// 3. In your test, trigger the callback manually
service.doSomething() // The method that internally calls performAction
listenerSlot.captured.invoke() // Manually trigger the captured callback

// Assert that the expected outcome occurred after the callback was invoked
```

### Callback with Parameters
```kotlin
val responseSlot = slot<(Response) -> Unit>()
coEvery { apiClient.fetchData(any(), capture(responseSlot)) } coAnswers {
    // Simulate the API call and then trigger the callback with mock data
    val mockResponse = Response(statusCode = 200, body = "Success")
    responseSlot.captured.invoke(mockResponse)
}
```

### Simulating an Error Callback
```kotlin
val errorSlot = slot<(Exception) -> Unit>()
every { webSocket.connect(any(), capture(errorSlot)) } answers {
    // Simulate a connection failure
    errorSlot.captured.invoke(ConnectionException("Failed to connect"))
}
```

## Verification Patterns

### Basic Verification
```kotlin
// Verify a method was called exactly once
verify { logger.log("action completed") }

// Verify a method was NOT called
verify(exactly = 0) { analytics.track("secret_event") }
```

### Suspend Function Verification
Use `coVerify` for `suspend` functions.
```kotlin
coVerify { repository.saveUser(any()) }
```

### Verification with Call Counts
```kotlin
// Called exactly N times
verify(exactly = 3) { retryPolicy.execute() }

// Called at least N times
coVerify(atLeast = 1) { dataSource.fetch() }

// Called at most N times
verify(atMost = 5) { rateLimiter.check() }
```

### Order Verification
Check that calls happened in a specific order.
```kotlin
// Strict order, no other calls in between
verifyOrder {
    database.beginTransaction()
    database.updateUser(user)
    database.commitTransaction()
}

// Sequence order, allows other calls in between
verifySequence {
    logger.info("Starting process")
    logger.info("Process finished")
}
```

## Argument Matching

### Basic Matchers
```kotlin
// Match any argument of a given type
every { repository.find(any()) } returns user

// Match a specific value
every { calculator.add(eq(2), eq(3)) } returns 5

// Match null or non-null
every { validator.validate(isNull()) } returns false
every { validator.validate(isNotNull()) } returns true
```

### Custom Matcher
Use `match` for complex argument validation.
```kotlin
every { 
    repository.saveUser(match { it.name.isNotBlank() && it.age >= 18 }) 
} returns true
```

## Advanced Patterns

### Returning Different Values on Subsequent Calls
```kotlin
every { iterator.next() } returnsMany listOf("A", "B", "C")
```

### Answering Based on Arguments
`answers` provides access to the invocation's arguments.
```kotlin
every { translator.translate(any()) } answers {
    val input = firstArg<String>()
    if (input == "Hello") "Bonjour" else "Unknown"
}
```

### Mocking a `Flow` Property
```kotlin
val mockDataSource = mockk<MyDataSource> {
    every { userFlow } returns MutableStateFlow(User(name = "Initial"))
}
```

## Best Practices

1.  **Use `relaxed = true`** for complex mocks where you don't need to verify every interaction.
2.  **Always use `coEvery`/`coVerify`** for suspend functions to avoid compilation errors.
3.  **Mock the `invoke()` method explicitly** when testing classes that are used like functions (e.g., UseCases).
4.  **Use `slot` and `capture`** for testing code with callbacks; it's the canonical MockK pattern.
5.  **Clean up static and object mocks** in an `@After` block to avoid test pollution (`unmockkObject`, `unmockkAll`).
6.  **Verify only important interactions.** Over-verifying can lead to brittle tests that break on benign refactors.
7.  **Prefer `eq()` over literal values** for clarity when mixing matchers and raw values.

## Troubleshooting

### `MockKException: no answer found`
- You're using a strict mock and haven't defined behavior for the method that was called.
- **Solution:** Add an `every { ... } returns ...` for the call, or use a relaxed mock (`relaxed = true`).

### Compilation Error with Suspend Function
- You are likely using `every` or `verify` instead of `coEvery` or `coVerify`.
- **Solution:** Add the `co` prefix.

### `slot` is not capturing a value
- The mocked method might not be getting called. Use `verify` to confirm.
- The `capture()` function might be in the wrong argument position.
