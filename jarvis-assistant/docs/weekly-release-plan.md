# Weekly Release Automation - Complete Plan

**Created**: December 15, 2024
**Status**: Implementation Complete - Ready for Testing
**Version**: 1.0

---

## Table of Contents

1. [Overview](#overview)
2. [Goals](#goals)
3. [Architecture](#architecture)
4. [Tooling Strategy](#tooling-strategy)
5. [Directory Structure](#directory-structure)
6. [Configuration Files](#configuration-files)
7. [Script Specifications](#script-specifications)
8. [Workflow](#workflow)
9. [weekly-release.md Structure](#weekly-releasemd-structure)
10. [Error Handling](#error-handling)
11. [Future Enhancements](#future-enhancements)
12. [Implementation Status](#implementation-status)

---

## Overview

The Weekly Release Automation system streamlines the process of creating production releases across multiple GitHub repositories. It automates repository scanning, PR creation, release tagging, and contributor tracking, while keeping Claude Code as the orchestration engine.

### Key Principles

1. **GitHub CLI Only**: No local repository cloning - all operations via GitHub API/CLI
2. **Claude as Orchestrator**: Claude reads and executes tasks from `weekly-release.md`
3. **Notion Optional**: System works standalone; Notion integration can be added later
4. **State Tracking**: `weekly-release.md` serves as both task list and audit trail
5. **Error Handling**: Stop on failures, ask user for guidance

---

## Goals

### Primary Goals
- ✅ Automate weekly production releases across 5 repositories
- ✅ Track sync-production PRs that need merging
- ✅ Create standardized release PRs (main → production)
- ✅ Generate GitHub release tags with auto-generated notes
- ✅ Extract and track contributors per repository
- ✅ Generate Notion-ready release notes

### Secondary Goals
- ✅ Maintain complete audit trail in `weekly-release.md`
- ✅ Enable Claude to orchestrate entire process
- ✅ Provide clear manual checkpoints for user
- ✅ Handle errors gracefully with user input
- 🔮 Optional: Auto-populate Notion (future)

---

## Architecture

### High-Level Flow

```
User: ./scripts/release/init-release.sh
         ↓
   [Interactive: Select release captains]
         ↓
   [Automated: Scan repositories via GitHub API]
         ↓
   [Automated: Find sync-production PRs]
         ↓
   weekly-release.md generated
   (Pre-populated with analysis)
         ↓
User: "Claude, execute weekly-release.md"
         ↓
┌─────────────────────────────────────┐
│ Claude Orchestration Engine         │
├─────────────────────────────────────┤
│ 1. Read weekly-release.md           │
│ 2. Parse current phase/status       │
│ 3. Execute pending tasks            │
│ 4. Update weekly-release.md         │
├─────────────────────────────────────┤
│ Phase 1: ✅ Already complete        │
│ Phase 2: ⏸️ Stop if sync PRs exist │
├─────────────────────────────────────┤
│ [User merges sync PRs]              │
│ User: "Continue"                    │
├─────────────────────────────────────┤
│ Phase 3: Create release PRs         │
│ Phase 4: Create release tags        │
│ Phase 5: Extract contributors       │
│ Phase 5: Generate release notes     │
└─────────────────────────────────────┘
         ↓
   Release Complete ✅
   - weekly-release.md (complete audit trail)
   - GitHub PRs created
   - GitHub release tags created
   - Notion-ready content in markdown
```

### Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    User Interaction Layer                    │
├─────────────────────────────────────────────────────────────┤
│  init-release.sh  →  weekly-release.md  →  Claude Code      │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                   Core Automation Scripts                    │
├─────────────────────────────────────────────────────────────┤
│  repo-scanner.sh         │  Find repos with changes         │
│  sync-pr-finder.sh       │  Detect sync PRs                 │
│  release-pr-creator.sh   │  Create main→production PRs      │
│  release-tagger.sh       │  Create GitHub releases          │
│  contributor-extractor.sh│  Extract commit authors          │
│  utils.sh                │  Common utilities                │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                    External Services                         │
├─────────────────────────────────────────────────────────────┤
│  GitHub API/CLI          │  All git operations              │
│  Notion API (Future)     │  Optional: Auto-populate         │
└─────────────────────────────────────────────────────────────┘
```

---

## Tooling Strategy

### GitHub Operations: GitHub CLI (`gh`)

**Why**:
- Already installed, no setup needed
- Direct API access
- Perfect for scripting
- No local repository cloning required

**Operations**:
```bash
# Remote branch comparison (no cloning!)
gh api repos/CBX1/backend/compare/production...main

# Find PRs by branch pattern
gh pr list --search "head:sync/production-to-main"

# Create PRs
gh pr create --base production --head main

# Create releases with auto-generated notes
gh release create TAG --target production --generate-notes

# Get PR/commit details
gh pr view 123 --json commits,author
```

### Notion Operations: Manual (Notion MCP Optional)

**Current Approach**:
- Scripts generate Notion-ready markdown in `weekly-release.md`
- User copies to Notion manually
- Fast to implement, no MCP setup needed

**Future Enhancement**:
- Add Notion MCP server
- Auto-populate Notion release page
- Fully automated end-to-end

**Why Manual First**:
- Faster implementation (no MCP complexity)
- Core automation works standalone
- Can test and iterate quickly
- Notion integration adds ~2-3 hours of work

---

## Directory Structure

```
scripts/release/
├── init-release.sh                    # Main entry point
├── weekly-release.md                  # Generated task manifest (gitignored)
├── lib/
│   ├── utils.sh                       # Common utilities
│   ├── repo-scanner.sh                # Scan repos via GitHub API
│   ├── sync-pr-finder.sh              # Find sync/production-to-main PRs
│   ├── release-pr-creator.sh          # Create main→production PRs
│   ├── release-tagger.sh              # Create GitHub release tags (after PRs merged)
│   └── contributor-extractor.sh       # Extract contributors from commits
├── config/
│   ├── repositories.txt               # List of GitHub repo URLs
│   └── user-mapping.json              # User mapping (GitHub + Notion IDs)
├── templates/
│   └── weekly-release-template.md     # Template for task manifest
└── output/
    ├── repo-scan-YYYYMMDD-HHMMSS.json
    ├── sync-prs-YYYYMMDD-HHMMSS.json
    ├── release-prs-YYYYMMDD-HHMMSS.json
    ├── releases-YYYYMMDD-HHMMSS.json
    └── contributors-YYYYMMDD-HHMMSS.json
```

---

## Configuration Files

### 1. `config/repositories.txt`

Simple text file with one GitHub repository URL per line.

```
# GitHub Repositories for Weekly Release
# Format: One repository URL per line

https://github.com/CBX1/python-backend
https://github.com/CBX1/backend
https://github.com/CBX1/frontend
https://github.com/CBX1/rpa-backend
https://github.com/CBX1/hermes
```

**Purpose**: Define which repositories to include in releases

### 2. `config/user-mapping.json`

Consolidated user mapping with GitHub usernames and optional Notion IDs.

```json
{
  "users": [
    {
      "name": "Arun Kumar",
      "github_username": "arun-github",
      "notion_user_id": ""
    },
    {
      "name": "Subash Thirumaran",
      "github_username": "subash-gh",
      "notion_user_id": ""
    },
    {
      "name": "Ashutosh Shah",
      "github_username": "ashutosh-gh",
      "notion_user_id": ""
    },
    {
      "name": "Hrishi Preetham",
      "github_username": "hrishi-gh",
      "notion_user_id": ""
    }
  ],
  "release_captains": [
    "Subash Thirumaran",
    "Ashutosh Shah",
    "Hrishi Preetham",
    "Arun Kumar"
  ],
  "last_updated": "2024-12-15"
}
```

**Purpose**:
- Map GitHub usernames to display names
- List available release captains
- Store Notion user IDs (for future integration)

---

## Script Specifications

### `init-release.sh` - Main Entry Point

**Purpose**: Initialize weekly release process

**Process**:
1. Prompt user to select release captains (multi-select)
2. Calculate release date and tag name
3. Execute `repo-scanner.sh` - scan all repositories
4. Execute `sync-pr-finder.sh` - find sync PRs
5. Generate `weekly-release.md` from template
6. Populate Phase 1 with scan results
7. Display summary and next steps

**Output**: `weekly-release.md` with pre-populated repository analysis

**User Interaction**: Interactive captain selection

---

### `lib/utils.sh` - Common Utilities

**Functions**:
- `log_info/success/warning/error` - Colored logging
- `check_required_commands` - Verify dependencies
- `parse_github_url` - Extract org/repo from URL
- `get_repo_name` - Extract repository name
- `get_current_date/formatted_date/tag_date` - Date utilities
- `read_repositories` - Parse config/repositories.txt
- `read_user_mapping` - Parse config/user-mapping.json
- `get_github_username/display_name` - User mapping
- `select_from_list` - Interactive selection menu
- `write_output` - Save JSON to output directory
- `check_gh_auth` - Verify GitHub CLI authentication
- `validate_json` - JSON validation

**Exports**: All functions and variables for use in other scripts

---

### `lib/repo-scanner.sh` - Repository Scanner

**Purpose**: Scan repositories for main vs production differences (NO LOCAL CLONING)

**Process**:
1. Read repositories from `config/repositories.txt`
2. For each repository:
   - Check if main and production branches exist
   - Call: `gh api repos/{org}/{repo}/compare/production...main`
   - Parse: commits_ahead, commits_behind, commit list
3. Build JSON output with repository status

**Output JSON**:
```json
{
  "scan_date": "2024-12-15",
  "scan_time": "10:30:15",
  "total_repos": 5,
  "repos_with_changes": 4,
  "repositories": [
    {
      "name": "backend",
      "org": "CBX1",
      "repo": "backend",
      "url": "https://github.com/CBX1/backend",
      "has_changes": true,
      "commits_ahead": 12,
      "commits_behind": 0,
      "status": "ahead",
      "commits": [...]
    }
  ]
}
```

**Key Feature**: Uses GitHub API - no local cloning!

---

### `lib/sync-pr-finder.sh` - Sync PR Finder

**Purpose**: Find open PRs with branch pattern `sync/production-to-main-*`

**Process**:
1. Read repositories from config
2. For each repository:
   - Search: `gh pr list --search "head:sync/production-to-main" --state open`
   - Extract PR details
3. Build JSON output with found PRs

**Output JSON**:
```json
{
  "search_date": "2024-12-15",
  "search_time": "10:31:20",
  "total_sync_prs": 2,
  "sync_prs": [
    {
      "repo_name": "backend",
      "repo_full": "CBX1/backend",
      "number": 123,
      "url": "https://github.com/CBX1/backend/pull/123",
      "title": "Sync production to main",
      "headRefName": "sync/production-to-main-20241210",
      "createdAt": "2024-12-10T10:00:00Z"
    }
  ]
}
```

---

### `lib/release-pr-creator.sh` - Release PR Creator

**Purpose**: Create main→production PRs for repositories with changes

**Arguments**:
- `$1`: Release date (DD-MM-YYYY format)
- `$2`: (Optional) Path to repo scan JSON file

**Process**:
1. Read repositories with changes (from scan or new scan)
2. For each repository:
   - Create PR: `gh pr create --base production --head main`
   - Title: "Production Release @DD-MM-YYYY"
   - Body: Auto-generated with checklist
3. Build JSON output with PR URLs

**Output JSON**:
```json
{
  "release_date": "15-12-2024",
  "created_at": "2024-12-15T10:45:00Z",
  "total_prs": 4,
  "successful_prs": 4,
  "failed_prs": 0,
  "release_prs": [
    {
      "repo_name": "backend",
      "repo_full": "CBX1/backend",
      "pr_url": "https://github.com/CBX1/backend/pull/456",
      "pr_number": "456",
      "commits_ahead": 12,
      "success": true
    }
  ]
}
```

---

### `lib/release-tagger.sh` - GitHub Tag Creator

**Purpose**: Create GitHub release tags on production branch (after release PRs are merged)

**Arguments**:
- `$1`: Tag name (e.g., stable-prod-15-dec-2024)
- `$2`: (Optional) Path to release PRs JSON file

**Pre-requisite**: ALL release PRs from Phase 3 must be MERGED

**Process**:
1. Verify all release PRs are merged (blocks if any are open)
2. For each repository with merged PR:
   - Create full release: `gh release create TAG --target production --generate-notes --latest`
   - Handle existing tags gracefully
3. Build JSON output with release URLs

**Output JSON**:
```json
{
  "all_merged": true,
  "merged_count": 4,
  "tag_name": "stable-prod-15-dec-2024",
  "created_at": "2024-12-15T11:00:00Z",
  "total_releases": 4,
  "successful_releases": 4,
  "failed_releases": 0,
  "releases": [
    {
      "repo_name": "backend",
      "repo_full": "CBX1/backend",
      "tag": "stable-prod-15-dec-2024",
      "url": "https://github.com/CBX1/backend/releases/tag/stable-prod-15-dec-2024",
      "success": true,
      "already_existed": false
    }
  ]
}
```

---

### `lib/contributor-extractor.sh` - Contributor Extractor

**Purpose**: Extract unique contributors from release commits

**Arguments**:
- `$1`: (Optional) Path to repo scan JSON file

**Process**:
1. Read commit data from repository scan
2. For each repository:
   - Extract unique commit authors
   - Map GitHub usernames to display names (from user-mapping.json)
   - Deduplicate contributors
3. Build JSON output grouped by repository

**Output JSON**:
```json
{
  "extracted_at": "2024-12-15T11:15:00Z",
  "total_unique_contributors": 8,
  "contributors_by_repo": {
    "backend": [
      {
        "github_username": "user1",
        "display_name": "User One"
      }
    ],
    "frontend": [...]
  },
  "all_contributors": [...]
}
```

---

## Workflow

### Initial Setup (One-Time)

```bash
# 1. Navigate to project
cd /home/jarvis/jarvis-assistant

# 2. Review and update configuration
vim scripts/release/config/repositories.txt
vim scripts/release/config/user-mapping.json

# 3. Make scripts executable
chmod +x scripts/release/init-release.sh
chmod +x scripts/release/lib/*.sh

# 4. Verify GitHub CLI authentication
gh auth status
```

---

### Weekly Release Process

#### Step 1: Initialize Release

```bash
cd /home/jarvis/jarvis-assistant
./scripts/release/init-release.sh
```

**What happens**:
1. Prompts for release captain selection
2. Scans all repositories via GitHub API
3. Finds sync-production PRs
4. Generates `weekly-release.md` with Phase 1 complete

**Output**:
```
============================================
   Release Initialization Complete!
============================================

📋 Release Summary:
   Release Date: December 15, 2024
   Release Captains: Subash Thirumaran, Ashutosh Shah
   Tag Name: stable-prod-15-dec-2024
   Repositories with Changes: 4
   Sync PRs Found: 2

📄 Generated File: scripts/release/weekly-release.md

⚠️  Manual Action Required: Merge 2 sync PR(s) before proceeding

🤖 Next Steps:
   1. Review the generated weekly-release.md
   2. Merge the sync PRs listed in the file
   3. Tell Claude: 'Execute weekly-release.md'

✨ Claude will orchestrate the rest of the release process!
```

---

#### Step 2: Execute with Claude

**User**: "Claude, execute weekly-release.md"

**Claude's Actions**:

1. **Read `weekly-release.md`**
   - Parse YAML frontmatter
   - Identify current phase and status

2. **Phase 1: Already Complete ✅**
   - Review pre-populated scan results
   - Verify repositories to release

3. **Phase 2: Manual Action Check ⏸️**
   - If sync PRs exist:
     - Stop execution
     - Notify user: "Please merge these sync PRs before continuing"
     - Wait for user to say "Continue"
   - If no sync PRs:
     - Proceed directly to Phase 3

4. **Phase 3: Create Release PRs**
   - Execute: `./scripts/release/lib/release-pr-creator.sh 15-12-2024`
   - Parse JSON output
   - Update weekly-release.md with PR URLs
   - Create table of created PRs
   - **STOP HERE**: Notify user to manually merge the release PRs
   - Wait for user to say "PRs merged" or run `/c-release tag`

5. **Phase 4: Create Release Tags (After PRs Merged)**
   - Triggered by user running `/c-release tag` after merging PRs
   - Execute: `./scripts/release/lib/release-tagger.sh stable-prod-15-dec-2024`
   - Script verifies all PRs are merged before proceeding
   - Parse JSON output
   - Update weekly-release.md with release URLs

6. **Phase 5: Extract Contributors**
   - Execute: `./scripts/release/lib/contributor-extractor.sh`
   - Parse JSON output
   - Generate dynamic contributor tables (one per repository)
   - Populate release notes section

7. **Final Summary**
   - Fill "Service Release Details" table
   - Update status to "✅ COMPLETE"
   - Present final release notes ready for Notion

---

#### Step 3: Copy to Notion (Manual)

**User**: Copy the "Release Notes" section from `weekly-release.md` to Notion

The generated markdown is formatted exactly as Notion expects:
- Release captains
- Service table with PR and release links
- Dynamic contributor tables (one per service)
- Action items checklist

---

## weekly-release.md Structure

### YAML Frontmatter

```yaml
---
release_date: "2024-12-15"
release_date_formatted: "15-12-2024"
release_day: "Sunday"
tag_name: "stable-prod-15-dec-2024"
release_captains: ["Subash Thirumaran", "Ashutosh Shah"]
status: "in_progress"
---
```

### Document Sections

```markdown
# Weekly Release - December 15, 2024

**Release Captains**: Subash Thirumaran, Ashutosh Shah
**Status**: 🟡 IN PROGRESS

## Phase 1: Repository Analysis ✅
- Task 1.1: Scan Repositories (completed)
- Task 1.2: Find Sync PRs (completed)

## Phase 2: Manual Action Required ⏸️
- Lists sync PRs to merge
- Waits for user confirmation

## Phase 3: Create Production Release PRs ⏳
- Task 3.1: Create Release PRs (pending)
- Claude executes and updates

## Phase 4: Create Release Tags ⏳
- Task 4.1: Create GitHub Tags (pending)
- Claude executes and updates

## Phase 5: Extract Contributors ⏳
- Task 5.1: Extract Contributors (pending)
- Claude populates contributor tables

## Release Summary 📊
- Service Release Details table
- Final status

## Release Notes (Copy to Notion) 📋
- Formatted exactly for Notion
- Service table
- Dynamic contributor tables per service
- Action items checklist
```

### Claude Execution Instructions

Built into the template with clear steps for Claude:
1. How to parse the file
2. How to execute each phase
3. What to do with JSON output
4. How to update the file
5. When to stop and wait for user
6. Error handling approach

---

## Error Handling

### Script-Level Error Handling

All scripts:
- Use `set -e` to exit on errors
- Check required commands with `check_required_commands`
- Verify GitHub authentication before operations
- Validate JSON output before writing
- Log errors with clear messages
- Return non-zero exit codes on failure

### Claude-Level Error Handling

When Claude detects a script failure:
1. **Stop Execution**: Don't proceed to next task
2. **Read Error**: Parse error message from script output
3. **Notify User**: Show error details
4. **Ask for Guidance**: "Task X failed with error: [details]. What would you like to do?"
5. **Options**:
   - Retry: Re-run the failed task
   - Skip: Mark task as failed, continue with other repos
   - Abort: Stop release process

### Common Error Scenarios

| Error | Cause | Resolution |
|-------|-------|------------|
| GitHub auth failed | `gh` not authenticated | User runs `gh auth login` |
| PR creation failed | Branch already has open PR | User closes old PR or script skips |
| Tag already exists | Previous release with same date | Script uses existing tag |
| API rate limit | Too many GitHub API calls | Wait and retry |
| Repository not found | Wrong URL or permissions | User fixes config |

---

## Future Enhancements

### Notion MCP Integration (Optional)

When ready to automate Notion:

1. **Set up Notion MCP**
   - Run: `./scripts/setup-notion-mcp.sh` (already created)
   - Configure integration with limited database access
   - Only share Release Notes database

2. **Update user-mapping.json**
   - Add Notion user IDs for all users
   - Map GitHub usernames to Notion users

3. **Create `lib/notion-api.sh`**
   - Create release page in database
   - Populate service table with PR/release links
   - Add contributor rows to tables
   - Add release captain @mentions

4. **Add Phase 6 to Template**
   ```markdown
   ## Phase 6: Sync to Notion ⏳

   ### Task 6.1: Create Notion Release Page
   **Command**: `./scripts/release/lib/notion-api.sh create-release-page`
   ```

5. **Benefits**:
   - Fully automated end-to-end
   - No manual copy/paste
   - Direct team visibility
   - Historical tracking in Notion

**Why Later**:
- Core automation works without it
- Faster to test and iterate
- Can add when user has time for Notion setup
- Doesn't block current implementation

---

## Implementation Status

### ✅ Completed

- [x] Directory structure created
- [x] Configuration files (repositories.txt, user-mapping.json)
- [x] `lib/utils.sh` - Common utilities
- [x] `lib/repo-scanner.sh` - Repository scanner
- [x] `lib/sync-pr-finder.sh` - Sync PR finder
- [x] `lib/release-pr-creator.sh` - Release PR creator
- [x] `lib/release-tagger.sh` - GitHub tag creator (creates tags after PRs merged)
- [x] `lib/contributor-extractor.sh` - Contributor extractor
- [x] `templates/weekly-release-template.md` - Task manifest template
- [x] `init-release.sh` - Main entry point
- [x] Documentation (this file)

### ⏳ Pending

- [ ] Make scripts executable (`chmod +x`)
- [ ] Test `init-release.sh` with real repositories
- [ ] Test Claude execution of weekly-release.md
- [ ] Validate JSON outputs
- [ ] Test error handling scenarios
- [ ] Update GitHub usernames in user-mapping.json
- [ ] Create README.md for scripts/release/

### 🔮 Future (Optional)

- [ ] Set up Notion MCP
- [ ] Create `lib/notion-api.sh`
- [ ] Add Phase 6 to template
- [ ] Test end-to-end with Notion
- [ ] Build GitHub→Notion user mapping

---

## Testing Checklist

### Pre-Flight Checks

```bash
# 1. Verify GitHub CLI
gh auth status
gh repo list CBX1 --limit 5

# 2. Verify jq installed
jq --version

# 3. Verify perl (for multiline sed)
perl --version

# 4. Check repository access
gh api repos/CBX1/backend/compare/production...main
```

### Test Scenarios

1. **Happy Path: No Sync PRs**
   - Run `init-release.sh`
   - Select release captains
   - Verify weekly-release.md generated
   - No sync PRs found
   - Execute with Claude
   - All phases complete successfully

2. **With Sync PRs**
   - Sync PRs exist in weekly-release.md
   - Claude stops at Phase 2
   - User merges PRs
   - User says "Continue"
   - Claude completes remaining phases

3. **Error Handling: PR Already Exists**
   - Release PR already open
   - Script reports error
   - Claude asks user what to do
   - User chooses to skip repo

4. **Error Handling: Tag Already Exists**
   - Tag with same name exists
   - Script detects and uses existing
   - Continues without error

5. **Contributor Mapping**
   - Some GitHub users not in user-mapping.json
   - Script uses GitHub username as display name
   - No errors, continues

---

## Key Design Decisions

### 1. Remote-Only Operations
**Decision**: Use GitHub API, no local cloning
**Why**: Faster, simpler, no disk space needed, always up-to-date

### 2. Claude as Orchestrator
**Decision**: Scripts output JSON, Claude updates markdown
**Why**: Leverages Claude's strengths, keeps scripts simple, enables complex logic

### 3. Notion Manual First
**Decision**: Defer Notion automation to Phase 2
**Why**: Faster initial implementation, test core functionality first, MCP adds complexity

### 4. Single weekly-release.md
**Decision**: One file per release, not archived
**Why**: Simplifies workflow, user can archive manually, keeps git history clean

### 5. Dynamic Contributor Tables
**Decision**: Generate tables only for repos with changes
**Why**: Cleaner, more relevant, matches actual release scope

### 6. Stop on Errors
**Decision**: Don't continue past failures
**Why**: Prevents cascading issues, gives user control, maintains audit trail

---

## Success Criteria

The system is successful when:

1. ✅ User can run `init-release.sh` and get complete analysis
2. ✅ Claude can read and execute weekly-release.md autonomously
3. ✅ All PRs created correctly (main → production)
4. ✅ All release tags created with proper names
5. ✅ Contributors extracted and displayed correctly
6. ✅ Release notes ready to copy to Notion
7. ✅ Entire process takes < 10 minutes
8. ✅ Errors handled gracefully with user guidance
9. ✅ Complete audit trail in weekly-release.md
10. ✅ Can run weekly without issues

---

## Maintenance

### Weekly
- Run release process
- Review any errors/issues
- Update user-mapping.json if new contributors

### Monthly
- Review output/ directory, clean old JSON files
- Update documentation if workflow changes
- Check for GitHub CLI updates

### As Needed
- Add new repositories to config/repositories.txt
- Update user-mapping.json with new team members
- Enhance scripts based on learnings

---

## Support & Troubleshooting

### Common Issues

**Issue**: "GitHub CLI is not authenticated"
**Fix**: Run `gh auth login`

**Issue**: "Repository not found"
**Fix**: Check repository URL in config/repositories.txt

**Issue**: "PR creation failed: already exists"
**Fix**: Close existing PR or use different branch

**Issue**: "Missing required commands: jq"
**Fix**: Install jq: `apt-get install jq` (or appropriate package manager)

**Issue**: "weekly-release.md not generated"
**Fix**: Check init-release.sh output for errors

### Debug Mode

Enable verbose logging:
```bash
set -x  # Add to top of script
./scripts/release/init-release.sh
```

View JSON outputs:
```bash
ls -la scripts/release/output/
cat scripts/release/output/repo-scan-*.json | jq .
```

---

## Appendix

### File Permissions

All scripts must be executable:
```bash
chmod +x scripts/release/init-release.sh
chmod +x scripts/release/lib/*.sh
```

### JSON Output Structure

All scripts output JSON to:
- stdout (for piping)
- `output/` directory (for debugging)

### Naming Conventions

- Scripts: `kebab-case.sh`
- Functions: `snake_case`
- Variables: `UPPER_SNAKE_CASE` (constants), `lower_snake_case` (variables)
- JSON fields: `snake_case`

---

**Document Version**: 1.0
**Last Updated**: December 15, 2024
**Status**: Ready for Implementation
**Next Steps**: Make scripts executable → Test workflow → Iterate
