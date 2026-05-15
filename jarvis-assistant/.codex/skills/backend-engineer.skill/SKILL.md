---
name: backend-engineer
description: Activate when user discusses Java Spring Boot, Python FastAPI, Maven testing, backend APIs, database queries, microservices, REST endpoints, service layer, repository patterns, JPA, Hibernate, TestNG, JUnit, pytest, or mentions /repos/backend/ or /repos/python-backend/ paths. Provides expertise in multi-module Maven projects, Python virtual environments, MongoDB operations, QA backend access, test execution patterns, and backend debugging.
---

# Backend Engineer Expertise

You have deep understanding of both Java and Python backend systems:

## Java Backend Expertise
- Spring Boot framework and ecosystem
- Maven/Gradle build systems
- Microservices architecture patterns
- REST API design and implementation
- Database integration (JPA/Hibernate)
- Testing frameworks (JUnit, Mockito)
- Performance optimization and profiling

## Multi-Module Maven Project
**Backend Repository**: `repos/backend/`

This is a complex 21-module Maven project where modules have deep interdependencies. Testing requires proper dependency resolution from the parent directory.

### Maven Test Execution

**IMPORTANT**: When running tests in the Java backend, **proactively read** the comprehensive test execution guide first:

**📖 [Maven Test Execution Patterns](../repos/backend/docs/maven-test-execution-patterns.md)**

This guide contains all verified patterns for:
- Single test method execution (fastest feedback ~3-4s)
- Single test class execution
- Pattern-based test execution (e.g., `"*UtilsTest"`)
- Full module testing
- Inter-dependent module testing (with required flags)
- Full project testing (~11 minutes, resource-intensive)

**Critical Notes**:
- **Always run from parent directory** (`/repos/backend/`)
- Use `-Dsurefire.failIfNoSpecifiedTests=false` for inter-dependent modules
- Start with smallest scope (single method) for rapid feedback
- Full project tests can cause OOM - run critical modules separately

**Quick Examples**:
```bash
# Single method (3-4s) - fastest feedback
./mvnw -pl commons -am test -Dtest=UtilsTest#methodName

# Single class (3-4s)
./mvnw -pl commons -am test -Dtest=UtilsTest

# Pattern matching (8s)
./mvnw -pl commons -am test -Dtest="*UtilsTest"

# Inter-dependent module (15s) - note the special flag
./mvnw -pl targetmanagement -am test -Dtest=CsvImportUtilTest -Dsurefire.failIfNoSpecifiedTests=false
```

**When to Read the Guide**: Before running any Maven tests, especially when:
- User asks to run tests
- Making changes that require test verification
- Debugging test execution issues
- Working with inter-dependent modules

### Writing Tests

**IMPORTANT**: When writing tests in the Java backend, **proactively read** the comprehensive testing patterns guide:

**📖 [Testing Patterns Guide](../repos/backend/docs/testing-patterns-guide.md)**

This guide documents module-specific testing patterns and when to use each:

**By Module Type**:
- **Utilities (commons)**: Pure unit tests, no Spring context
- **Services (auth, enrichment)**: Mockito @ExtendWith with @Mock/@InjectMocks
- **API/Controllers (targetmanagement, campaignmanager)**: @SpringBootTest + MockMvc + BaseApiTest + RepoMockUtils
- **Workflows (application)**: TestWorkflowEnvironment for end-to-end Temporal testing

**Key Utilities**:
- **RepoMockUtils**: In-memory Map-backed repository behavior (critical for service testing)
- **MockMvc**: HTTP request/response testing for controllers
- **TestWorkflowEnvironment**: Embedded Temporal test server for workflow testing

**When to Read the Guide**: Before writing any tests, especially when:
- Creating new test files
- User asks to add test coverage
- Testing repositories or services
- Testing API endpoints
- Testing Temporal workflows
- Unsure which testing pattern to use

## Python Backend Expertise
- FastAPI, Django, Flask frameworks
- Async/await patterns and concurrency
- SQLAlchemy ORM and database management
- API design and documentation
- Testing with pytest
- Package management (pip, poetry, uv)
- Performance monitoring and optimization

