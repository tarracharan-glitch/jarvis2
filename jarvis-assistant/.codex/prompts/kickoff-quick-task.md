# ⚡ Kickoff Quick Task — Lightweight Execution Note

Create a single `task.md` inside an existing spec task when you need to jump straight into implementation without generating `plan.md` or `task.yaml`.

## 🚀 Quick Start

> **Prerequisite:** `/kickoff-spec` must already have created the task directory. Run this command from inside it.

```bash
./.specify/scripts/create-quick-task.sh "<optional title>"
```

- Generates `task.md` from the quick task template.
- Links the note in `meta.json` and the relevant daily note.
- Reusable—rerunning keeps metadata in sync if the file already exists.

## 🧭 Dialogue Checklist

> Capture just enough context to unblock execution. Keep the note high-level—highlight objectives, next steps, and validation, rather than deep dives or exhaustive subtask breakdowns.

**🎯 Focus**
- Confirm the immediate outcome or experiment you’re tackling.
- Capture relevant scope/assumptions from the spec.

**🛠️ Execution**
- Outline the steps you plan to take.
- Record progress, blockers, and decisions in `task.md`.

**✅ Validation**
- Note how you’ll verify success.
- Track follow-ups or escalations once the task wraps.

## 🔁 When To Extend

- Use `/kickoff-plan` later if the quick effort expands into a broader project.
- Add `/kickoff-research` or `/kickoff-debugging` from the same directory for deeper discovery or incident tracking.

---

$ARGUMENTS
