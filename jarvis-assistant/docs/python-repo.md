# Agent Instructions

This repository contains a **FastAPI** application written in **Python** that provides an **Agent Service** powered by **Langchain** and **Langgraph**. The service exposes HTTP endpoints for agent execution with MongoDB persistence through Prisma ORM. Langfuse is used for observability and monitoring for the agents.

## Repository Structure

```
├── src/                    # Source code
│   ├── app/                # Application initialization and configuration
│   ├── controllers/        # HTTP route handlers
│   ├── service/            # Business logic and agent implementation
│   ├── models/             # Domain models
│   ├── dto/                # Data Transfer Objects
│   ├── middleware/         # Request/response processing
│   ├── exceptions/         # Error handling
│   ├── commons/            # Shared utilities
│   └── utils/              # Helper functions
├── prisma/                 # Prisma ORM schema and client
├── test/                   # Test suite
└── docs/                   # Documentation
```

## Development Environment

### Environment Setup
- Use Poetry for dependency management when available
- Alternative: Use virtual environment directly with `source .venv/bin/activate`
- Run commands with the `poetry run` prefix or activate venv first
- Keep documentation in sync with code changes

### Virtual Environment Management
```bash
# Activate virtual environment
source .venv/bin/activate

# Install dependencies (if Poetry not available)
pip install -r requirements.txt

# Or use Poetry
poetry install
```

### Server Management
```bash
# Start local development server
./start-local.sh

# Alternative server start
source .venv/bin/activate
gunicorn --config ./gunicorn.conf.py src.app.main:app
```

## Code Quality and Verification

### Mandatory Pre-Commit Steps
1. **Code Formatting**: Always run black formatting after each change
2. **Test Execution**: Run pytest before submitting changes
3. **Code Review**: Verify changes don't break existing functionality

### Key Commands

#### Formatting
```bash
# With Poetry
poetry run black .

# With activated venv
source .venv/bin/activate
black .
```

#### Testing
```bash
# Run all tests
poetry run pytest
# OR
source .venv/bin/activate
pytest

# Run specific test file with verbose output
pytest test/path/to/test_file.py -v

# Run tests in specific directory
pytest test/service/agents/ -v

# Run tests matching pattern
pytest -k "test_pattern" -v
```

**Important**: These validation steps are mandatory to ensure code quality and prevent regressions.

## Testing Best Practices

### Test-Driven Development Workflow
1. Write failing tests first to reproduce issues
2. Implement minimal fix to make tests pass
3. Refactor while keeping tests green
4. Ensure comprehensive test coverage

### Testing Strategies
- **Unit Tests**: Test individual components in isolation using mocks
- **Integration Tests**: Test API endpoints with realistic payloads
- **Edge Cases**: Verify boundary conditions and error scenarios
- **Regression Tests**: Prevent previously fixed bugs from reoccurring

### Mock Usage
- Use mocking to isolate components under test
- Mock external service calls and database operations
- Test both success and failure scenarios
- Verify mock interactions are correct

## API Development and Testing

### Local Server Testing
1. Start the development server
2. Restart server after code changes to ensure latest code is active
3. Test with realistic payloads that mirror production data
4. Verify both success and error responses

### Server Restart Protocol
When testing changes:
```bash
# Kill existing server processes
pkill -f gunicorn

# Restart server
./start-local.sh

# Verify server is running and changes are active
curl http://localhost:8000/health
```

### API Endpoint Testing
```bash
# Example API call
curl -X POST "http://localhost:8000/py/endpoint" \
  -H "Content-Type: application/json" \
  -d '{"key": "value"}'

# Test with authentication if required
curl -X POST "http://localhost:8000/py/endpoint" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d @test_payload.json
```

## Git Workflow and Version Control

### Branch Management
- Work on feature branches, never directly on main
- Use descriptive branch names (e.g., `CB-1234`, `feature/description`)
- Ensure you're on correct branch: `git status`

