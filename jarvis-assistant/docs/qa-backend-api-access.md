# QA Backend API Access Guide

This guide covers how to make API requests to the Java backend in the QA environment.

## Prerequisites

1. **VPN Connection**: Must be connected to VPN to access internal QA services
2. **API Key**: The `BACKEND_BEARER_TOKEN` environment variable must be set

## Backend URL

**QA Environment**: `http://java-backend.api.qa.cbx1.internal`

All API endpoints follow the pattern: `/api/g/v1/{module}/{resource}`

## Authentication

The QA backend uses **API Key authentication** via the `X-API-KEY` header.

### Authentication Header Format

```bash
-H "X-API-KEY: ${BACKEND_BEARER_TOKEN}"
```

**⚠️ Common Mistake**: Do NOT use `Authorization: Bearer` - this will result in 401 Unauthorized errors.

## Example cURL Commands

### Basic Pattern

```bash
curl -X {METHOD} http://java-backend.api.qa.cbx1.internal/api/g/v1/{endpoint} \
  -H "Content-Type: application/json" \
  -H "X-API-KEY: ${BACKEND_BEARER_TOKEN}" \
  -d '{...request body...}'
```

### Real Example: Create Test User

```bash
curl -X POST http://java-backend.api.qa.cbx1.internal/api/g/v1/auth/users/test-users \
  -H "Content-Type: application/json" \
  -H "X-API-KEY: ${BACKEND_BEARER_TOKEN}" \
  -d '{
    "email": "test-user@example.com",
    "name": "Test User",
    "orgId": "37536a86-d59b-4229-932e-8e520025425b",
    "roles": ["ADMIN"]
  }'
```

### GET Request Example

```bash
curl -X GET "http://java-backend.api.qa.cbx1.internal/api/g/v1/auth/users/{userId}" \
  -H "X-API-KEY: ${BACKEND_BEARER_TOKEN}"
```

## Environment Variable Setup

The `BACKEND_BEARER_TOKEN` should already be configured in your Docker environment. To verify:

```bash
echo "Token is set: ${BACKEND_BEARER_TOKEN:+YES}"
```

## API Endpoint Discovery

### OpenAPI Documentation

The backend exposes OpenAPI docs at:
- **Swagger UI**: `http://java-backend.api.qa.cbx1.internal/api/swagger-ui`
- **OpenAPI JSON**: `http://java-backend.api.qa.cbx1.internal/api/v3/api-docs`

These endpoints do NOT require authentication (see `AuthorizationConfig.java:9-17`).

### Finding Endpoints in Code

```bash
# Find controller endpoints
grep -r "@PostMapping\|@GetMapping\|@PutMapping\|@DeleteMapping" repos/backend/*/src/main/java --include="*Controller.java"

# Find specific module controllers
find repos/backend -name "*Controller.java" -path "*/auth/*"
```

## Common API Modules

Based on codebase structure:

- `/api/g/v1/auth/*` - Authentication and user management
- `/api/g/v1/targets/*` - Target management
- `/api/g/v1/campaigns/*` - Campaign management
- `/api/g/v1/content/*` - Content generation

## Troubleshooting

### 401 Unauthorized

**Problem**: Request returns 401 status

**Solutions**:
1. ✅ Verify using `X-API-KEY` header (not `Authorization: Bearer`)
2. ✅ Check `BACKEND_BEARER_TOKEN` is set: `echo ${BACKEND_BEARER_TOKEN}`
3. ✅ Ensure VPN is connected
4. ✅ Check endpoint is not excluded from auth (see `AuthorizationConfig.java`)

### Connection Refused

**Problem**: Cannot reach backend

**Solutions**:
1. ✅ Verify VPN connection
2. ✅ Check URL uses internal domain: `*.api.qa.cbx1.internal`
3. ✅ Verify backend services are running (contact team if needed)

### 403 Forbidden

**Problem**: Authenticated but action denied

**Solutions**:
1. Check if operation requires admin role
2. Verify organization context is correct
3. Review endpoint permissions in controller code

## Related Resources

- **Backend Codebase**: `repos/backend/`
- **Python Backend Scripts**: `repos/python-backend/scripts/`
  - See `bulk-user-invite.py` for production-ready API usage examples
- **Authorization Filter**: `repos/backend/application/src/main/java/ai/cbx1/backend/filter/AuthorizationFilter.java`
- **Security Config**: `repos/backend/commons/src/main/java/ai/cbx1/commons/config/AuthorizationConfig.java`

## Production Environment

For production access, the pattern is similar but with different URLs and credentials:
- Contact team for production access details
- Use separate `PROD_*` environment variables
- Exercise extreme caution with production API calls
