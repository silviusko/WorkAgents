# Test data builder — detailed examples

## Core Principles

- **Reusable Builders**: Create reusable factory functions or builder classes for complex test data.
- **Sensible Defaults**: Use default parameters to handle the most common test cases effortlessly.
- **Easy Customization**: Allow easy overriding of default parameters for specific test scenarios.
- **Improved Readability**: Make tests cleaner and more focused on behavior rather than setup.
- **Reduced Duplication**: Centralize object creation logic to avoid repeating it in every test.

## The Problem: Complex Object Setup in Tests

Without a builder, setting up complex, nested objects for each test is verbose, brittle, and repetitive.

```kotlin
// WITHOUT a builder
@Test
fun `test something with a complex object`() {
    // Arrange
    val customer = mockk<Customer> { every { id } returns "cust123" }
    val product1 = mockk<Product> { every { id } returns "prod1"; every { price } returns 10.0 }
    val product2 = mockk<Product> { every { id } returns "prod2"; every { price } returns 25.5 }
    val order = mockk<Order> {
        every { id } returns "order999"
        every { items } returns listOf(product1, product2)
        every { isShipped } returns false
        every { customer } returns customer
    }
    
    // Act & Assert...
}
```

## The Solution: Test Data Builders

A test data builder is a function or class that constructs complex objects for you, hiding the messy details.

### Simple Builder Function
A simple function with default parameters is often the easiest and most effective approach in Kotlin.

**Builder Function**:
```kotlin
// A builder function for creating a mock Order object
private fun createOrder(
    orderId: String = "order-default",
    isShipped: Boolean = false,
    customer: Customer = mockk(relaxed = true),
    items: List<Product> = listOf(mockk(relaxed = true))
): Order {
    return mockk {
        every { id } returns orderId
        every { this.isShipped } returns isShipped
        every { this.customer } returns customer
        every { this.items } returns items
    }
}
```

**Usage**:
```kotlin
@Test
fun `test with default order`() {
    // Arrange - Clean, simple, uses all defaults
    val order = createOrder()
    
    // Act & Assert...
}

@Test
fun `test with a shipped order`() {
    // Arrange - Customize only what you need
    val order = createOrder(isShipped = true)
    
    // Act & Assert...
}

@Test
fun `test with specific products`() {
    // Arrange
    val customProduct = mockk<Product> { every { name } returns "Special Item" }
    val order = createOrder(items = listOf(customProduct))

    // Act & Assert...
}
```

## Advanced Builder Patterns

### Builder with Optional Nested Parts

Use boolean flags to control the presence of nested objects, making it easy to test null-paths.

```kotlin
// Builder for a complex API response
private fun createApiResponse(
    hasData: Boolean = true,
    hasUser: Boolean = true,
    hasProfile: Boolean = true
): ApiResponse {
    return mockk(relaxed = true) {
        if (hasData) {
            val data = mockk<Data>(relaxed = true)
            if (hasUser) {
                val user = mockk<User>(relaxed = true)
                if (hasProfile) {
                    every { user.profile } returns mockk(relaxed = true)
                } else {
                    every { user.profile } returns null
                }
                every { data.user } returns user
            } else {
                every { data.user } returns null
            }
            every { this.data } returns data
        } else {
            every { this.data } returns null
        }
    }
}
```
**Usage**:
```kotlin
// Default: Full object chain
val response1 = createApiResponse()

// Test case where the user object is null
val response2 = createApiResponse(hasUser = false)

// Test case where the entire data payload is missing
val response3 = createApiResponse(hasData = false)
```

### Scenario-Specific Builders

For clarity, create separate builders for distinct, named scenarios.

```kotlin
private fun createPendingOrder(): Order {
    return createOrder(isShipped = false)
}

private fun createShippedOrderWithMultipleItems(): Order {
    val items = listOf(mockk<Product>(), mockk<Product>())
    return createOrder(isShipped = true, items = items)
}

private fun createEmptyOrder(): Order {
    return createOrder(items = emptyList())
}
```

### Fluent API Builder Class

For extremely complex objects with many optional parameters, a full builder class can provide a highly readable, fluent interface.

```kotlin
class OrderBuilder {
    private var orderId: String = "order-default"
    private var isShipped: Boolean = false
    private var items: List<Product> = listOf(mockk(relaxed = true))

    fun withId(id: String): OrderBuilder {
        this.orderId = id
        return this
    }
    
    fun shipped(): OrderBuilder {
        this.isShipped = true
        return this
    }
    
    fun withItems(vararg products: Product): OrderBuilder {
        this.items = products.toList()
        return this
    }
    
    fun build(): Order {
        return createOrder( // Can reuse the simpler builder function
            orderId = orderId,
            isShipped = isShipped,
            items = items
        )
    }
}

// Usage
val order = OrderBuilder()
    .withId("order-123")
    .shipped()
    .withItems(mockk(), mockk())
    .build()
```

## Best Practices

1.  **Prefer Simple Functions**: Start with a simple builder function. Only move to a full builder class if the number of parameters becomes unmanageable.
2.  **Use Default Parameters**: Provide sensible defaults for all parameters to support the most common ("happy path") test case.
3.  **Keep Builders Focused**: A builder should be responsible for creating one type of complex object.
4.  **Colocate Builders**: Place builder functions inside the test class where they are used. If a builder is needed across multiple test classes, move it to a shared test utility file (e.g., `test/util/TestDataFactory.kt`).
5.  **Reuse Builders**: Compose builders together. A builder for a complex object can call simpler builders for its nested parts.
6.  **Validate Inputs**: In builders with many interacting parameters, use `require` to validate inputs and fail fast if the combination is invalid.

## Benefits of Using Test Data Builders

1.  **Reduced Duplication**: Centralizes object creation logic instead of spreading it across dozens of tests.
2.  **Improved Readability**: Test bodies become much cleaner, focusing on the *Act* and *Assert* steps rather than complex setup.
3.  **Easier Maintenance**: If an object's constructor changes, you only need to update the builder, not every single test.
4.  **Flexibility**: Easily create variations of test data for different scenarios without rewriting all the setup code.

## Troubleshooting

### Problem: My builder function has too many parameters.
**Solution**: This is a sign that a fluent builder class might be a better fit. Alternatively, group related parameters into a small data class.

### Problem: My builder is getting too complex and has too much logic.
**Solution**: Your builder might be doing too much. Break it down into smaller, composable builders. For example, have a `createProduct` builder that the `createOrder` builder can call.

### Problem: The builder isn't flexible enough for a specific edge case.