### Pre-Commit Verification Checklist
- [ ] Code formatted with black
- [ ] All relevant tests passing
- [ ] Changes reviewed with `git diff`
- [ ] Only intended files staged
- [ ] Commit message follows conventions
- [ ] No sensitive data in commits

### Commit Workflow
```bash
# Check current status
git status

# Review changes
git diff

# Format code
black .

# Run tests
pytest test/relevant/test_file.py -v

# Stage specific files
git add src/modified/file.py test/test_file.py

# Commit with descriptive message
git commit -m "Brief description of changes"

# Push to remote branch
git push
```

## Debugging and Troubleshooting

### Error Investigation Process
1. **Reproduce**: Ensure issue can be reproduced consistently
2. **Isolate**: Identify if error is in code, configuration, or data
3. **Debug**: Use logging, debugging tools, and systematic testing
4. **Fix**: Implement targeted fix
5. **Verify**: Confirm fix works and doesn't break other functionality

### Log Analysis
- Check application logs for error patterns
- Monitor external service logs (Langfuse, CloudWatch)
- Use structured logging for better debugging
- Pay attention to stack traces and error contexts

### Common Troubleshooting Steps
1. Restart server after configuration changes
2. Verify environment variables are correctly set
3. Check database connections and external service availability
4. Validate input data format and content
5. Review recent changes that might have introduced issues

## Performance and Monitoring

### Performance Verification
- Monitor API response times
- Check resource usage and memory consumption
- Verify caching behavior is working as expected
- Test with realistic data volumes

### Observability
- Use Langfuse for agent execution monitoring
- Monitor database query performance
- Track external service call latency
- Set up alerts for critical errors

## External Service Integration

### Database Operations
- Test database queries with realistic data
- Verify data integrity and constraints
- Check query performance and optimization
- Test database migration scripts

### Third-Party Services
- Verify API calls to external services work correctly
- Test error handling for service failures
- Validate data transformation between services
- Check authentication and rate limiting

## Common Pitfalls to Avoid

### Development Mistakes
- Skipping tests for "small" changes
- Not restarting server after configuration changes
- Testing with overly simplified or unrealistic data
- Ignoring warnings in test output
- Making changes without understanding dependencies

### Git and Deployment Issues
- Committing without proper verification
- Not checking which branch you're on
- Pushing sensitive information to repository
- Making changes without backing up current state

### Testing Oversights
- Not testing error scenarios and edge cases
- Assuming external services are always available
- Not testing with production-like data
- Ignoring test warnings and deprecation notices

## Documentation Standards

### Code Documentation
- Update docstrings for new functions and classes
- Document complex business logic and algorithms
- Include usage examples for public APIs
- Maintain inline comments for non-obvious code

### Process Documentation
- Document new verification procedures
- Update guides when development processes change
- Share debugging insights and solutions
- Maintain architecture documentation

## Continuous Improvement

### Learning from Issues
- Document root causes of bugs and their solutions
- Update verification practices based on findings
- Share knowledge and learnings with team
- Improve test coverage for problem areas

### Automation Opportunities
- Consider pre-commit hooks for formatting and basic checks
- Explore automated testing improvements
- Look for repetitive manual verification tasks to automate
- Monitor effectiveness of current verification processes

## Quick Reference

### Essential Development Workflow
```bash
# Daily development cycle
source .venv/bin/activate      # Activate environment
black .                        # Format code
pytest test/relevant/ -v       # Run tests
git add changed_files          # Stage changes
git commit -m "description"    # Commit
git push                       # Push to remote
```

### Emergency Debugging
```bash
# Server issues
pkill -f gunicorn             # Kill server
./start-local.sh              # Restart server
tail -f logs/app.log          # Monitor logs

# Test issues
pytest test/failing_test.py -v -s  # Run with output
python -m pdb test_script.py       # Debug interactively
```

For detailed architecture information, see `docs/architecture.md`.

---

This enhanced guide ensures consistent development practices, reduces bugs, and maintains high code quality across the agent service development lifecycle.