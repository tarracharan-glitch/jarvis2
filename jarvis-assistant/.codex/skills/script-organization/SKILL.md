---
name: script-organization
description: Activate when user discusses creating scripts, script organization, script structure, README documentation for scripts, or asks about how to organize scripts in this project. Provides the standard directory-per-script pattern with co-located README.
---

# Script Organization Pattern

**Pattern**: Directory-per-script with co-located README

## Structure

```
scripts/personal/<script-name>/
  ├── README-<script_name>.md
  └── <script_name>.py (or .sh)
```

## README Components

Every script README should include these 10 sections:

1. **Title**: Script name
2. **Purpose**: Problem it solves
3. **Usage**: Command syntax with examples
4. **Parameters**: Detailed parameter descriptions
5. **Examples**: Multiple real-world examples
6. **Output**: Sample outputs for success/failure cases
7. **Workflow**: Step-by-step usage patterns
8. **Requirements**: Dependencies and environment setup
9. **Database/Resource Access**: Connected resources
10. **Related Documentation**: Links to relevant docs

## Why This Pattern

- **Self-contained**: Everything needed in one place
- **Discoverable**: Easy to find and understand
- **Maintainable**: Documentation stays with code
- **Consistent**: Standardized structure across scripts

## Example README Template

```markdown
# <Script Name>

## Purpose

Brief description of what problem this script solves.

## Usage

\`\`\`bash
uv run scripts/personal/<script-name>/<script_name>.py [OPTIONS]
\`\`\`

## Parameters

| Parameter | Required | Description |
|-----------|----------|-------------|
| `--param1` | Yes | Description of param1 |
| `--param2` | No | Description of param2 (default: value) |

## Examples

\`\`\`bash
# Example 1: Basic usage
uv run scripts/personal/<script-name>/<script_name>.py --param1 value

# Example 2: With optional parameters
uv run scripts/personal/<script-name>/<script_name>.py --param1 value --param2 other
\`\`\`

## Output

**Success:**
\`\`\`
Expected output on success
\`\`\`

**Error:**
\`\`\`
Expected output on error
\`\`\`

## Workflow

1. Step one
2. Step two
3. Step three

## Requirements

- Python 3.10+
- Dependencies: list them

## Database/Resource Access

- MongoDB QA/Prod (if applicable)
- External APIs (if applicable)

## Related Documentation

- Link to relevant docs
```

## Location Guidelines

- **Personal scripts**: `scripts/personal/<script-name>/`
- **Shared scripts**: `scripts/<category>/<script-name>/`
- **Skill-specific scripts**: `.claude/skills/<skill-name>/scripts/`

## Running Scripts

Always use `uv run` for Python scripts to ensure correct virtual environment:

```bash
uv run scripts/personal/<script-name>/<script_name>.py [OPTIONS]
```
