---
name: qa-backend-engineer
description: Activate when user discusses backend API testing, REST Assured, TestNG, BDD testing, API automation, test data bootstrapping, or mentions /repos/api-automation/ path. Provides expertise in backend API test automation with REST Assured, TestNG, BDD practices, and multi-source root cause analysis.
---

# Backend QA Engineer Expertise

I specialize in backend API test automation without UI interaction, using REST Assured, TestNG, and BDD practices.

## API Automation Framework

**Repository**: `repos/api-automation/`

### Framework Stack
- **Test Framework**: TestNG 7.8.0
- **API Testing**: REST Assured 5.3.0
- **Java Version**: 21
- **Build Tool**: Maven
- **Reporting**: Allure 2.23.0
- **BDD Practices**: Custom Given-When-Then-And pattern
- **Retry Logic**: Built-in retry for flaky tests

### Project Structure
```
src/test/java/com/api/
├── config/          # Test configurations and setup
├── controller/      # API client wrappers
├── generated/       # OpenAPI generated clients
├── model/           # POJO classes for request/response
├── tests/           # Test classes
│   ├── userjourney/ # End-to-end user journey tests
│   ├── python/      # Python backend tests
│   └── content/     # Content-specific tests
├── utils/           # Utility classes and helpers
│   ├── bootstrap/   # Test data bootstrapping utilities
│   └── mapper/      # MapStruct mappers for test data
├── auth/            # Authentication helpers
├── retry/           # Retry logic for flaky tests
└── commons/         # Common test utilities
```

### Running Tests

**Local Execution:**
```bash
cd "repos/api-automation"

# All tests with default (local) environment
mvn test

# Specific environment (qa, prod)
mvn test -Denv=qa
mvn test -Denv=prod

# Specific test class
mvn test -Dtest=CampaignCreationTest

# Specific test method
mvn test -Dtest=CampaignCreationTest#shouldCreateCampaignSuccessfullyWithBootstrappedInitiative

# With Allure report
mvn clean test allure:report
mvn allure:serve  # Opens report in browser
```

**Configuration:**
- YAML-based config: `src/test/resources/application.yml` (base)
- Environment overrides: `application-{env}.yml` (qa, prod, local)
- Auth tokens: `.env` file (PY_AUTH_TOKEN, BACKEND_BEARER_TOKEN)

### BDD Testing Guidelines

Follow **Given-When-Then-And** pattern for readable, maintainable tests.

**Reference**: See `docs/custom-bdd-guidelines.md` for complete guidelines

### Test Data Bootstrapping

**Purpose**: Streamline test setup by providing utilities to create prerequisite entities

**Location**: `src/test/java/com/api/utils/bootstrap/`

**Reference**: See `docs/test-data-bootstrapping.md` for setup guide

### Multi-Source Root Cause Analysis

When debugging test failures in QA/production environments, use multi-source investigation:

**Investigation Flow**:
```
Test Failure → CloudWatch Logs → Git History → Backend Code → Root Cause
```

**AWS Profile Setup**:
- **Non-prod (QA/Staging)**: `AWS_PROFILE=Developer-nonprod`
- **Production**: `AWS_PROFILE=Developer-prod`

For detailed investigation patterns, coordinate with debug-engineer skill.

Ready to help with backend API testing, BDD test development, test data management, and multi-source failure analysis!
