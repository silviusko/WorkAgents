# Kover & coverage — detailed guide

## Coverage Requirements

Setting clear coverage goals is the first step. These are common baseline targets, which can be adjusted based on project needs.

### Threshold Standards
- **Line Coverage**: 90%+
- **Branch Coverage**: 90%+
- **Method Coverage**: 95%+
- **Class Coverage**: 100% (all new/modified classes should have tests)

## Generating Coverage Reports

Kotlin/Android projects typically use **Kotlin Kover** with Gradle.

### Basic Commands

**Generate XML / HTML (root or module):**
```bash
./gradlew koverXmlReport
./gradlew koverHtmlReport
```

**View HTML Report (paths vary by project layout):**
```bash
open build/reports/kover/html/index.html
# or module-specific: <module>/build/reports/kover/html/index.html
```

### Report Locations (Kover)

- **HTML Report**: `build/reports/kover/html/index.html` (or under a subproject `build/` tree)
- **XML Report**: `build/reports/kover/report.xml` (merged when configured at root)

## Interpreting a Coverage Report

### Key Metrics

- **Line Coverage**: (Executed lines / Total lines). Measures which lines of code were executed.
- **Branch Coverage**: (Executed branches / Total branches). Measures which decision points (e.g., `if`/`else`) were tested. This is often more important than line coverage.
- **Method Coverage**: (Executed methods / Total methods).
- **Class Coverage**: (Tested classes / Total classes).

### Color Coding in HTML Reports

- **Red / uncovered**: Uncovered branch or line. Add tests for the missing path.
- **Yellow / partial**: Partially covered branch (e.g. short-circuit logic).
- **Green**: Covered line or branch.

## Coverage Analysis Process

### Step 1: Generate the Report
```bash
./gradlew koverXmlReport
```

### Step 2: Identify Low-Coverage Classes
1. Open the HTML report.
2. Navigate through your project's package structure.
3. Identify classes with coverage below your target (e.g., < 90%).
4. Prioritize classes with critical business logic or those that are newly developed.

### Step 3: Analyze Uncovered Code
1. Open a low-coverage class in the report.
2. Review uncovered markers to understand what's being missed.
3. Ask why the code isn't being tested. Is it a missing scenario? Is the code dead and can be removed?

### Step 4: Add Test Cases
1. Write tests for the identified uncovered paths.
2. Focus on boundary conditions (nulls, empty lists, zero, max values).
3. Test error and exception-handling paths.
4. Ensure all logical branches are covered.

### Step 5: Verify Improvement
1. Re-generate the coverage report.
2. Confirm that the coverage percentage has increased and the target thresholds are met.

## Strategies for Improving Coverage

### Strategy 1: Focus on Low-Hanging Fruit
- Find classes with the lowest coverage percentages and start there.
- Address classes with simple, uncovered logic first to build momentum.

### Strategy 2: Analyze and Categorize Gaps
- Look for patterns in uncovered code. Are you consistently missing null checks? Exception handling?
- If you find dead code that is truly unreachable, remove it. This also improves coverage.
- If code is hard to test, consider refactoring it for better testability (e.g., by extracting pure functions).

### Strategy 3: Be Systematic
- Test the "happy path" (normal flow).
- Test all exception handling paths.
- Test boundary values (min, max, empty, null).
- Verify interactions with mocked dependencies.

## Example: Custom Analysis Tools

For large projects, parsing the XML report can be very effective.

### Example Python Scripts
If your project generates **`report.xml`** (Kover), you can use the bundled helpers:

**1. Check a specific package's coverage:**
```bash
python3 scripts/check_package_coverage.py com/mycompany/feature/viewmodel
```

**2. Find a specific class's coverage:**
```bash
python3 scripts/find_class_coverage.py MyBusinessDelegate
```

**3. Find all classes below a certain threshold:**
```bash
python3 scripts/find_low_coverage.py 80
```

Default XML path in scripts: **`build/reports/kover/report.xml`** (override if your layout differs).

## Common Coverage Issues

### Issue 1: Low Line Coverage
**Problem**: Many lines are not being executed.
**Solution**: Add tests for the uncovered functions or logic paths. Pay special attention to conditional blocks and error handling.

### Issue 2: Low Branch Coverage
**Problem**: An `if` statement is tested, but not its corresponding `else`. A `switch` or `when` has untested cases.
**Solution**: Write specific tests that force execution down each logical path.

### Issue 3: High Coverage, Low Quality
**Problem**: The coverage numbers look good, but the tests are weak (e.g., they run code but have no assertions).
**Solution**: Coverage is a guide, not a goal in itself. Focus on writing meaningful tests that verify behavior. Code reviews should check for tests without assertions.

## Best Practices

1. **Integrate with CI/CD**: Automatically run coverage checks in your build pipeline. You can even configure it to fail the build if coverage drops below a certain threshold.
2. **Focus on Quality, Not Just Numbers**: 100% coverage doesn't mean the code is bug-free. A meaningful test with good assertions is better than a dozen lines of "coverage" with no validation.
3. **Prioritize Critical Paths**: Ensure your most critical business logic has the highest coverage and the most robust tests.
4. **Regularly Review Reports**: Make coverage review a team habit. It helps identify blind spots and areas for improvement.

## Troubleshooting

### Coverage Report Isn't Generated
1. Ensure your tests are actually running and passing. A failing test run might prevent the report from being generated.
2. Check that the **Kover** Gradle plugin is applied and **`koverXmlReport`** (or **`koverHtmlReport`**) completes successfully.

### Coverage is Lower Than Expected or 0%
1. Again, verify tests are running.
2. Check Kover filters and module inclusion so executed code maps to the expected sources.
