# Coroutine Testing Examples

This document contains detailed examples for coroutine testing patterns.

## Use Case Testing Examples

### Basic Use Case Test
```kotlin
@Test
fun `useCase should return expected result`() = runTest {
    // Arrange
    val useCase = createUseCase(this)
    val input = mockk<InputType>(relaxed = true)
    coEvery { dependency.processInput(any()) } returns expectedResult
    
    // Act
    val result = useCase.invoke(input)
    
    // Assert
    assertEquals(expectedValue, result.property)
    coVerify { dependency.processInput(input) }
}
```

### Use Case with Normal and Exception Flow
```kotlin
@Test
fun `useCase should handle normal flow`() = runTest {
    // Arrange
    val useCase = createUseCase(this)
    coEvery { dependency.fetchData(any()) } returns successData
    
    // Act
    val result = useCase.invoke(input)
    
    // Assert
    assertTrue(result is Success)
    assertEquals(successData, (result as Success).data)
}

@Test
fun `useCase should handle exception flow`() = runTest {
    // Arrange
    val useCase = createUseCase(this)
    val exception = NullPointerException("Test error")
    coEvery { dependency.fetchData(any()) } throws exception
    
    // Act
    val result = useCase.invoke(input)
    
    // Assert
    assertTrue(result is Error)
    assertEquals(exception, (result as Error).cause)
}
```

## Suspend Function Testing Examples

### Suspend Function with Delay
```kotlin
@Test
fun `suspendFunction should handle delay correctly`() = runTest {
    // Arrange
    val useCase = createUseCase(this)
    coEvery { dependency.suspendMethod(any()) } coAnswers {
        delay(100)
        expectedResult
    }
    
    // Act
    val result = useCase.suspendFunction(input)
    
    // Assert
    assertEquals(expectedValue, result)
}
```

## Flow Testing Examples

### Flow with Multiple Dependencies
```kotlin
@Test
fun `flow should combine multiple sources correctly`() = runTest {
    // Arrange - Setup conditions required for Flow to start
    val mainDelegate = mockk<MainDelegate>(relaxed = true) {
        every { viewTypeFlow } returns MutableStateFlow(ViewType.Full).asStateFlow()
        every { selectionsFlow } returns MutableStateFlow(listOf(selection)).asStateFlow()
        every { bannerUiStateFlow } returns flowOf(BannerUiState.None)
        every { getSelectionCount() } returns 1
        every { getCurrency() } returns Currency("USD", "$")
    }
    
    val viewModel = MainViewModel(mainDelegate = mainDelegate, ...)
    
    // Start collecting before triggering
    val states = mutableListOf<MainUiState.FullLoading>()
    val job = viewModel.uiState
        .filterIsInstance<MainUiState.FullLoading>()
        .onEach { states.add(it) }
        .launchIn(this)
    
    // Act
    viewModel.updateBalance(BigDecimal("100.50"))
    advanceUntilIdle()
    job.cancel()
    
    // Assert
    assertTrue("uiState should emit FullLoading state", states.isNotEmpty())
    assertEquals("uiState should emit correct balance", "100.50", states.first().balance)
}
```

### Testing Flow Combine Operations
```kotlin
@Test
fun `viewModel should combine multiple flows correctly`() = runTest {
    // Arrange
    val flow1 = MutableStateFlow("value1")
    val flow2 = MutableStateFlow("value2")
    val viewModel = ViewModel(flow1, flow2)
    
    // Start collecting before triggering
    val combinedStates = mutableListOf<CombinedState>()
    val job = viewModel.combinedFlow
        .onEach { combinedStates.add(it) }
        .launchIn(this)
    
    // Act
    flow1.value = "newValue1"
    advanceUntilIdle()
    job.cancel()
    
    // Assert
    assertTrue(combinedStates.isNotEmpty())
    assertEquals("newValue1", combinedStates.last().property1)
}
```

### Testing Flow with flatMapLatest
```kotlin
@Test
fun `flow should handle flatMapLatest correctly`() = runTest {
    // Arrange
    val triggerFlow = MutableStateFlow("trigger1")
    val viewModel = ViewModel(triggerFlow)
    
    // Start collecting before triggering
    val results = mutableListOf<ResultType>()
    val job = viewModel.resultFlow
        .onEach { results.add(it) }
        .launchIn(this)
    
    // Act
    triggerFlow.value = "trigger2"
    advanceUntilIdle()
    job.cancel()
    
    // Assert
    assertEquals(2, results.size)
}
```

## Coroutine Cancellation Examples

### Testing Cancellation
```kotlin
@Test
fun `coroutine should handle cancellation correctly`() = runTest {
    // Arrange
    val useCase = createUseCase(this)
    var cancelled = false
    
    coEvery { dependency.longRunningOperation() } coAnswers {
        try {
            delay(Long.MAX_VALUE)
        } catch (e: CancellationException) {
            cancelled = true
            throw e
        }
    }
    
    // Act
    val job = launch {
        useCase.longRunningOperation()
    }
    delay(100)
    job.cancel()
    advanceUntilIdle()
    
    // Assert
    assertTrue("Coroutine should be cancelled", cancelled)
}
```

## Callback-Based Suspend Function Examples

### SuspendCoroutine Testing Pattern
```kotlin
@Test
fun `testMethod should handle callback correctly`() = runTest {
    // Arrange
    val useCase = createUseCase(this)
    
    // Act - Use suspendCoroutine to convert callback to suspend function
    val result = suspendCoroutine<ResultType> { continuation ->
        // Setup callback
        callback = { result ->
            continuation.resume(result)
        }
        
        // Trigger operation
        triggerOperation()
    }
    
    // Assert
    assertNotNull(result)
    assertEquals(expectedValue, result.property)
}
```

### Error Callback Handling
```kotlin
@Test
fun `testMethod should handle error callback`() = runTest {
    // Arrange
    val useCase = createUseCase(this)
    
    // Act
    val result = suspendCoroutine<ResultType> { continuation ->
        callback = { result ->
            if (result.isSuccess) {
                continuation.resume(result)
            } else {
                continuation.resumeWithException(result.error)
            }
        }
        triggerOperation()
    }
    
    // Assert
    assertThrows<Exception> {
        runTest { result }
    }
}
```

## Time-Dependent Operations Examples

### Testing Timeout
```kotlin
@Test
fun `operation should complete within timeout`() = runTest {
    // Arrange
    val useCase = createUseCase(this)
    coEvery { dependency.operation() } coAnswers {
        delay(50)
        expectedResult
    }
    
    // Act
    val result = withTimeout(100) {
        useCase.operation()
    }
    
    // Assert
    assertEquals(expectedValue, result)
}
```