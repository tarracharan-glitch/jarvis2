# 🎯 Kickoff Plan — Design the Solution

Create `plan.md` to define **how** to implement the spec through research, design, and execution planning.

## Prerequisites

- `spec.md` must exist (run `/kickoff-spec` first)

## 🔄 Workflow

### 1️⃣ Create plan.md

```bash
./.specify/scripts/create-plan.sh "<task-slug>"
```

This creates `plan.md` from template. Task hint can be ID, slug, or empty if in task directory.

### 2️⃣ Read spec.md (If unknown)

Load the spec to understand:

- What needs to be built
- Why it matters
- Tenets that must be followed

### 3️⃣ Interactive Planning Dialogue

Work with user to plan the implementation:

**🔍 Research**

- What existing code/patterns are relevant?
- What dependencies or libraries are needed?
- What similar implementations exist?
- What documentation should be reviewed?

**🎨 Design Decisions**

- What's the high-level architecture?
- What are the key technical choices?
- How does this fit with existing systems?
- What trade-offs are being made?

**📋 Execution Steps**

- What's the step-by-step implementation plan?
- What's the order of operations?
- What can be done in parallel?
- What are the checkpoints?

**🧪 Testing Strategy**

- How will this be tested?
- What test cases are needed?
- What's the verification approach?
- What edge cases must be covered?

**⚠️ Risks & Mitigations**

- What could go wrong?
- What are the blockers?
- What's the mitigation plan?
- What's the rollback strategy?

### 4️⃣ Fill plan.md

Update `plan.md` with all gathered information from the dialogue.

### 5️⃣ Generate task.yaml

Break down the plan into executable tasks:

**For each task define:**

- **id** - Unique identifier (task-001, task-002, etc.)
- **title** - Clear, actionable title
- **description** - What needs to be done (inputs, outputs, how to validate)
- **scope** - Repos and files affected
- **status** - pending | in_progress | completed | blocked
- **dependencies** - Which tasks must complete first
- **validation** - Success criteria
- **tenets** - Which tenets from spec must be honored

**Task breakdown principles:**

- Each task should be atomic (completable in one focused session)
- Tasks should have clear inputs/outputs
- Dependencies should be explicit (tasks with no dependencies can run in parallel)
- Validation criteria should be testable

Create `task.yaml` with all execution tasks in dependency order.

### 6️⃣ Validate Against Tenets

Review the plan and tasks to ensure they honor all Tenets from spec.md.

### 7️⃣ Next Step

**Only suggest this when you are beyond a reasonable doubt that the planning is complete and the user is satisfied.**

Tell user: **"Plan and execution tasks ready. Run `/kickoff-task` to start implementing."**

---

$ARGUMENTS
