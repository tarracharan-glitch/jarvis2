# Java Backend Local Setup Guide

Complete guide for bringing up the Java backend service on your local machine.

**Repository**: `repos/backend/`

## Overview

The backend is a **Spring Boot multi-module Maven project** with 21 modules. The `application` module is the main entry point that wires and runs all services.

**Main Class**: `ai.cbx1.backend.Application`

## Prerequisites

### 1. Java 21 (Temurin)

The project requires Java 21 (Temurin distribution).

**Setup Script** (macOS):
```bash
cd repos/backend
./scripts/setup-local.sh terminal
```

This will:
- Install Temurin 21 via Homebrew if not present
- Verify Maven Wrapper availability (`./mvnw`)

**Manual Installation**:
```bash
brew install --cask temurin@21
```

### 2. Environment Configuration

**Get `.env` file from a teammate** - it contains credentials and configuration for:
- MongoDB connection (`MONGO_URL`)
- AWS credentials (S3, SQS, SNS)
- External API keys (LinkedIn, G2, Clearbit, etc.)
- Temporal configuration
- Service auth tokens

**Location**: Place `.env` file in `repos/backend/.env`

**Template**: See `.env.example` for all required variables

### 3. MongoDB

The backend requires MongoDB for data storage.

**Options**:
1. **Local MongoDB** (via Docker):
   ```bash
   docker run -d -p 27017:27017 --name mongodb mongo:latest
   ```
   Set in `.env`: `MONGO_URL='mongodb://localhost:27017'`

2. **Remote MongoDB** (QA/Dev):
   Get connection string from teammate and add to `.env`

### 4. Temporal (Optional)

Only needed if working with workflows/async tasks.

**Start Local Temporal**:
```bash
cd repos/backend
./scripts/start-temporal-local.sh
```

This will:
- Install Temporal CLI via Homebrew if missing
- Start Temporal dev server on port 7233
- Create required search attributes (organisationId, tasksExecuted, etc.)

## Running the Backend

### Option 1: Command Line (Recommended)

**Basic Run**:
```bash
cd repos/backend
./scripts/run-local.sh
```

**With Debug Logging**:
```bash
./scripts/run-local.sh --debug
```

**With Temporal Workers**:
```bash
# Start Temporal first (in separate terminal)
./scripts/start-temporal-local.sh

# Then run backend with Temporal support
./scripts/run-local.sh --temporal
```

**In Background**:
```bash
./scripts/run-local.sh --background
# Logs written to: logs/app.log
```

**Custom Port**:
```bash
./scripts/run-local.sh -- --server.port=8081
```

**What the script does**:
1. Loads `.env` file if present
2. Builds the application: `./mvnw -B -pl application -am package -DskipTests`
3. Runs with required JVM flags (`--add-opens` for Java 17+ compatibility)
4. Sets Spring profile to `local` by default
5. Binds to `0.0.0.0:8080`

### Option 2: IntelliJ IDEA

**Setup**:
```bash
./scripts/setup-local.sh intellij
```

Creates `.run/Backend Local.run.xml` configuration with:
- Main class: `ai.cbx1.backend.Application`
- Module: `application`
- VM parameters with required `--add-opens` flags
- Spring profile: `local`
- Debug mode enabled

**Run**: Open IntelliJ → Run Configurations → "Backend Local"

### Option 3: VS Code / Cursor / Windsurf

**Setup**:
```bash
./scripts/setup-local.sh vscode
```

Creates `.vscode/launch.json` with Java debug configuration.

**Run**: F5 or Debug panel → "Run (local)"

## Verification

Once the backend starts, verify it's running:

### Health Check
```bash
curl http://localhost:8080/api/actuator/health
```

Expected response:
```json
{"status":"UP"}
```

### Swagger UI
Open in browser: http://localhost:8080/api/swagger-ui/index.html

Provides interactive API documentation for all endpoints.

### Application Logs

Look for:
```
Started Application in X.XXX seconds
```

## Common Issues

### Port 8080 Already in Use

**Solution 1**: Stop the other process
```bash
lsof -ti:8080 | xargs kill -9
```

**Solution 2**: Run on different port
```bash
./scripts/run-local.sh -- --server.port=8081
```

### MongoDB Connection Errors

**Check**:
1. MongoDB is running (Docker or remote)
2. `.env` has correct `MONGO_URL`
3. Network connectivity to remote MongoDB

**Verify**:
```bash
# For local MongoDB
docker ps | grep mongodb

# For remote, test connection
mongosh "mongodb://your-connection-string"
```

### Temporal Worker Connection Errors

**Only relevant if using `--temporal` flag**

**Solution**:
1. Start Temporal first: `./scripts/start-temporal-local.sh`
2. Verify Temporal UI: http://localhost:8233
3. Then start backend with: `./scripts/run-local.sh --temporal`

### Java Illegal Access / Reflection Errors

**Already handled** by `run-local.sh` script via `--add-opens` flags.

If running manually, include these JVM options:
```
--add-opens java.base/java.time=ALL-UNNAMED
--add-opens java.base/java.math=ALL-UNNAMED
--add-opens java.base/java.lang=ALL-UNNAMED
--add-opens java.base/java.nio=ALL-UNNAMED
--add-opens java.base/sun.misc=ALL-UNNAMED
--add-opens java.base/java.util=ALL-UNNAMED
```

### Build Failures

**Clean build**:
```bash
./mvnw clean package -DskipTests
```

**If specific module fails**:
```bash
# Build just that module and its dependencies
./mvnw -pl <module-name> -am clean package -DskipTests
```

