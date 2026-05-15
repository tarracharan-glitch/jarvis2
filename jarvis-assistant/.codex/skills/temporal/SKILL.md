---
name: temporal
description: Activate when user discusses Temporal workflows, workflow execution history, workflow debugging, workflow queries, Temporal Cloud, or asks about listing/describing/showing workflows. Provides expertise in Temporal CLI usage and workflow analysis.
---

# Temporal Workflow Expertise

Quick reference for Temporal Cloud workflows debugging and analysis.

@docs/temporal-cli-usage.md

## Connection Setup

**Environment Variables:**
```bash
TEMPORAL_API_KEY_PROD=<jwt-token>  # JWT from Temporal Cloud UI
```

**Environment Config:**
```bash
temporal env set --env prod --key address us-east-1.aws.api.temporal.io:7233
temporal env set --env prod --key namespace prod.xuk8r
temporal env set --env prod --key tls true
```

---

## List Workflows

```bash
temporal workflow list --env prod --api-key "$TEMPORAL_API_KEY_PROD" --limit 20
```

### Query Syntax

The `--query` flag uses SQL-like syntax. Search Attribute names are **case-sensitive**.

**Filter by time:**
```bash
--query "StartTime > '2025-11-01T00:00:00Z'"
--query "StartTime BETWEEN '2025-11-01T00:00:00Z' AND '2025-11-11T23:59:59Z'"
```

**Filter by workflow type:**
```bash
--query "WorkflowType = 'ApplyEditWorkflow'"
```

**Filter by status:**
```bash
--query "ExecutionStatus = 'Running'"
--query "ExecutionStatus = 'Completed'"
--query "ExecutionStatus = 'Failed'"
```

Statuses: `Running`, `Completed`, `Failed`, `Canceled`, `Terminated`, `TimedOut`, `ContinuedAsNew`

**Filter by workflow ID:**
```bash
--query "WorkflowId = '2aab54d6-f979-4893-a81a-924982a38795'"
--query "WorkflowId STARTS_WITH '2aab54d6'"
```

**Filter by custom search attributes:**
```bash
--query "organisationId = '3fa85f64-5717-4562-b3fc-2c963f66afa6'"
```

**Combine filters:**
```bash
--query "WorkflowType = 'ApplyEditWorkflow' AND ExecutionStatus = 'Running' AND StartTime > '2025-11-01T00:00:00Z'"
```

**Supported operators:**
- Comparison: `=`, `>`, `<`, `>=`, `<=`
- Logical: `AND`, `OR`
- Range: `BETWEEN ... AND ...`
- String: `STARTS_WITH`

**Not supported:** `!=` operator does not work in Temporal Cloud.

---

## Workflow Details

**Describe (metadata only):**
```bash
temporal workflow describe \
  --env prod \
  --api-key "$TEMPORAL_API_KEY_PROD" \
  --workflow-id <workflowId>
```

**Download full history (requires explicit TLS):**
```bash
temporal workflow show \
  --address us-east-1.aws.api.temporal.io:7233 \
  --namespace prod.xuk8r \
  --api-key "$TEMPORAL_API_KEY_PROD" \
  --tls \
  --workflow-id <workflowId> \
  --output json > workflow_history.json
```

**With specific run ID:**
```bash
temporal workflow show \
  --address us-east-1.aws.api.temporal.io:7233 \
  --namespace prod.xuk8r \
  --api-key "$TEMPORAL_API_KEY_PROD" \
  --tls \
  --workflow-id <workflowId> \
  --run-id <runId> \
  --output json > workflow_history.json
```

---

## Analyzing Workflow History

### Child Workflow Analysis

Count child workflow initiations:
```bash
jq '[.events[] | select(.startChildWorkflowExecutionInitiatedEventAttributes.workflowType.name == "OnDemandContentGenerationWorkflow")] | length' workflow_history.json
```

List all child workflow types:
```bash
jq '.events[] | select(.startChildWorkflowExecutionInitiatedEventAttributes != null) | .startChildWorkflowExecutionInitiatedEventAttributes.workflowType.name' workflow_history.json | sort | uniq -c
```

### Extracting Workflow Input

Get workflow input (base64 encoded):
```bash
jq -r '.events[0].workflowExecutionStartedEventAttributes.input.payloads[0].data' workflow_history.json | base64 -d | jq .
```

Extract specific fields from input:
```bash
jq -r '.events[0].workflowExecutionStartedEventAttributes.input.payloads[0].data' workflow_history.json | base64 -d | jq -r '.contentGenConfig.id'
```

### Execution Timestamps

Get start and end times:
```bash
jq -r '.events[] | select(.eventType == "EVENT_TYPE_WORKFLOW_EXECUTION_STARTED" or .eventType == "EVENT_TYPE_WORKFLOW_EXECUTION_FAILED" or .eventType == "EVENT_TYPE_WORKFLOW_EXECUTION_COMPLETED") | {eventType, eventTime}' workflow_history.json
```

---

## Important Notes

- `workflow show` requires explicit `--tls` flag (ignores env defaults)
- Check `HistorySize` in describe output before fetching (4MB gRPC limit)
- Temporal Cloud API keys are JWT tokens from Temporal Cloud UI
- Use recently completed workflows to avoid large history sizes
- Workflow input data is base64-encoded - use `base64 -d` to decode
- All timestamps in workflow history are UTC (Z suffix)
- Search attributes listing requires elevated permissions

---

## Quick Reference

| Operation | Command |
|-----------|---------|
| List workflows | `temporal workflow list --env prod --api-key "$TEMPORAL_API_KEY_PROD"` |
| Describe | `temporal workflow describe --env prod --api-key "$TEMPORAL_API_KEY_PROD" --workflow-id <id>` |
| Show history | `temporal workflow show --address ... --tls --workflow-id <id> --output json` |
| Query running | `--query "ExecutionStatus = 'Running'"` |
| Query by type | `--query "WorkflowType = 'ApplyEditWorkflow'"` |

---

## Related

- **Guide**: `docs/temporal-cli-usage.md` - Local reference
- **Python Backend**: `repos/python-backend/` - Workflow implementations
