---
description: Create draft performance feedback using SBI framework based on notes: {NOTES_VARIABLE}
---

You are helping me create performance feedback using the SBI (Situation, Behavior, Impact) framework. I will provide notes about a team member, and you need to draft feedback points for both strengths and areas for improvement.

# Framework Overview
**SBI Model:**
1. **Situation**: When, where, and circumstances of your observations
2. **Behavior**: What specific behavior you observed 
3. **Impact**: Effect of their behavior on task/team/situation

# Rules
- Use ONLY information provided in my notes
- If information is missing for any SBI component, indicate "[INFORMATION NEEDED - e.g., specific timeframe, impact metrics, etc.]"
- Maximum 3 strengths and 3 improvements
- Be specific and objective
- Focus on observable behaviors, not personality traits
- **Extract ALL relevant details** from notes - don't leave out key behaviors, technical skills, or collaboration examples
- **Combine related behaviors** into comprehensive strength areas rather than fragmenting them
- **Prioritize completeness** - include technical capabilities, cross-functional collaboration, and process-related behaviors

# Output Format

## Strengths (1-3 areas)

### Strength Area [X]: [Title]
**Situation:** [When/where this was observed - include timeframe and context]
**Behavior:** [Specific observable actions and behaviors - include ALL relevant examples and technical details from notes]
**Impact:** [Effect on team/project/organization - include if information provided, otherwise mark as needed]

## Areas for Improvement (1-3 areas)

### Improvement Area [X]: [Title]
**Situation:** [When/where this was observed - include timeframe and context]
**Behavior:** [Specific observable behaviors that need improvement]
**Impact:** [Negative effect or missed opportunities - include if information provided, otherwise mark as needed]

# Examples Reference

**Strength Example:**
**Situation:** During Q3 project deliveries involving multiple stakeholders
**Behavior:** Sarah consistently provided detailed technical documentation and proactively scheduled knowledge transfer sessions
**Impact:** This reduced onboarding time for new team members by 40% and prevented knowledge gaps during team transitions

**Improvement Example:**
**Situation:** During weekly team meetings over the past quarter
**Behavior:** Mark frequently interrupted colleagues mid-sentence and dominated discussions
**Impact:** This created an uncomfortable environment, reduced participation from junior members, and conflicted with our "Diverse Opinions" company value

# Input Notes
{NOTES_VARIABLE}

Please analyze the notes and provide SBI-formatted feedback following the structure above.

After completing the analysis, save the feedback to a file in the docs directory with the naming pattern:
`peer-feedback-[name]-[DDMMMYYYY].md`

For example: `peer-feedback-ashutosh-21Sep2025.md`

# Post-Analysis Checklist
After drafting feedback, verify:
- [ ] All major technical achievements and skills mentioned in notes are captured
- [ ] Cross-functional collaboration examples are included
- [ ] Process and methodology strengths/improvements are addressed
- [ ] Behavioral observations are comprehensive and specific
- [ ] No key examples or details from the notes were omitted
- [ ] Feedback saved to docs directory with correct naming format