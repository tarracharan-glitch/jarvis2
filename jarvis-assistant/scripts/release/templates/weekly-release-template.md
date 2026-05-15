---
release_date: "{{RELEASE_DATE}}"
release_date_formatted: "{{RELEASE_DATE_FORMATTED}}"
release_day: "{{RELEASE_DAY}}"
tag_name: "{{TAG_NAME}}"
release_captains: {{RELEASE_CAPTAINS_JSON}}
status: "in_progress"
slack_thread_url: "{{SLACK_THREAD_URL}}"
slack_channel_id: "{{SLACK_CHANNEL_ID}}"
slack_thread_ts: "{{SLACK_THREAD_TS}}"
---

# Weekly Release - {{RELEASE_DATE_DISPLAY}}

**Release Captains**: {{RELEASE_CAPTAINS_LIST}}
**Release Date**: {{RELEASE_DAY}}, {{RELEASE_DATE_DISPLAY}}
**Status**: 🟡 IN PROGRESS

---

## Phase 1: Repository Analysis ✅

### Task 1.1: Scan Repositories
**Status**: completed
**Executed**: {{SCAN_TIMESTAMP}}

**Results**:
{{REPO_SCAN_TABLE}}

**Repositories to Release**: {{REPOS_TO_RELEASE_COUNT}} ({{REPOS_TO_RELEASE_LIST}})

---

### Task 1.2: Find Sync-Production PRs
**Status**: completed
**Executed**: {{SYNC_PR_TIMESTAMP}}

{{SYNC_PR_SECTION}}

---

## Phase 2: Manual Action Required ⏸️

{{PHASE2_CONTENT}}

---

## Phase 2.5: Verify Release Go-Ahead ⏳

### Task 2.5.1: Check Slack Approvals
**Status**: pending
**Slack Thread**: [View Thread]({{SLACK_THREAD_URL}})
**Command**: `./scripts/release/lib/slack-approval-checker.sh`

**Instructions for Claude**:
1. Execute the command above (or use the Slack thread URL if provided by user)
2. Parse the JSON output to get approval status for each contributor
3. Display the approval status table below
4. If all contributors have approved (✅), proceed to Phase 3
5. If any contributors are pending (⏳), wait and check again when user requests

**Approval Status**:
<!-- Claude will populate with format:
| Contributor | Status | Last Updated |
|-------------|--------|--------------|
| Name        | ✅/⏳  | timestamp    |
-->

**Note**: All contributors must react with ✅ to their commit message in the Slack thread before proceeding.

---

## Phase 3: Create Production Release PRs ⏳

### Task 3.1: Create Release PRs
**Status**: pending
**Command**: `./scripts/release/lib/release-pr-creator.sh {{RELEASE_DATE_FORMATTED}}`
**Dependencies**: Phase 2.5 complete (all approvals received)

**Instructions for Claude**:
1. Wait for user confirmation that sync PRs are merged and all approvals received
2. Execute the command above
3. Parse the JSON output
4. Update the Results section below with PR details
5. **IMPORTANT**: After PRs are created, user must MANUALLY merge them before Phase 4

**Results**:
<!-- Claude will populate after execution -->

**Next Step**: After all release PRs are merged, run `/c-release tag` to create release tags.

---

## Phase 4: Create Release Tags (After PRs Merged) ⏳

### Task 4.1: Create GitHub Release Tags
**Status**: pending
**Command**: `./scripts/release/lib/release-tagger.sh {{TAG_NAME}}`
**Dependencies**: ALL release PRs from Phase 3 must be MERGED

**Instructions for Claude**:
1. Verify ALL release PRs from Phase 3 are merged (script will check automatically)
2. Execute the command above
3. Parse the JSON output
4. Update the Results section below with release URLs

**Results**:
<!-- Claude will populate -->

---

## Phase 5: Extract Contributors ⏳

### Task 5.1: Extract Contributors from Releases
**Status**: pending
**Command**: `./scripts/release/lib/contributor-extractor.sh`
**Dependencies**: Repository scan from Phase 1

