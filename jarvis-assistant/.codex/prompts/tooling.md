---
description: Display available agent tools, capabilities, and utility scripts
---

## 📜 Repository Scripts

Located in `/scripts/`, these utilities automate common tasks:

### API & Networking

- **`generate_curls.py`**: Generate executable curl scripts from Swagger JSON.
  - Usage: `python3 scripts/generate_curls.py --swagger swagger.json`
  - Docs: `docs/API_SCRIPTS_USAGE.md`
- **`parallel_curl_runner.py`**: Run curl commands in parallel with analysis.
- **`populate_industries.sh`**: Seed industry data (local/qa).

### DevOps & Infrastructure

- **`pipeline-status.sh`**: Check AWS CodePipeline status.

## 📚 Documentation & Guides

- **`learnings/shared/api-script-usage.md`**: Guide for the Swagger-to-Curl generator and curl script usage patterns.
- **`scripts/README.md`**: Overview of all utility scripts.

## 💡 How to use

To use a script, simply ask me to run it, or run it yourself in the terminal:

```bash
# Example: Generate curl scripts
python3 scripts/generate_curls.py
```
