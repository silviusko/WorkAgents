# Agent Skill Creation Examples

This document contains detailed examples and patterns for creating Agent Skills.

## Example 1: Simplifying a Long Skill

### Before Optimization

**File**: `coroutine-testing/SKILL.md` (502 lines)

**Problem**: Contains many detailed code examples that exceed 500-line recommendation.

**Content Structure**:
```markdown
## Use Case Testing Patterns

### Basic Use Case Test
[50 lines of detailed code example]

### Use Case with Normal and Exception Flow
[80 lines of detailed code examples]

### Suspend Function with Delay
[40 lines of detailed code]

### Flow with Multiple Dependencies
[60 lines of detailed code]

### Testing Flow Combine Operations
[50 lines of detailed code]

### Testing Flow with flatMapLatest
[40 lines of detailed code]

### Testing Coroutine Cancellation
[50 lines of detailed code]

### SuspendCoroutine Testing Pattern
[60 lines of detailed code]

### Error Callback Handling
[40 lines of detailed code]

### Testing Time-Dependent Operations
[30 lines of detailed code]
```

### After Optimization

**File**: `coroutine-testing/SKILL.md` (267 lines)

**Solution**: Moved detailed examples to `references/EXAMPLES.md`

**Main SKILL.md Structure**:
```markdown
## Use Case Testing Patterns

### Basic Pattern
```kotlin
@Test
fun `useCase should return expected result`() = runTest {
    // Arrange
    val useCase = createUseCase(this)
    coEvery { dependency.method(any()) } returns expectedResult
    
    // Act
    val result = useCase.invoke(input)
    
    // Assert
    assertEquals(expectedValue, result.property)
    coVerify { dependency.method(any()) }
}
```

### Use Case Testing Best Practices
- Each UseCase should have complete test coverage
- Test normal flow and exception flow
- Verify dependency calls and return values
- Use `TestScope` to create use case
- Test boundary conditions (null, empty, edge cases)

For detailed examples, see [references/EXAMPLES.md](references/EXAMPLES.md).
```

**References/EXAMPLES.md Structure**:
```markdown
# Coroutine Testing Examples

## Use Case Testing Examples

### Basic Use Case Test
[Full detailed example]

### Use Case with Normal and Exception Flow
[Full detailed examples]

## Suspend Function Testing Examples
[All detailed examples]

## Flow Testing Examples
[All detailed examples]

## Coroutine Cancellation Examples
[All detailed examples]

## Callback-Based Suspend Function Examples
[All detailed examples]

## Time-Dependent Operations Examples
[All detailed examples]
```

## Example 2: Skill with Executable Scripts

### Structure

```
test-coverage/
├── SKILL.md
├── scripts/
│   ├── check_package_coverage.py
│   ├── find_class_coverage.py
│   ├── find_low_coverage.py
│   └── generate_coverage_report.py
└── references/
    └── PYTHON_COMMANDS.md
```

### Main SKILL.md Content

```markdown
## Coverage Analysis Tools

### Using Python Scripts

Executable Python scripts are available in `scripts/` directory for common coverage analysis tasks:

**1. Check Package Coverage:**
```bash
python3 scripts/check_package_coverage.py com/mycompany/project/feature/viewmodel
```

**2. Find Class Coverage:**
```bash
python3 scripts/find_class_coverage.py MyBusinessDelegate
```

**3. Find Low Coverage Classes:**
```bash
# Find classes below 80% coverage (default)
python3 scripts/find_low_coverage.py

# Find classes below custom threshold
python3 scripts/find_low_coverage.py 70
```

**4. Generate Overall Coverage Report:**
```bash
python3 scripts/generate_coverage_report.py
```

All scripts use the default XML report location:
```
build/reports/kover/report.xml
```

### Python Command Reference

For detailed Python commands and advanced analysis functions, see [references/PYTHON_COMMANDS.md](references/PYTHON_COMMANDS.md).
```

### Script Example

**File**: `scripts/check_package_coverage.py`

