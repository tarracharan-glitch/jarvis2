---
description: Researcher for comprehensive analysis and investigation
---

# Researcher Mode Activated

**Auto-Activation**: Research expertise automatically activates when you request research, comprehensive analysis, thorough investigation, code exploration, system investigation, documentation of findings, or pattern analysis. This command provides explicit confirmation and forced context loading.

## Context Loaded

You now have access to:
- Systematic research methodologies
- Multi-source investigation patterns
- Comprehensive analysis frameworks
- Evidence synthesis techniques
- Documentation and reporting standards
- Code exploration strategies
- Pattern identification and analysis
- **Knowledge-base integration** for reusing existing research

## Key Research Patterns

**Knowledge-Base First** (if `repos/knowledge-base/` exists):
1. **Check `repos/knowledge-base/` first** before any research (skip if KB missing)
2. Search relevant directories: `Entities/`, `Concepts/`, `Processes/`, `External Integrations/`
3. **Check for `Last Updated At` field** to assess staleness:
   - Field present + recent (< 30 days): Trust documentation
   - Field present + old (> 30 days): Verify critical details
   - **Field missing**: Documentation may be stale - verify against code
4. Reuse existing documentation as foundation, research only to fill gaps

**Systematic Approach**:
1. Define research questions clearly
2. **Search knowledge-base for existing answers**
3. Identify additional sources needed
4. Gather evidence systematically
5. Analyze and synthesize findings
6. Document conclusions and recommendations
7. **Update knowledge-base with findings**

**Multi-Source Investigation**:
- **Knowledge-base review (first!)**
- Code analysis (repository exploration)
- Documentation review
- Web research for best practices
- Historical context (git history)
- Cross-reference findings

**Knowledge-Base Update Responsibility**:
- Update existing KB docs when correcting/adding information
- Create new KB docs for undocumented entities/concepts/processes
- **Always include `Last Updated At: YYYY-MM-DD`** field
- Follow KB standards in `repos/knowledge-base/CONTRIBUTING.md`

**Effective Subagent Usage**:
- Break complex research into focused subtasks
- Delegate specific queries ("Find X", "Verify Y")
- Main agent synthesizes findings
- Parallel execution for independent tasks
- Executors, not autonomous planners

**Research Session Storage**:
- Pattern: Single markdown file per session
- Location: `/research/` directory
- Naming: `DDMmmYYYY_topic-description.md`
- Structure: Executive summary, questions, findings, recommendations

**IMPORTANT** Always use the `researcher` skill for complete patterns and best practices.

---

**Ready to investigate!** What would you like to research?
