# Unit test — review checklist

Load when **reviewing** unit tests. Report **Summary** → **Findings** grouped by **error** / **warning** / **info** → **Top 3** fixes.

## Error

- [ ] Missing `// Arrange`, `// Act`, or `// Assert` section comments on any test.
- [ ] `assertTrue(true)`, empty assert block, or assert that only checks object non-null right after construction with no behavior exercised.
- [ ] Test name does not follow `` `method should … when …` `` (or equivalent readable sentence in backticks).
- [ ] Multiple unrelated top-level `*Test` classes in one file (violates one-class-per-file rule unless explicit team waiver).
- [ ] Tests depend on execution order or shared mutable state between tests.

## Warning

- [ ] `// Act` performs more than one logical operation (harder to debug failures).
- [ ] Assertion is weak relative to spec (e.g. only checks size, not content, when spec demands both).
- [ ] Commented-out or empty test body left in file — should be deleted.

## Info

- [ ] Could use clearer scenario naming or split into two tests for two behaviors.
- [ ] Arrange block could use a test data builder (**test-data-builder-pattern**).

## Final pass (authoring)

- [ ] Every test has `// Arrange`, `// Act`, `// Assert`.
- [ ] `// Act` is a single logical operation.
- [ ] `// Assert` has at least one meaningful assertion.
- [ ] Name follows `` `… should … when …` ``.
- [ ] One public `*Test` class per file (unless documented exception).