```python
#!/usr/bin/env python3
"""
Check coverage for a specific package.

Usage:
    python3 check_package_coverage.py <package_path>

Example:
    python3 check_package_coverage.py com/mycompany/project/feature/viewmodel
"""

import xml.etree.ElementTree as ET
import sys
import os

DEFAULT_XML_PATH = 'build/reports/kover/report.xml'

def check_package_coverage(xml_path, target_package):
    """Check coverage for a specific package."""
    if not os.path.exists(xml_path):
        print(f"Error: XML file not found: {xml_path}")
        print("Please generate coverage report first:")
        print("  ./gradlew koverXmlReport")
        sys.exit(1)
    
    try:
        tree = ET.parse(xml_path)
        root = tree.getroot()
        
        found = False
        for package in root.findall('.//package'):
            if package.get('name') == target_package:
                found = True
                line_covered = int(package.get('line-covered', '0'))
                line_missed = int(package.get('line-missed', '0'))
                total = line_covered + line_missed
                coverage = (line_covered / total * 100) if total > 0 else 0
                
                print(f'Package: {target_package}')
                print(f'Coverage: {coverage:.1f}% ({line_covered}/{total})')
                break
        
        if not found:
            print(f"Error: Package '{target_package}' not found in coverage report")
            sys.exit(1)
            
    except ET.ParseError as e:
        print(f"Error: Failed to parse XML file: {e}")
        sys.exit(1)
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 check_package_coverage.py <package_path> [xml_path]")
        print("\nExample:")
        print("  python3 check_package_coverage.py com/mycompany/project/feature/viewmodel")
        sys.exit(1)
    
    target_package = sys.argv[1]
    xml_path = sys.argv[2] if len(sys.argv) > 2 else DEFAULT_XML_PATH
    
    check_package_coverage(xml_path, target_package)
```

## Example 3: Skill with Multiple Reference Files

### Structure

```
unit-test-writing-standards/
├── SKILL.md
└── references/
    └── REFERENCE.md
```

### Main SKILL.md References

```markdown
## Core Principles

Unit tests in your project must follow these standards:
- **AAA Pattern**: Arrange-Act-Assert structure
- **Meaningful Assertions**: No `assertTrue(true)` or empty tests
- **Clear Naming**: Descriptive test method names using backticks
- **Single Responsibility**: Each test verifies one behavior
- **Independence**: Tests are independent and don't rely on execution order

For detailed reference material including callback testing, Flow testing patterns, MockK advanced usage, and ViewModel testing deep dive, see [references/REFERENCE.md](references/REFERENCE.md).
```

### Reference File Organization

**File**: `references/REFERENCE.md`

```markdown
# Unit Test Writing Standards - Detailed Reference

## Callback Testing Techniques

[Detailed callback testing content]

## Flow Testing Patterns

[Detailed Flow testing content]

## MockK Advanced Usage

[Detailed MockK content]

## ViewModel Testing Deep Dive

[Detailed ViewModel testing content]

## Coverage Analysis Guide

[Detailed coverage analysis content]

## Common Patterns and Solutions

[Common patterns and solutions]
```

## Example 4: Frontmatter Validation

### Valid Frontmatter Examples

**Example 1: Minimal Required Fields**
```yaml
---
name: pdf-processing
description: Extract text and tables from PDF files, fill forms, merge documents. Use when working with PDF documents or when the user mentions PDFs, forms, or document extraction.
---
```

**Example 2: With Optional Fields**
```yaml
---
name: test-coverage
description: Guide for test coverage analysis and improvement in a software project. Covers Kotlin Kover usage, coverage thresholds, report interpretation, and strategies for improving coverage. Includes Python scripts for XML report parsing. Use when analyzing test coverage, identifying gaps, or planning test improvements.
license: Proprietary
compatibility: Requires Kotlin Kover (Gradle), Python 3.6+. Designed for a software project.
metadata:
  author: your-team
  version: "1.0"
  project: Your Project Name
---
```

### Invalid Frontmatter Examples

**❌ Invalid Name (uppercase)**
```yaml
---
name: PDF-Processing  # Error: uppercase not allowed
description: ...
---
```

**❌ Invalid Name (starts with hyphen)**
```yaml
---
name: -pdf-processing  # Error: cannot start with hyphen
description: ...
---
```

**❌ Invalid Name (consecutive hyphens)**
```yaml
---
name: pdf--processing  # Error: consecutive hyphens not allowed
description: ...
---
```

**❌ Name Mismatch**
```yaml
---
name: different-name  # Error: doesn't match directory name "skill-name"
description: ...
---
```

## Example 5: Content Organization Pattern

