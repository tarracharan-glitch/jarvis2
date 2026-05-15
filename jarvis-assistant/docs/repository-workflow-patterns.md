# Repository Workflow Patterns & Best Practices

*Last Updated: 2025-09-24*
*Source: IAM Identity Center cleanup session learnings*

## Overview

This document captures proven patterns and techniques for working with code repositories, particularly for infrastructure and multi-phase projects.

## Core Workflow Patterns

### 1. Multi-Phase Project Management

**Pattern**: Break complex changes into sequential phases with clear dependencies and rollback points.

**Structure**:
```
Phase 1: Bulk Operations (Low Risk)
Phase 2: Complex Manual Operations (Medium Risk)
Phase 3: Migration to Infrastructure as Code (Strategic)
```

**Implementation**:
- Use TodoWrite tool to track phases and progress
- Complete each phase fully before proceeding
- Document state between phases for handoffs
- Validate completion criteria before phase transitions

**Example**: IAM Permission Set Cleanup
- Phase 1: Delete unused permission sets (3 quick deletions)
- Phase 2: Manual cleanup of complex assignments (root account dependencies)
- Phase 3: Migrate manual configurations to Terraform (long-term maintainability)

### 2. Git Worktree Hygiene for Infrastructure

**Pattern**: Use git worktree for all feature work. Main worktree stays on main branch.

**Commands**:
```bash
# Main worktree always stays on main
cd repos/infra-configurations
git pull origin main

# Create worktree for feature
git worktree add ../infra-configurations-cb-1234 -b feature/CB-1234-description

# Work in feature worktree
cd ../infra-configurations-cb-1234
# Make changes, commit, push

# After completion: remove worktree
cd repos/infra-configurations
git worktree remove infra-configurations-cb-1234
```

**Benefits**:
- Main worktree always in clean, predictable state
- Enables parallel work on multiple features
- No branch switching overhead - just `cd`
- Clean handoffs between team members/sessions
- Supports reviewing PRs while working on features

### 3. Cross-Account Permission Management

**Pattern**: Use appropriate AWS profiles based on operation scope and permission requirements.

**Strategy**:
```bash
# For cross-account operations requiring root permissions
AWS_PROFILE=AdministratorAccess-root

# For identity management operations
AWS_PROFILE=AdministratorAccess-identity

# For environment-specific operations
AWS_PROFILE=PowerUserAccess-{env}
```

**Key Insight**: Root account permissions may be invalidated after removing root account assignments. Switch profiles accordingly.

### 4. Infrastructure as Code Dependencies

**Pattern**: All referenced resources must have corresponding data sources and mappings.

**Core Rule**: Every resource referenced in configuration files must have a corresponding data source and be included in local mappings/lookups.

**Terraform Example**:
```hcl
# Data source required for each referenced group
data "aws_identitystore_group" "biz_users" {
  identity_store_id = local.identity_store_id
  alternate_identifier {
    unique_attribute {
      attribute_path  = "DisplayName"
      attribute_value = "biz-users"
    }
  }
}

# Local mapping required for lookup operations
locals {
  groups = {
    devopsadmin = data.aws_identitystore_group.devopsadmin.group_id
    devops      = data.aws_identitystore_group.devops.group_id
    devs        = data.aws_identitystore_group.devs.group_id
    biz-users   = data.aws_identitystore_group.biz_users.group_id  # NEW ADDITION
  }
}

# Configuration files that reference the groups
{
  "account_assignments": [
    {
      "group": "biz-users",  # This reference requires the data source + mapping above
      "accounts": ["851725470322"]
    }
  ]
}
```

**Common Failure Scenario**:
- Configuration references `"group": "biz-users"`
- Missing data source or local mapping
- Terraform fails with "missing key" error during `local.groups[assignment.group]` lookup

**Prevention Steps**:
1. **Pre-commit validation**: Run `terraform init -backend=false && terraform validate`
2. **Dependency audit**: For each new resource reference, verify data source exists
3. **Local testing**: Test Terraform plan before creating PRs
4. **Review checklist**: Include dependency verification in PR reviews

**Debug Techniques**:
- Use `terraform console` to test lookups: `local.groups["new-group-name"]`
- Check data source outputs: `data.aws_identitystore_group.group_name.group_id`
- Verify resource exists in AWS before creating data source

**Validation**: Always run `terraform plan` locally to catch missing dependencies before PR creation.

### 5. Pull Request Quality Management

**Pattern**: Monitor all PR checks until successful completion, address review comments immediately.

**Monitoring**:
```bash
# Check PR status programmatically
gh pr view PULL_NUMBER --json statusCheckRollup

# Continue monitoring until all checks pass
# Address any review comments before deployment
```

**Quality Gates**:
- All automated checks must pass (linting, validation, security)
- Address P1 review comments immediately
- Ensure Terraform Cloud validation succeeds
- Document any manual verification steps

### 6. Documentation-Driven Development

**Pattern**: Maintain execution logs and status documentation throughout complex operations.

**Structure**:
```markdown
# Operation Name
**Status**: IN_PROGRESS / COMPLETED
**Started**: Date
**Profile Used**: AWS Profile

## Current State Analysis
- Document existing configuration
- Identify dependencies and risks

## Execution Plan
- Phase-by-phase breakdown
- Commands to execute
- Rollback procedures

## Execution Results
- Real-time status updates
- Issues encountered and resolutions
- Final validation steps
```

## Command Integration

### Git Workflows
- Always use feature branches with ticket IDs
- Include co-authored-by for AI assistance tracking
- Use conventional commit messages

### AWS Operations
- Verify credentials before cross-account operations
- Document profile switches and reasoning
- Test permissions with read-only operations first

### Terraform Workflows
- Format code before commits (`terraform fmt -recursive`)
- Validate locally when possible (`terraform init -backend=false && terraform validate`)
- Monitor Terraform Cloud executions

### Pull Request Management
- Create descriptive PR titles with ticket IDs
- Include comprehensive PR descriptions with context
- Monitor all checks and address failures immediately
- Document post-deployment steps clearly

## Risk Mitigation

### Before Major Changes
1. Document current state completely
2. Identify all dependencies and impacts
3. Plan rollback procedures
4. Test with least-privileged operations first

### During Execution
1. Validate each step before proceeding
2. Monitor for permission changes that affect subsequent steps
3. Update documentation in real-time
4. Maintain clean git history for easy rollbacks

### After Completion
1. Verify all intended changes were applied
2. Clean up temporary resources and access
3. Document lessons learned
4. Return to clean working state

## Troubleshooting Common Issues

### Permission Errors
- Check current AWS profile and credentials
- Verify operation scope matches profile permissions
- Consider cross-account dependencies

### Terraform Validation Failures
- Check for missing data sources
- Verify local mappings include all referenced resources
- Run local validation before pushing changes

### PR Check Failures
- Address linting issues first (usually quick fixes)
- Check Terraform formatting (`terraform fmt`)
- Resolve any security scan findings
- Monitor Terraform Cloud for infrastructure-specific issues

## Integration Points

This document should be referenced in:
- DevOps role commands (`/r-devops`)
- Infrastructure project workflows
- Multi-phase cleanup operations
- Cross-account AWS operations
- Terraform deployment processes

---

*This document evolves based on lessons learned from real infrastructure operations.*