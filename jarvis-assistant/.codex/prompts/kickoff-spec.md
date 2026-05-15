# 📋 Kickoff Spec — Understand the Problem

**Goal**: Capture **what** the user is trying to do and **why** it matters. Create `spec.md` to document this understanding.

## 📄 What is spec.md?

`spec.md` is the **problem definition document** for a task. It contains:

- **What**: Clear problem statement (what needs to be built/fixed)
- **Why**: Rationale and context (why it matters, urgency, impact)
- **Tenets**: Non-negotiable principles that guide the solution

The script `create-spec.sh` **creates the task folder and generates a blank spec.md template**. Your job is to **fill in the What, Why, and Tenets** based on dialogue with the user.

## 🎯 Principles

- **Focus on the process**: Stay engaged with the user to understand their need. Don't read or analyze the script(trust the process)
- **Gather before creating**: Only run `create-spec.sh` once you have enough information (task name, What, Why)
- **Minimal dialogue**: Ask only What, Why, and optional Tenets—nothing more
- **Move fast**: Get spec done in 1-2 exchanges. Details emerge during planning and execution
- **Adapt**: If user hasn't provided enough info, ask clarifying questions first. Don't create empty specs
- **Flexible next steps**: After capturing spec, suggest `/kickoff-plan` (default) or alternatives based on user's needs

## 🔄 Adaptive Workflow

**Step 1: Understand the Need**

Ask the user:

- **What?** — What is the user trying to do? (1-3 clear sentences)
- **Why?** — Why does it matter? (context, urgency, impact)
- **Tenets?** (optional) — Any non-negotiable principles? (If not provided, suggest 2-3 defaults OR leave empty)

**Step 2: Decide if Ready to Create**

- **If you have What + Why**: Run `create-spec.sh "task name"` and fill the spec
- **If missing critical info**: Ask follow-up questions before creating anything

**Step 3: Create Spec**

```bash
./.specify/scripts/create-spec.sh "short task name here"
```

Update `spec.md` with:

- Replace `{WHAT}` with the problem statement
- Replace `{WHY}` with rationale
- Replace `{TENETS}` with principles (or leave as comment if none)

**Step 4: Move Forward**

Once spec is captured, suggest next step:

**"Spec captured. Run `/kickoff-plan` to design the solution."**

**Alternative workflows** (if user prefers):

- `/kickoff-research` — Research the solution first, attach `research.md` to the spec
- `/kickoff-quick-task` — Skip planning, quick start a task with `task.md`

---

**⚡ Principle:** Get the spec done in 1-2 exchanges. Avoid lengthy back-and-forth. Planning and execution will refine details.

---

$ARGUMENTS