### Pattern: Core + References

**Main SKILL.md Structure:**
```markdown
# Skill Name

## Core Principles
[Core concepts - 50 lines]

## Basic Patterns
[Basic examples - 100 lines]

## Advanced Topics
[Summary with references - 50 lines]

For detailed examples, see [references/EXAMPLES.md](references/EXAMPLES.md).
For comprehensive reference, see [references/REFERENCE.md](references/REFERENCE.md).

## Best Practices
[Best practices summary - 50 lines]

## Troubleshooting
[Troubleshooting guide - 50 lines]

## Quick Reference
[Quick reference table - 20 lines]

Total: ~370 lines ✅
```

**References Structure:**
```
references/
├── EXAMPLES.md      # 200+ lines of detailed examples
├── REFERENCE.md     # 300+ lines of comprehensive reference
└── PATTERNS.md      # 150+ lines of advanced patterns
```

## Example 6: Validation Script

### Validation Checklist Script

**File**: `scripts/validate_skill.sh`

```bash
#!/bin/bash
# Validate Agent Skill structure and content

SKILL_DIR=$1

if [ -z "$SKILL_DIR" ]; then
    echo "Usage: $0 <skill-directory>"
    exit 1
fi

echo "=== Validating $SKILL_DIR ==="

# Check SKILL.md exists
if [ ! -f "$SKILL_DIR/SKILL.md" ]; then
    echo "❌ SKILL.md not found"
    exit 1
fi
echo "✅ SKILL.md exists"

# Check YAML frontmatter
if ! grep -q "^---" "$SKILL_DIR/SKILL.md"; then
    echo "❌ YAML frontmatter not found"
    exit 1
fi
echo "✅ YAML frontmatter found"

# Check name field
NAME=$(grep "^name:" "$SKILL_DIR/SKILL.md" | sed 's/name: //' | tr -d ' ')
DIR_NAME=$(basename "$SKILL_DIR")

if [ "$NAME" != "$DIR_NAME" ]; then
    echo "❌ Name mismatch: '$NAME' != '$DIR_NAME'"
    exit 1
fi
echo "✅ Name matches directory: $NAME"

# Check description field
if ! grep -q "^description:" "$SKILL_DIR/SKILL.md"; then
    echo "❌ Description field not found"
    exit 1
fi
echo "✅ Description field found"

# Check file length
LINES=$(wc -l < "$SKILL_DIR/SKILL.md")
if [ $LINES -gt 500 ]; then
    echo "⚠️  File length: $LINES lines (exceeds 500 recommended)"
else
    echo "✅ File length: $LINES lines"
fi

echo "=== Validation Complete ==="
```

## Example 7: Splitting Content from Existing Documentation

### Original Documentation

**File**: `<your-module>/src/test/AGENTS.md` (694 lines)

**Content**: Comprehensive unit testing documentation covering:
- Test checklist
- MockK best practices
- Coroutine testing
- ViewModel testing
- Coverage analysis
- Tool usage

### Skill Organization Strategy

**Created 6 specialized skills:**

1. `unit-test-writing-standards/` - Test checklist, AAA pattern, naming conventions
2. `mockk-testing/` - MockK usage, callback testing
3. `coroutine-testing/` - Coroutine and Flow testing
4. `viewmodel-testing/` - ViewModel and Repository testing
5. `test-coverage/` - Coverage analysis and tools
6. `unit-test-execution/` - Test execution commands

**Each skill:**
- Focused on specific topic
- Under 500 lines (after optimization)
- Uses references for detailed content
- Follows progressive disclosure

## Best Practices Summary

### Content Organization

1. **Start Simple**: Begin with core concepts in main file
2. **Add Details Later**: Move detailed content to references as needed
3. **Keep Main Focused**: Main file should be readable and actionable
4. **Reference Clearly**: Use clear references to detailed content

### File Length Management

1. **Monitor Regularly**: Check file length during development
2. **Identify Patterns**: Look for long code blocks or comprehensive references
3. **Move Strategically**: Move detailed examples, not core concepts
4. **Update References**: Always update main file when moving content

### Progressive Disclosure

1. **Metadata First**: Essential info in frontmatter
2. **Core Content**: Main concepts in SKILL.md
3. **Details on Demand**: Detailed content in references
4. **Scripts When Needed**: Executable code in scripts/