# Coroutine & Flow testing — detailed guide


- ✅ **MUST** use `runTest` for launching test coroutines. It provides a `TestScope` and automatically handles virtual time control.
- ✅ **MUST** inject a `TestDispatcher` (like `StandardTestDispatcher`) into your classes under test (e.g., ViewModels, UseCases) to control coroutine execution.
- ✅ Flow tests **MUST** start collecting from the Flow *before* the action that triggers the emission.
- ✅ Use `TestScope.testScheduler` to access the scheduler for fine-grained time control.
- ✅ Use `advanceUntilIdle()` to execute all pending coroutines on the scheduler.

## Basic Setup

The following examples demonstrate setting up tests for common architectural components like UseCases or ViewModels.

### UseCase/Repository Test Setup
For testing components that don't have a hard dependency on `Dispatchers.Main`.

```kotlin
@OptIn(ExperimentalCoroutinesApi::class)
class MyUseCaseTest {
    
    // runTest provides a TestScope
    
    @Test
    fun `useCase should return expected result`() = runTest {
        // Arrange
        val dispatcher = StandardTestDispatcher(testScheduler)
        val myUseCase = MyUseCase(dispatcher)
        
        // Act & Assert
    }
}
```

### ViewModel Test Setup
For testing Android ViewModels or other components that rely on `Dispatchers.Main`.

```kotlin
@OptIn(ExperimentalCoroutinesApi::class)
class MyViewModelTest {
    
    @get:Rule
    val mainDispatcherRule = MainDispatcherRule() // Custom JUnit rule to set/reset Main dispatcher

    @Test
    fun `viewModel should have correct initial state`() = runTest {
        // Arrange
        val viewModel = MyViewModel()
        
        // Act & Assert
    }
}

// Example JUnit 4 Rule
@ExperimentalCoroutinesApi
class MainDispatcherRule(
    private val testDispatcher: TestDispatcher = StandardTestDispatcher()
) : TestWatcher() {
    override fun starting(description: Description) {
        Dispatchers.setMain(testDispatcher)
    }

    override fun finished(description: Description) {
        Dispatchers.resetMain()
    }
}
```

## Creating Test Dispatchers

Injecting dispatchers is crucial for testability.

### Dispatcher Injection Pattern
```kotlin
// In your production code
class MyUseCase(private val dispatcher: CoroutineDispatcher) {
    // ...
}

// In your test
private fun createUseCase(testScheduler: TestCoroutineScheduler): MyUseCase {
    return MyUseCase(
        dispatcher = StandardTestDispatcher(testScheduler)
    )
}

@Test
fun `my use case test`() = runTest {
    val useCase = createUseCase(this.testScheduler)
    // ...
}
```

## Use Case Testing Patterns

### Basic Pattern
```kotlin
@Test
fun `useCase should return expected result`() = runTest {
    // Arrange
    val repository = mockk<MyRepository>()
    val useCase = MyUseCase(StandardTestDispatcher(testScheduler), repository)
    coEvery { repository.fetchData() } returns "Expected Result"
    
    // Act
    val result = useCase()
    
    // Assert
    assertEquals("Expected Result", result)
    coVerify { repository.fetchData() }
}
```

### Use Case Testing Best Practices
- Each UseCase should have complete test coverage.
- Test the successful ("happy path") flow.
- Test failure/exception flows (e.g., what happens if a dependency throws an exception).
- Verify interactions with dependencies.
- Test boundary conditions (null inputs, empty lists, etc.).

## Testing Suspend Functions

### Basic Suspend Function Test
```kotlin
@Test
fun `suspendFunction should return expected result`() = runTest {
    // Arrange
    val service = mockk<MyService>()
    coEvery { service.doSomething(any()) } returns "Expected"
    val classUnderTest = MyClass(service)
    
    // Act
    val result = classUnderTest.doSomething("input")
    
    // Assert
    assertEquals("Expected", result)
    coVerify { service.doSomething("input") }
}
```