## Project Structure

```
backend/
├── application/          # Main entry point, wires all modules
├── commons/              # Shared utilities, base classes
├── auth/                 # Authentication & authorization
├── targetmanagement/     # Target/audience management
├── campaignmanager/      # Campaign operations
├── enrichment/           # Data enrichment services
├── workflow/             # Temporal workflow definitions
├── workflowsdk/          # Workflow utilities
└── ... (16 more modules)
```

## Development Workflow

1. **Make code changes** in relevant module
2. **Run tests** for that module (see [Maven Test Execution Patterns](../repos/backend/docs/maven-test-execution-patterns.md))
3. **Rebuild and restart**:
   ```bash
   # Stop running backend (Ctrl+C)
   ./scripts/run-local.sh
   ```
4. **Verify changes** via Swagger UI or API calls

## Next Steps

After successful local setup:
- Review [Testing Patterns Guide](../repos/backend/docs/testing-patterns-guide.md) for writing tests
- Check [Architecture](../repos/backend/docs/architecture.md) to understand module relationships
- See [Development Best Practices](../repos/backend/docs/development-best-practices.md) for coding guidelines

## Quick Reference

| Task | Command |
|------|---------|
| Setup (terminal) | `./scripts/setup-local.sh terminal` |
| Run backend | `./scripts/run-local.sh` |
| Run with debug | `./scripts/run-local.sh --debug` |
| Run with Temporal | `./scripts/run-local.sh --temporal` |
| Start Temporal | `./scripts/start-temporal-local.sh` |
| Health check | `curl localhost:8080/api/actuator/health` |
| Swagger UI | http://localhost:8080/api/swagger-ui/index.html |
| Build only | `./mvnw -B -pl application -am package -DskipTests` |
| Clean build | `./mvnw clean package -DskipTests` |

## Known Issues

### MongoDB Connection Not Using .env Variable

**Status**: UNRESOLVED

**Symptom**: Backend starts successfully but tries to connect to `localhost:27017` instead of the MongoDB Atlas URL from `.env` file.

**Evidence**:
```
MongoClient created with settings... hosts=[localhost:27017]
```

**Root Cause**: The `MONGO_URL` environment variable from `.env` is not being picked up by Spring Boot, despite being loaded by `run-local.sh` script.

**Impact**:
- API requests timeout waiting for MongoDB connection
- Returns HTTP 500 errors
- Authentication works (JWT validation successful)
- Application starts but cannot query data

**Current Workaround**: None implemented yet

**Potential Solutions** (not tested):
1. Run local MongoDB: `docker run -p 27017:27017 mongo`
2. Override in `application-local.yml`:
   ```yaml
   spring:
     data:
       mongodb:
         uri: mongodb+srv://...
   ```
3. Pass as JVM system property: `-DMONGO_URL=...`

**Configuration**:
- `.env` has: `MONGO_URL=mongodb+srv://backend-app-user:...@cluster0.iyqxqzy.mongodb.net/backend-db?...`
- `application.yml` expects: `${MONGO_URL:mongodb://localhost:27017}`
- `run-local.sh` loads via: `set -a; source .env; set +a`

## Authentication System Architecture

### Two Separate JWT Systems (NOT Conflicting)

The backend uses **two independent JWT systems** for different purposes:

#### 1. User Authentication (Descope) - For API Requests ✅

**Configuration**:
```yaml
spring:
  security:
    oauth2:
      resourceserver:
        jwt:
          jwk-set-uri: https://api.descope.com/v2/keys/${DESCOPE_PROJECT_ID}
```

**How It Works**:
- Uses Spring Security's built-in OAuth2 Resource Server
- Validates JWT tokens signed by Descope (RS256 algorithm)
- Fetches public keys from Descope's JWK endpoint
- Checks required claims: `oid` (organization ID), `uid` (user ID)

**Token Source**: User login via Descope (frontend)

**Used By**: `AuthorizationFilter` for all API requests with `Authorization: Bearer <token>` header

**Status**: ✅ **WORKING** - Successfully validates Descope tokens

#### 2. Internal Service JWT (Email Service) - For Service-to-Service ⚙️

**Configuration**:
```yaml
app:
  jwt:
    secret: ${JWT_SECRET:jwt-secret}
    issuer: cbx1-email-service  # This appears in logs!
    audience: cbx1-platform
```

**How It Works**:
- Custom `JwtUtil` class in `commons` module
- Uses HMAC-SHA256 (symmetric key) for signing
- For internal microservice communication

**Used By**: Email service and other internal services

**Status**: ℹ️  Separate system, not used for user authentication

**Important**: The `cbx1-email-service` issuer you see in logs is from this system, NOT from user authentication. It's NOT a conflict or misconfiguration.

### Authentication Flow

```
User Request → AuthorizationFilter → JwtDecoder (Spring)
                                    ↓
                         Descope JWK Endpoint
                                    ↓
                          Validates Signature
                                    ↓
                         Extracts Claims (oid, uid)
                                    ↓
                         Sets SecurityContext
                                    ↓
                         Controller Handles Request
```

## Notes

- **Spring Profile**: Default is `local`, can change with `--profile` flag
- **Auto-reload**: Not enabled by default - restart service after code changes
- **Database Migrations**: Applied automatically on startup via Liquibase/Flyway (check application module)
- **Log Level**: Control via `--debug` flag or Spring Boot properties
- **JWT Confusion**: If you see `cbx1-email-service` in logs, that's the internal service JWT, not user auth
