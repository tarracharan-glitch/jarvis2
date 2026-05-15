# Personal PR Review Rules

Copy this to: `docs/personal/pr-review-rules.md` and customize.

## Review Philosophy

Define your approach to code reviews:
- Focus areas (security, performance, readability, architecture)
- Review depth (line-by-line vs high-level)
- Communication style (direct vs collaborative)

## Critical Issues (Always Flag)

Examples:
- Security vulnerabilities (injection, XSS, auth bypass)
- Data loss risks
- Breaking API changes without migration path
- Memory leaks or performance regressions
- Missing error handling in critical paths

## Code Quality Standards

### Naming Conventions
- Variables: camelCase, snake_case, etc.
- Functions: verb-noun pattern
- Classes: PascalCase

### Code Structure
- Maximum function length
- Cyclomatic complexity limits
- DRY principle enforcement
- SOLID principles

### Testing Requirements
- Unit test coverage expectations
- Integration test requirements
- E2E test scenarios
- Edge case handling

### Documentation Standards
- When to require code comments
- README updates for new features
- API documentation requirements
- Architecture decision records

## Review Workflow Preferences

### Comment Resolution
- [ ] Acknowledge all comments with reactions
- [ ] Reply to questions before marking resolved
- [ ] Request re-review after addressing feedback

### Approval Criteria
- [ ] All CI checks must pass
- [ ] No unresolved comments
- [ ] Test coverage maintained or improved
- [ ] Documentation updated

## Common Patterns to Flag

Add patterns you frequently encounter:
- `TODO` comments without tickets
- Hardcoded configuration values
- Missing input validation
- Unhandled promise rejections
- Database queries in loops (N+1 problem)

## Language/Framework-Specific Rules

### Python
- Type hints required
- Docstrings for public functions
- PEP 8 compliance

### JavaScript/TypeScript
- TypeScript strict mode
- No `any` types without justification
- Async/await over callbacks

### Java
- Spring Boot best practices
- Proper exception handling
- Stream API usage

## Refactoring Preferences

When to suggest refactoring:
- Code duplication (DRY violations)
- God classes/functions
- Poor separation of concerns
- Technical debt accumulation

## Examples of Good vs Bad Patterns

Add specific examples from your codebase that illustrate your standards.
