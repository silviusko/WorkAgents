# Unit Test Reference Guide

This document provides detailed technical reference for unit testing with Kotlin, MockK, and coroutines.

## Table of Contents

1. [Callback Testing Techniques](#callback-testing-techniques)
2. [Flow Testing Advanced Patterns](#flow-testing-advanced-patterns)
3. [MockK Advanced Usage](#mockk-advanced-usage)
4. [ViewModel/Presenter Testing Deep Dive](#viewmodelpresenter-testing-deep-dive)
5. [Coverage Analysis Guide](#coverage-analysis-guide)
6. [Common Patterns and Solutions](#common-patterns-and-solutions)

## Callback Testing Techniques

### Slot & Capture Pattern

The `slot` and `capture` pattern is essential for testing callback-based APIs.

#### Basic Callback Capture
```kotlin
// 1. Create a slot to capture the callback
val userCallbackSlot = slot<(User) -> Unit>()

// 2. Capture the callback when the method is called
every { userRepository.fetchUser(any(), capture(userCallbackSlot)) } answers {
    // Immediately trigger the callback with some mock data
    val mockUser = User(id = "user123", name = "Alex")
    userCallbackSlot.captured.invoke(mockUser)
}

// 3. In your test, call the function that uses the repository
viewModel.loadUser("user123")

// 4. Assert that the viewmodel's state was updated by the callback
assertEquals("Alex", viewModel.userName.value)
```

#### Error Callback Simulation
```kotlin
val errorCallbackSlot = slot<(Exception) -> Unit>()

// Capture the error callback
every { apiClient.fetchData(any(), any(), capture(errorCallbackSlot)) } answers {
    // Immediately trigger the error callback
    errorCallbackSlot.captured.invoke(IOException("Network failure"))
}
```

#### ViewModel/Presenter Action Callback Testing
```kotlin
// Success callback
val successCallbackSlot = slot<() -> Unit>()
coEvery { mainDelegate.placeOrder(capture(successCallbackSlot)) } coAnswers {
    successCallbackSlot.captured.invoke() // Trigger success callback
}

// Callback with parameters
val receiptCallbackSlot = slot<(List<String>) -> Unit>()
coEvery { mainDelegate.closeReceipt(capture(receiptCallbackSlot)) } coAnswers {
    receiptCallbackSlot.captured.invoke(listOf("item1", "item2")) // Trigger callback
}
```

### SuspendCoroutine Testing Pattern
For adapting callback-based logic to a suspend function style within a test.
```kotlin
@Test
fun `should handle callback correctly`() = runTest {
    val result = suspendCoroutine<ResultType> { continuation ->
        // Setup a callback that resumes the coroutine
        val callback = { result: ResultType ->
            continuation.resume(result)
        }
        
        // Trigger the operation that uses the callback
        triggerOperationWithCallback(callback)
    }
    
    // Verify the result obtained from the callback
    assertNotNull(result)
    assertEquals(expectedValue, result.property)
}
```

## Flow Testing Advanced Patterns

### Flow Verification Key Points
1. **Timing Control**: Start collecting from a Flow **BEFORE** triggering the action that causes emission.
2. **Condition Setup**: Ensure all dependent Flows have the correct initial values.
3. **Coroutine Management**: Use `launchIn(this)` and `advanceUntilIdle()` to ensure coroutines execute.
4. **Resource Cleanup**: Always call `job.cancel()` to clean up collection jobs and avoid test leaks.

### Complex Flow Startup Condition Verification
Some Flows only start emitting when multiple conditions are met.
```kotlin
@Test
fun `ViewModel should emit loading state when conditions are met`() = runTest {
    // Arrange - Set up multiple dependent flows and states
    val mainDelegate = mockk<MainDelegate>(relaxed = true) {
        every { viewTypeFlow } returns MutableStateFlow(ViewType.Full).asStateFlow()
        every { selectionsFlow } returns MutableStateFlow(listOf(selection)).asStateFlow()
        every { bannerUiStateFlow } returns flowOf(BannerUiState.None)
        every { getSelectionCount() } returns 1
    }
    
    val viewModel = MainViewModel(mainDelegate = mainDelegate)
    
    // Start collecting from the target flow BEFORE the action
    val states = mutableListOf<MainUiState.FullLoading>()
    val job = viewModel.uiState
        .filterIsInstance<MainUiState.FullLoading>()
        .onEach { states.add(it) }
        .launchIn(this)
    
    // Act - Trigger the final condition
    viewModel.updateBalance(BigDecimal("100.50"))
    advanceUntilIdle() // Allow coroutines to run and process the new state
    job.cancel() // Clean up
    
    // Assert
    assertTrue("uiState should have emitted a FullLoading state", states.isNotEmpty())
    assertEquals("100.50", states.first().balance)
}
```

### Flow State Filtering
Use `filterIsInstance` to easily test state machines modeled with sealed classes.
```kotlin
val successStates = mutableListOf<MyState.Success>()
val job = viewModel.stateFlow
    .filterIsInstance<MyState.Success>()
    .onEach { successStates.add(it) }
    .launchIn(this)
```

## MockK Advanced Usage

### Mock Setup Patterns
```kotlin
// Basic return value
every { service.isConnected } returns true

// Just run for Unit-returning functions
every { logger.log(any()) } just runs

// Mock a suspend function
coEvery { repository.fetchData(any()) } returns listOf(item)

// Mock with a delay
coEvery { apiClient.fetchWithDelay() } coAnswers {
    delay(100)
    "Mock Result"
}

// Mock throwing an exception
coEvery { database.connect() } throws IOException("Connection failed")
```

### Verification Patterns
```kotlin
// Basic verification
verify { service.connect(any(), any()) }

// Suspend function verification
coVerify { repository.saveData(any()) }

// Verify exact call count
verify(exactly = 0) { analytics.track("secret_event") }
verify(exactly = 1) { logger.info("User logged in") }

// Verify a range of call counts
coVerify(atLeast = 1) { dataSource.fetchFromNetwork() }
coVerify(atMost = 3) { retryPolicy.attempt() }

// Verify order of calls
coVerifyOrder {
    database.beginTransaction()
    database.updateUser(any())
    database.commit()
}
```

## ViewModel/Presenter Testing Deep Dive

### The ViewModelScope Mocking Problem
**Problem**: You cannot directly mock a ViewModel's `viewModelScope` property.
**Solution**: Use `Dispatchers.setMain()` with a `TestDispatcher` to control the main thread used by `viewModelScope`.

```kotlin
// ❌ Wrong approach
val viewModel = mockk<MyViewModel>(relaxed = true)
every { viewModel.viewModelScope } returns testScope // This is not possible

// ✅ Correct approach
@get:Rule
val mainDispatcherRule = MainDispatcherRule() // A JUnit rule is recommended

// --- or manually in @Before/@After ---
@Before
fun setup() {
    Dispatchers.setMain(StandardTestDispatcher())
}
@After
fun tearDown() {
    Dispatchers.resetMain()
}
```

### ViewModel Flow Verification Strategy
1. **Verify Delegate Calls**: Use `verify` to confirm that view model actions correctly call methods on its dependencies (e.g., UseCases, Repositories).
2. **Verify State Changes**: Use Flow collection to assert that the `uiState` flow emits the correct states in response to actions.
3. **Verify Property Access**: For simple cases, you can check the value of a flow directly (e.g., `assertEquals(expected, viewModel.myFlow.first())`).

### Best Practices for Testing ViewModels
- **`Dispatchers.setMain()` is key**: Correctly setting the main dispatcher solves most coroutine-related testing problems.
- **Simplify test strategy**: Prioritize testing the view model's public API and its resulting state changes.
- **Avoid complex Flow operations in tests**: Intricate coroutine tests can become fragile. Test the inputs and outputs of the view model, not its internal implementation details.
- **If coverage is low despite tests passing**: This suggests your tests are only executing surface-level code. You need to add more scenarios to test different logical branches.

## Coverage Analysis Guide

### Key Metrics
- **Line Coverage**: % of lines executed by tests.
- **Branch Coverage**: % of logical branches (if/else, when) executed. Often more important than line coverage.
- **Method Coverage**: % of methods called by tests.

### How to Read a Report
- **Red markers**: Uncovered code. These are your top priority.
- **Yellow markers**: Partially covered branches. You tested the `if`, but not the `else`.
- **Green markers**: Covered code.

### Test Case Completeness Checklist
- **Normal Flow**: Is the main "happy path" logic tested?
- **Exception Handling**: Are error cases and boundary conditions tested?
- **Boundary Values**: Are `null`, empty lists/strings, `0`, `min`/`max` values tested?
- **Dependency Verification**: Are important interactions with mocks verified?

## Common Patterns and Solutions

### Pattern 1: Testing a UseCase with Dependencies
```kotlin
private fun createMyUseCase(testScope: TestScope): MyUseCase {
    val dependency1 = mockk<Dependency1>(relaxed = true)
    val dependency2 = mockk<Dependency2>(relaxed = true)
    
    coEvery { dependency1.someSuspendMethod(any()) } returns "Result1"
    every { dependency2.someMethod(any()) } returns "Result2"
    
    return MyUseCase(dependency1, dependency2, StandardTestDispatcher(testScope.testScheduler))
}
```

### Pattern 2: Testing a Repository (API + DB)
```kotlin
@Test
fun `repository should fetch from API and cache in database`() = runTest {
    // Arrange
    val mockApi = mockk<MyApiService>()
    val mockDatabase = mockk<MyDatabase>()
    val repository = MyRepository(mockApi, mockDatabase)
    
    val apiResponse = mockk<ApiResponse>()
    coEvery { mockApi.fetchData(any()) } returns apiResponse
    coEvery { mockDatabase.saveData(any()) } just runs
    
    // Act
    val result = repository.getData("id123")
    
    // Assert
    assertNotNull(result)
    coVerify { mockApi.fetchData("id123") }
    coVerify { mockDatabase.saveData(any()) }
}
```

### Pattern 3: Testing Error Handling
```kotlin
@Test
fun `useCase should throw when its dependency fails`() = runTest {
    // Arrange
    val useCase = createMyUseCase()
    val exception = IOException("Network error")
    coEvery { dependency.someSuspendMethod(any()) } throws exception
    
    // Act & Assert
    assertThrows<IOException> {
        useCase.invoke("input")
    }
}
```