## Flow Testing

### Key Principles
1. **Timing Control**: Start collecting from the Flow **BEFORE** triggering the action.
2. **Condition Setup**: Ensure any dependent flows or states have the correct initial values.
3. **Coroutine Management**: Use `launchIn(scope)` to collect the flow in a non-blocking way and `advanceUntilIdle()` to ensure emissions are processed.
4. **Resource Cleanup**: Cancel the collection `Job` to avoid leaks, especially in tests with multiple flows.

### Basic Flow Test
```kotlin
@Test
fun `flow should emit correct values`() = runTest {
    // Arrange
    val viewModel = MyViewModel()
    
    // Start collecting BEFORE triggering action
    val states = mutableListOf<MyState>()
    val job = viewModel.stateFlow
        .onEach { states.add(it) }
        .launchIn(this) // `this` is the TestScope
    
    // Act - Trigger the flow
    viewModel.loadData()
    advanceUntilIdle() // Let the coroutines run
    
    // Assert
    assertTrue("A success state should have been emitted", states.any { it is MyState.Success })
    val successState = states.first { it is MyState.Success } as MyState.Success
    assertEquals("Expected Data", successState.data)

    // Clean up the collection job
    job.cancel()
}
```

### Flow State Filtering
Use `filterIsInstance` to simplify testing complex state machines.
```kotlin
// Filter specific state types
val successStates = mutableListOf<MyState.Success>()
val job = viewModel.stateFlow
    .filterIsInstance<MyState.Success>()
    .onEach { successStates.add(it) }
    .launchIn(this)
```

## Common Flow Testing Errors

### ❌ Wrong: Collecting After Triggering
If the `StateFlow` already holds a value, you might miss it.
```kotlin
viewModel.loadData()
advanceUntilIdle() // stateFlow is already updated

val states = mutableListOf<MyState>()
val job = viewModel.stateFlow.onEach { states.add(it) }.launchIn(this)

// Problem: The initial state and the loaded state may be missed. `states` might only contain the last value.
```

### ✅ Correct: Collecting Before Triggering
```kotlin
val states = mutableListOf<MyState>()
val job = viewModel.stateFlow.onEach { states.add(it) }.launchIn(this)

viewModel.loadData()
advanceUntilIdle()

job.cancel()
// `states` now contains all emitted values since collection started.
```

## Best Practices

1. **Always use `runTest`**: It provides the correct scope and scheduler for testing.
2. **Inject Dispatchers**: Never hardcode `Dispatchers.IO` or `Dispatchers.Main`.
3. **Start Flow collection before acting**: This is the golden rule to avoid missing emissions.
4. **Use `advanceUntilIdle()`**: Ensures all scheduled coroutines have completed their work.
5. **Clean up collection jobs**: Call `job.cancel()` to prevent leaks between tests.
6. **Use `filterIsInstance`**: Simplifies testing flows with a sealed interface state.
7. **Test cancellation**: If your coroutines are long-running, test that they respond to cancellation.

## Troubleshooting

### Tests Hanging
- **Missing `advanceUntilIdle()`**: The test may be waiting for coroutines that haven't been run.
- **Infinite Loops**: Check your Flow operators for logic that might create an infinite emission loop.
- **Real Delays**: Ensure you are not using `delay` from the `kotlin.coroutines` package. `kotlinx-coroutines-test` automatically skips virtual delays inside `runTest`.

### Missing Flow Emissions
- **Collection started too late**: You are likely collecting *after* the action.
- **Incorrect Dispatcher**: The coroutine might be running on a real dispatcher (`Dispatchers.IO`) instead of the `TestDispatcher`.
- **Flow conditions not met**: The logic within your `Flow` (e.g., a `filter` or `mapLatest`) may not be emitting due to unmet conditions.

### `IllegalStateException` in ViewModel Tests
- **Main dispatcher not set**: You must replace the main dispatcher for tests. Use a JUnit rule or a manual `Dispatchers.setMain`/`resetMain` block.
