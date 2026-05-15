# API Script Usage Guide

This guide explains how to generate and use shell scripts for interacting with the backend API.

## 1. Identify the Endpoint

To find the correct script for an API endpoint:

1.  Open the **Swagger UI** (usually `http://localhost:8080/swagger-ui/index.html`) or inspect the **Swagger JSON**.
2.  Locate the **Controller Name** (e.g., `Global_Industry`, `campaign_controller`). This corresponds to the folder name in `scripts/curls/`.
3.  Find the **Controller Method** of the endpoint (e.g., `getById`, `createEntity`). This is the script filename.

## 2. Generate Scripts

```bash
# Fetch latest swagger definition
curl -s "http://localhost:8080/api/v3/api-docs/" -o swagger.json

# Generate scripts to scripts/curls/
python3 scripts/generate_curls.py
```

## 3. Use the Scripts

All scripts require an authentication token.

### Setup

```bash
export TOKEN="your_jwt_token_here"

# Optional: Override base URL (defaults to http://localhost:8080)
export BASE_URL="https://api.staging.example.com"
```

### Environment URLs

The backend API is available in multiple environments:

- **Local**: `http://localhost:8080` (default)
- **QA**: `http://java-backend.api.qa.cbx1.internal`
- **Production**: `http://java-backend.api.prod.cbx1.internal`

Use the `--base-url` flag or `BASE_URL` environment variable to target different environments.

### Output Formats

**Default: Structured JSON**

By default, scripts output structured JSON with HTTP status and response body:

```bash
./scripts/curls/Global_Industry/get_6.sh --id "uuid"
# Output:
# {
#   "status": 200,
#   "response": {
#     "status": {"code": "CM000", "message": "Success"},
#     "data": {...}
#   }
# }
```

**Raw Mode: Verbose curl**

Use `--raw` flag for verbose curl output with headers and debugging info:

```bash
./scripts/curls/Global_Industry/get_6.sh --id "uuid" --raw
# Output: Calling GET http://...
#         * Host ...
#         > GET /api/...
#         < HTTP/1.1 200
#         {"status":...}
```

### Using Scripts

**GET requests** - Pass required parameters:

```bash
./scripts/curls/Global_Industry/get_6.sh --id "uuid"
```

**POST/PUT requests** - Provide JSON via file:

```bash
echo '{"name": "New Industry"}' > payload.json
./scripts/curls/Global_Industry/createEntity_6.sh --body-file payload.json
```

**Parsing responses** - Use jq to extract data:

```bash
./script.sh --id "uuid" | jq '.response.data'
```

**Note:** For `updateById` operations, only the fields to be updated need to be provided (partial updates supported).

### Script Naming Convention

Generated scripts may have numeric suffixes (e.g., `getById_6.sh`, `getById_18.sh`) due to swagger operationId conflicts. Always use `ls` to find the correct script:

```bash
# Find the right script for a controller
ls scripts/curls/persona_controller/ | grep getById
# Output: getById_6.sh

ls scripts/curls/account_controller/ | grep getById
# Output: getById_18.sh
```