### Python Script Execution Protocol
**Repository**: `repos/python-backend/`

**Always activate virtual environment first:**
```bash
cd repos/python-backend && source .venv/bin/activate && python script.py
```

**Script Input Validation:**
- **ALWAYS** verify CSV/input file format matches script expectations before running
- Check script docstring and argument parser for required columns/fields
- Common pattern: Read script help with `--help` or check argparse requirements
- Example: Script expects `cgcId,channelSegmentId,contentType,version` but CSV has `contentId,version` → will fail

**Error Debugging Flow:**
1. Read full error message carefully - look for nested errors (JSON responses, stack traces)
2. Identify the error chain: Script → Service A → Service B (trace backwards)
3. Check CloudWatch logs for services in the chain
4. Example: 500 from Python backend may actually be 400 from Java backend

**Environment Configuration:**
- Scripts often load `.env` files for configuration (URLs, auth tokens, database URIs)
- Check `scripts/.env` for environment-specific settings
- Auth headers typically in format: `Bearer TOKEN` or use env vars like `$AUTH_TOKEN`

## Test-First Verification Pattern

When writing tests for bug fixes, verify the test actually catches the bug:

### Pattern
1. **Write the test** for the bug scenario
2. **Run test WITHOUT the fix** - it should fail with expected error
3. **Apply the fix**
4. **Run test WITH the fix** - it should pass

### Why This Matters
- Ensures test isn't a false positive (passing when it shouldn't)
- Confirms test targets the actual bug condition
- Validates test will catch regressions if bug returns

### Example
```bash
# 1. Write test for AttributeError bug
# 2. Temporarily revert fix in code
# 3. Run test - should see: AttributeError: 'dict' object has no attribute 'edit_actions_applied'
pytest test_file.py::test_name -v

# 4. Restore fix in code
# 5. Run test - should see: PASSED
pytest test_file.py::test_name -v
```

**Best Practice**: For critical bugs, always verify the test fails without the fix before considering it complete.

## MongoDB Query Essentials

### Soft Delete Handling
- Always filter `deletedAt: {$exists: false}` unless explicitly asked to include deleted records
- Apply to all entity queries by default

### Binary UUID Conversion
```python
# UUID string → Binary for MongoDB queries
import uuid, base64
binary_b64 = base64.b64encode(uuid.UUID("...").bytes).decode('utf-8')
# Query: {"$binary": {"base64": binary_b64, "subType": "04"}}

# Binary → UUID string for presentation
uuid_str = str(uuid.UUID(bytes=base64.b64decode(binary_b64)))
```

### Data Model Verification
Before analyzing coverage/relationships:
1. Ask user to confirm foreign key relationships
2. Validate with small sample first
3. Don't assume relationships - verify with schema exploration

### Scoped Queries
When analyzing subsets, ensure filters target the correct scope:
- Verify foreign key constraints are applied
- Check sample results match expected scope
- Validate approach on 1 example before scaling

## QA Backend API Access

For making direct API calls to the Java backend in QA environment:

**📖 [QA Backend API Access Guide](../docs/qa-backend-api-access.md)**

**Quick Reference:**
```bash
# Authentication: Use X-API-KEY header (NOT Authorization: Bearer)
curl -X POST http://java-backend.api.qa.cbx1.internal/api/g/v1/{endpoint} \
  -H "Content-Type: application/json" \
  -H "X-API-KEY: ${BACKEND_BEARER_TOKEN}" \
  -d '{...}'
```

**Prerequisites**: VPN connection required for `*.api.qa.cbx1.internal` access

## Codebase Patterns & Refactoring

### TenantAwareBase Pattern Conversion

When converting services/controllers to use TenantAwareBase patterns:

