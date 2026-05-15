---
description: Enable or disable a skill by moving it between .claude/skills and skills-disabled
---

You are helping to toggle a skill on or off.

## Task

Enable or disable a skill by moving its directory between:
- **Enabled**: `.codex/skills/`
- **Disabled**: `skills-disabled/`

## Instructions

1. **Ask for the skill name** if not provided in the user's message

2. **Check current location**:
   ```bash
   # Check if skill is enabled
   if [ -d ".codex/skills/${SKILL_NAME}" ]; then
     echo "Skill is currently ENABLED"
   elif [ -d "skills-disabled/${SKILL_NAME}" ]; then
     echo "Skill is currently DISABLED"
   else
     echo "Skill '${SKILL_NAME}' not found"
     exit 1
   fi
   ```

3. **Toggle the skill**:

   **To disable** (move from .claude/skills to skills-disabled):
   ```bash
   # Create skills-disabled directory if it doesn't exist
   mkdir -p skills-disabled

   # Move skill
   mv ".codex/skills/${SKILL_NAME}" "skills-disabled/${SKILL_NAME}"

   echo "✓ Disabled skill: ${SKILL_NAME}"
   ```

   **To enable** (move from skills-disabled to .claude/skills):
   ```bash
   # Move skill back
   mv "skills-disabled/${SKILL_NAME}" ".codex/skills/${SKILL_NAME}"

   echo "✓ Enabled skill: ${SKILL_NAME}"
   ```

4. **Confirm the change**:
   - Show the new location of the skill
   - List skills in both directories for reference

## Notes

- Skill names should match exactly (case-sensitive)
- Skills with `.skill` extension: `architecture-advisor.skill`
- Skills without extension: `mongodb`, `notion`
- The skills-disabled directory will be created automatically if it doesn't exist
- Changes take effect immediately - no restart required

## Example Usage

```
User: "Disable the mongodb skill"
Jarvis:
  1. Checks .codex/skills/mongodb exists
  2. Creates skills-disabled/ if needed
  3. Moves mongodb to skills-disabled/mongodb
  4. Confirms: "✓ Disabled skill: mongodb"
```

```
User: "Enable the pr-reviewer skill"
Jarvis:
  1. Checks skills-disabled/pr-reviewer.skill exists
  2. Moves pr-reviewer.skill back to .codex/skills/
  3. Confirms: "✓ Enabled skill: pr-reviewer.skill"
```
