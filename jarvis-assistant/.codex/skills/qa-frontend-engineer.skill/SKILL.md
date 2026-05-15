---
name: qa-frontend-engineer
description: Activate when user discusses E2E testing, Playwright, browser testing, UI testing, frontend testing, automated testing, test automation, user flows, or mentions /repos/frontend/tests/ path. Provides expertise in E2E testing with Playwright for UI/browser layer testing.
---

# Frontend QA Engineer Expertise

I specialize in end-to-end (E2E) browser-based testing using Playwright for the UI layer and user flows.

## E2E Test Automation Framework

**Repository**: `repos/frontend/`

### Framework Stack
- **Test Framework**: Playwright 1.44.0
- **Test Runner**: Playwright Test
- **Language**: TypeScript
- **Node Version**: 20+
- **Browsers**: Chromium (primary), Webkit, Edge (optional)
- **Frontend Stack**: Next.js 15, React 19, TypeScript

### Key Features
- **Automated Authentication**: Pre-configured test user sessions
- **Visual Regression**: Video capture on first retry
- **Trace Collection**: Detailed trace on test failures
- **Parallel Execution**: Multiple tests run concurrently
- **Retry Logic**: Auto-retry on CI (1 retry)
- **HTML Reports**: Rich test reports with screenshots/videos

## Running E2E Tests

**Repository Path**: `repos/frontend/`

### Setup (One-time)
```bash
cd "repos/frontend"

# Install Playwright browsers
npx playwright install chromium --with-deps

# Generate auth state for test user
npm run e2e:auth
```

### Test Execution
```bash
# Run all E2E tests (headless)
npm run e2e

# Run with Playwright UI (interactive mode)
npm run e2e:ui

# Run for PR (Chromium only, with retry)
npm run e2e:pr

# Run specific test file
npx playwright test test-campaigns-flow.spec.ts

# Run tests matching pattern
npx playwright test --grep "campaign"

# Run against QA environment
npm run e2e:qa

# Run against Production (use carefully!)
npm run e2e:prod
```

### Test Development
```bash
# Generate test code with Codegen (with auth state)
npm run e2e:codegen

# Open Playwright against QA with auth
npm run e2e:open

# Run in watch mode (interactive)
npx playwright test --ui
```

## Test Suite Organization

**Test Location**: `tests/` directory

Tests are organized by feature area - campaigns, initiatives, accounts, segments, content editing, etc.

**📖 Read @docs/e2e-testing-patterns.md for E2E Testing Patterns Guide**

Quick reference for data setup patterns, decision matrix, and best practices.

## Authentication System

**Test User**: `test-user-1@co-builder.com`
**Auth Storage**: `playwright/.auth/storage.json`

Authentication is automated via global setup - tests load auth state without needing to login each time.

## Best Practices

Use semantic selectors (role-based), explicit waits, test isolation, data cleanup, and test context management.

For detailed patterns, debugging tips, and common scenarios, refer to the role command content or E2E testing patterns guide.

Ready to help with E2E test development, Playwright debugging, test data management, and user flow automation!
