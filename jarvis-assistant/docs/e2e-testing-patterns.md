# E2E Testing Patterns for Frontend

**Repository**: `repos/frontend/`

## Quick Reference

When writing E2E tests, choose the right data setup pattern based on your test needs.

## Data Setup Patterns

### Pattern 1: Factory-Based API Bootstrapping

**When to use**:
- Testing features that need complex entities with dependencies (e.g., campaigns → initiatives → segments)
- Running tests in parallel (each test needs isolated data)
- Tests that modify entities

**How it works**: Use factory classes to create entities via API before test runs, guaranteed cleanup after.

**Example files**: `tests/fixtures/campaign/initiative-factory.ts`, `test-campaigns-flow.spec.ts`

---

### Pattern 2: UI-Based Creation with Cleanup

**When to use**:
- Testing the creation flow itself (forms, validation, submission)
- Verifying user interactions and UX behavior

**How it works**: Test creates entity through UI, cleanup happens via API utilities.

**Example files**: `test-brandkit.spec.ts`, `test-products.spec.ts`, `tests/utils/test-cleanup.ts`

---

### Pattern 3: Rely on Existing QA Data

**When to use**:
- Read-only operations (viewing lists, details, navigation)
- Sanity checks
- Testing doesn't modify data

**How it works**: Tests use whatever data exists in QA environment (e.g., `.first()` selector).

**Example files**: `test-accounts-flow.spec.ts`, `test-page-loads.spec.ts`

**Risk**: Tests may fail if QA data changes or doesn't exist.

---

### Pattern 4: File-Based Test Data

**When to use**:
- File upload/import testing
- Testing edge cases (invalid formats, size limits)

**How it works**: Test data files committed to repo in `tests/files/` or `tests/fixtures/`.

**Example files**: `test-accounts-import.spec.ts`, `tests/files/Accounts/`

---

## Decision Matrix

| Your Test Needs | Use Pattern |
|-----------------|-------------|
| Testing creation UX/forms | Pattern 2 (UI + Cleanup) |
| Complex entities with dependencies | Pattern 1 (Factory) |
| Viewing/listing pages | Pattern 3 (Existing Data) |
| File uploads/imports | Pattern 4 (File-based) |
| Parallel execution needed | Pattern 1 (Factory) |

---

## Key Conventions

**Entity Naming**: All test-created entities must use `e2e-test-{name}-${Date.now()}` pattern
- Defined in: `tests/utils/constants.ts` as `TEST_PREFIX`
- Why: Easy cleanup, prevents collisions, QA can identify test data

**Authentication**: Shared session stored in `playwright/.auth/storage.json`
- Regenerate: `npm run e2e:auth`
- Test user: `test-user-1@co-builder.com`

**Cleanup**: Always clean up created entities
- Factories: Use `test.afterAll()` with factory cleanup methods
- UI-created: Use utilities from `tests/utils/test-cleanup.ts`
- Global: `tests/utils/auth.teardown.ts` cleans all `e2e-test-*` entities

---

## Common Commands

```bash
# Run all tests
npm run e2e

# Interactive mode
npm run e2e:ui

# Against QA
npm run e2e:qa

# Generate test code
npm run e2e:codegen

# Debug specific test
npx playwright test test-name.spec.ts --debug
```

---

## Best Practices

✅ **DO**:
- Use semantic selectors (role-based, not CSS classes)
- Use `test.step()` for better reporting
- Tag tests (`@sanity`, `@regression`)
- Use factories for complex entities
- Clean up all created data

❌ **DON'T**:
- Hardcode entity names (use timestamp)
- Skip cleanup (causes QA data pollution)
- Use arbitrary `waitForTimeout()` (use explicit waits)
- Modify existing QA data

---

## Reference Files

**Configuration**: `playwright.config.ts`
**Utilities**: `tests/utils/`
**Factories**: `tests/fixtures/`
**Examples**: All `test-*.spec.ts` files in `tests/` directory
