# Coverage Verification — Kover Policy

Detailed rules for test coverage thresholds and reporting using Kotlin Kover.

## Core Policy

- **Default Threshold**: 80% Line / 80% Branch coverage required.
- **Enforcement**: Mandatory for Domain and Data layers. Presentation is recommended.
- **Exemptions**: Requires ADR + Owner/Expiry/Reason + link in `walkthrough.md`.

## Multi-Module Configuration

In multi-module projects, ensure `verify_kover_threshold.sh` looks at the correct XML:
- **`KOVER_XML_GLOB`**: Space-separated paths to `report.xml` files.
- **`GRADLE_KOVER_TASK`**: The root aggregate task (e.g. `koverXmlReport` or `koverDomainDataReport`).

## Package Exclusions (`KOVER_EXCLUDE_PACKAGE_PREFIXES`)

Use prefix-based exclusions for non-logic code:
- `…remote.dto` (Data Transfer Objects)
- `…di` (Hilt/Dagger wiring)
- `…presentation` (If waiving Compose UI coverage)

## Forbidden Exclusions (Gaming)

Do NOT exclude production classes to pass thresholds:
- `*RepositoryImpl*`
- `*UseCase*`
- `*ViewModel*`
- Domain models / Value objects

The correct fix for low coverage is **more tests** or **refactoring for testability**.

## Retry Loop & Supplement

Gate verification attempts 1 and 2. Between attempts, it runs `scripts/coverage_supplement_tests.sh` to refresh reports.
- **Attempt 1**: Initial threshold check.
- **Supplement**: Refresh tests/reports.
- **Attempt 2**: Final threshold check.