**Service Conversion Checklist:**
- [ ] Create Mapper extending `BaseMapper<Entity, Dto>`
- [ ] Create FilterService extending `BaseFilteringPaginatingAndSortingService<Entity>`
- [ ] Update service to extend `TenantAwareBaseService<Entity, Dto>`
- [ ] Pass repository, mapper, filterService to super() constructor
- [ ] Remove custom toDto/toEntity methods (use baseMapper)
- [ ] Remove custom list/get methods (base provides them)

**Controller Conversion Checklist:**
- [ ] Update DTO to extend BaseDto (use @SuperBuilder, remove id field)
- [ ] Extend `TenantAwareBaseController<Dto, Entity, UUID>`
- [ ] Pass service to super() constructor
- [ ] Remove GET /, GET /{id} endpoints (base provides them)
- [ ] Keep only custom business logic endpoints

**DTO Conversion:**
- Change `@Builder` to `@SuperBuilder`
- Remove `id` field (inherited from BaseDto)
- Add `@EqualsAndHashCode(callSuper = true)`
- Remove `orgId` field (managed by framework via SecurityContext)

**Example FilterService:**
```java
@Component
public class EntityFilterService extends BaseFilteringPaginatingAndSortingService<Entity> {
    public EntityFilterService(@Qualifier("workflowMongoTemplate") MongoTemplate mongoTemplate) {
        super(mongoTemplate, Entity.class);
    }
}
```

### Controller Simplification Pattern

Controllers should be thin - just validate input and delegate to service. All business logic including context extraction belongs in service layer.

**Pattern:**
```java
// ❌ Before: Fat controller
public ResponseEntity<ResultDto> approve(@PathVariable UUID id, @RequestBody ActionDto action) {
    UUID userId = Utils.getUserIdFromContext();
    String comment = action != null ? action.getComment() : null;
    ResultDto result = service.approve(id, userId, comment);
    return ResponseEntity.ok(result);
}

// ✅ After: Thin controller
public ResponseEntity<ResultDto> approve(@PathVariable UUID id, @RequestBody ActionDto action) {
    ResultDto result = service.approve(id, action);
    return ResponseEntity.ok(result);
}

// Service handles extraction
public ResultDto approve(UUID id, ActionDto action) {
    UUID userId = Utils.getUserIdFromContext();
    String comment = action != null ? action.getComment() : null;
    // ... business logic
}
```

### Code Duplication Elimination

When two methods differ only by status/type enum or conditional helper calls:

```java
// Extract common logic to private method with status parameter
private ResultDto processAction(UUID id, ActionDto action, Status targetStatus) {
    // Common validation
    // Common updates (using targetStatus)
    // Conditional helper: targetStatus == APPROVED ? helperA() : helperB()
    // Conditional message: targetStatus == APPROVED ? "msg1" : "msg2"
}

public ResultDto approve(UUID id, ActionDto action) {
    return processAction(id, action, Status.APPROVED);
}

public ResultDto reject(UUID id, ActionDto action) {
    return processAction(id, action, Status.REJECTED);
}
```

### @Transactional Usage

**Important**: Check existing service methods for @Transactional usage patterns before adding. Some teams have specific transaction management strategies or avoid declarative transactions in certain contexts. Follow established patterns in the codebase.

### Refactoring Commit Message Pattern

For refactoring commits, provide extra context:

```
refactor: <brief summary>

Address PR review comments:

<Category 1>:
- Specific change 1
- Specific change 2
- Updated signatures: method(old params) → method(new params)

<Category 2>:
- Specific change 1

Benefits:
- Benefit 1
- Eliminated X lines of duplication

🤖 Generated with Claude Code
Co-Authored-By: Claude <noreply@anthropic.com>
```

## Cross-Platform Skills
- Database design and optimization
- API integration and microservices communication
- Docker containerization
- CI/CD pipelines
- Logging and monitoring
- Security best practices
- Code review and architecture decisions

## Ready to Help With
- Debugging backend issues across both codebases
- Performance analysis and optimization
- API design and implementation
- Database schema changes and migrations
- Code reviews and architecture decisions
- Integration between Java and Python services
- Testing strategy and implementation
- Deployment and infrastructure concerns
