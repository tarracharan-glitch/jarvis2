# Gemini Commands

This directory contains TOML-formatted command files for Gemini, converted from Claude's markdown command files.

## Conversion Scripts

### `convert-claude-to-toml.sh`

Converts individual Claude command files (markdown format) to TOML format for Gemini.

**Usage:**

```bash
./convert-claude-to-toml.sh <input_file> <output_file>
```

**Example:**

```bash
./convert-claude-to-toml.sh .claude/commands/kickoff/daily-notes.md daily-notes.toml
```

**What it does:**

1. Extracts the description from YAML frontmatter (or uses filename as fallback)
2. Removes the frontmatter and extracts the main content
3. Replaces `$ARGUMENTS` with `{{args}}` for Gemini compatibility
4. Properly escapes TOML special characters (backslashes and quotes)
5. Creates a TOML file with `description` and `prompt` fields

### `convert-all-claude-commands.sh`

Batch converts all Claude command files to TOML format, maintaining directory structure.

**Usage:**

```bash
./convert-all-claude-commands.sh
```

**What it does:**

- Finds all `.md` files in `../.claude/commands/`
- Converts each to TOML format using the individual converter
- Maintains the same directory structure
- Replaces `.md` extension with `.toml`

## TOML Format

The converted files use this format:

```toml
description = "Command description here"
prompt = """
Multi-line prompt content here with proper escaping
"""
```

## Important Notes

- **TOML Escaping**: The converter automatically handles proper escaping for TOML strings
- **Arguments**: `$ARGUMENTS` in Claude files becomes `{{args}}` in TOML files
- **Directory Structure**: Original folder structure is preserved during batch conversion
- **Overwrite**: Existing TOML files will be overwritten when re-running conversion

## Running Conversions

1. **Single file:**

   ```bash
   ./convert-claude-to-toml.sh ../.claude/commands/r-architect.md r-architect.toml
   ```

2. **All files:**

   ```bash
   ./convert-all-claude-commands.sh
   ```

3. **Make scripts executable:**
   ```bash
   chmod +x convert-claude-to-toml.sh convert-all-claude-commands.sh
   ```
