---
description: Execute a specific subtask with role-based context and progress tracking
---

# Subtask Execution

## Prerequisites
**Role Required**: Must specify which r- role to use (e.g., r-backend, r-frontend, r-devops)
**Subtask Name**: Must provide the specific subtask to execute (e.g., requirements, research, implement)
**Task Directory**: Must provide path to the task directory containing subtask files and metadata

Which subtask would you like me to execute, with which role, and what is the task directory?

Example: "Execute subtask implement using r-backend role in task ${JARVIS_HOME}/tasks/active/task-user-dashboard"

## Execution Flow
1. **Load Role**: Execute the specified r- slash command for proper context
2. **Task Context**: Read task-metadata.yaml to understand subtask dependencies and current status
3. **Subtask Identification**: Load the specific subtask file (e.g., implement.md, research.md)
4. **Dependency Check**: Verify subtask dependencies are satisfied and ready for execution
5. **Execute**: Run the subtask with role expertise and focus on implementation work
6. **Documentation**: Update subtask file with progress and findings

**⚠️ STATUS MANAGEMENT**: This command does NOT modify subtask status. All status changes are handled by the /c-task command.

## Subtask File Management
- **Individual Files**: Each subtask has its own file (requirements.md, research.md, etc.)
- **Content Updates**: Work progress documented directly in the subtask file
- **No Status Changes**: This command does not modify task-metadata.yaml status
- **Execution Focus**: Concentrates purely on executing the subtask work
- **Real-time Updates**: Progress logged in subtask file during execution
- **Status Management**: Status transitions handled separately via /c-task command

---

Please specify:
1. **Role**: Which r- role to use (e.g., "r-backend")
2. **Subtask Name**: Which subtask to execute (e.g., "requirements", "implement", "qa")
3. **Task Directory**: Path to the task directory

Example: "Execute subtask implement using r-backend role in task ${JARVIS_HOME}/tasks/active/task-user-dashboard"

## 📋 Execution-Only Focus

**Pure Execution**: This command focuses solely on executing subtask work

**No Status Management**:
- Does NOT change subtask status in task-metadata.yaml
- Does NOT update timestamps or dependencies
- Does NOT mark subtasks as completed or active
- All status management handled by /c-task command

**Work Documentation**: Updates subtask file content with:
- Progress made during execution
- Key findings and decisions
- Implementation details and code changes
- Next steps or blockers identified

**Workflow Integration**: Status transitions managed separately through /c-task command