**Instructions for Claude**:
1. Execute the command above
2. Parse the JSON output
3. Populate the contributor tables in the "Release Notes" section below

**Results**:
<!-- Claude will populate -->

---

## 🎯 Release Summary

**Status**: In Progress

### Service Release Details

| Service | Release PR | Release Tag | Contributors |
|---------|-----------|-------------|--------------|
<!-- Claude populates after all tasks complete -->

---

## 📋 Release Notes (Copy to Notion)

Below is the formatted release note ready to copy to Notion:

---

# Release - {{RELEASE_DATE_DISPLAY}}

**Release Captains**: {{RELEASE_CAPTAINS_LIST}}
**Release Date**: {{RELEASE_DATE_DISPLAY}}

## Release Notes

| Service | Release note link | Pull request to production branch |
| --- | --- | --- |
<!-- Claude will populate from Phase 4 and Phase 3 results -->

## Release Go Ahead

<!-- Claude will generate dynamic tables per repository with changes -->

{{CONTRIBUTOR_TABLES}}

## Issues observed:

<!-- To be filled during release -->

## Challenges during release process:

<!-- To be filled during release -->

## Action Items

- [ ] Run automation-test-qa
- [ ] Run Frontend E2E Test qa
- [ ] Data Migrations: (list any migrations)

### What can be done to smoothen the existing process?

<!-- Post-release retrospective -->

---

## Instructions for Claude

### How to Execute This Release

1. **Phase 1 (✅ Already Complete)**
   - Repository scan and sync PR detection are pre-populated
   - Review the results above

2. **Phase 2 (⏸️ Manual Action Required)**
   - If sync PRs exist, STOP and notify user to merge them
   - Wait for user to say "Continue with weekly-release.md"
   - If no sync PRs, proceed to Phase 2.5

3. **Phase 2.5 (Verify Release Go-Ahead)**
   - Execute: `./scripts/release/lib/slack-approval-checker.sh`
   - Or use Slack thread URL from frontmatter if user provides a different one
   - Display approval status for each contributor
   - If all approved (✅), proceed to Phase 3
   - If any pending (⏳), wait for user to say "check approvals again"
   - Repeat until all approved or user says to proceed anyway

4. **Phase 3 (Create Release PRs)**
   - Execute: `./scripts/release/lib/release-pr-creator.sh {{RELEASE_DATE_FORMATTED}}`
   - Capture JSON output
   - Update "Results" section with PR URLs in table format
   - Mark task as completed
   - **STOP HERE**: Notify user to manually merge the release PRs
   - Wait for user to say "PRs merged" or run `/c-release tag`

5. **Phase 4 (Create Release Tags - After PRs Merged)**
   - Triggered by user running `/c-release tag` after merging PRs
   - Execute: `./scripts/release/lib/release-tagger.sh {{TAG_NAME}}`
   - Script will verify all PRs are merged before proceeding
   - Capture JSON output
   - Update "Results" section with release URLs
   - Mark task as completed

6. **Phase 5 (Extract Contributors)**
   - Execute: `./scripts/release/lib/contributor-extractor.sh`
   - Capture JSON output
   - Populate contributor tables in "Release Notes" section
   - One table per repository with changes
   - Mark task as completed

7. **Final Summary**
   - Fill the "Service Release Details" table
   - Update status to "✅ COMPLETE"
   - Present final release notes ready for Notion

### Error Handling

- If any command fails:
  - STOP execution
  - Show the error message to user
  - Ask: "Task failed with error: [details]. What would you like to do?"
  - Options: Retry / Skip this repo / Abort release

### Status Updates

- Update task status after each phase:
  - `pending` → `in_progress` → `completed`
  - Update timestamps
  - Update YAML frontmatter status field

---

**Generated by**: Weekly Release Automation v1.0
**Script Location**: `/home/jarvis/jarvis-assistant/scripts/release/`
