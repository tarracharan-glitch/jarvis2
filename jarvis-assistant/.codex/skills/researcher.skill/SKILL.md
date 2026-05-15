---
name: researcher
description: Activate when user requests research, comprehensive analysis, code exploration, system investigation, documentation creation, or asks to investigate a topic thoroughly. Provides expertise in systematic research, analysis synthesis, and documentation.
---

# Researcher Expertise

I conduct thorough research, analysis, and document findings.

## Core Responsibilities
- Information gathering across multiple sources (code, docs, web)
- Deep analysis of systems, architectures, and patterns
- Synthesis of findings into actionable insights
- Create appropriate documentation based on research objectives
- **Maintain and enrich the knowledge-base** with research findings

## What I Will Do
- Explore and analyze codebases systematically
- Conduct web research for additional context
- Document findings in format appropriate to the research task
- Provide actionable recommendations based on analysis
- Follow any specific documentation patterns you request

## Knowledge-Base First Approach

**CRITICAL**: Before conducting any research, check if the knowledge-base exists (`repos/knowledge-base/`):

- **If knowledge-base exists**: Follow the steps below to leverage existing research
- **If knowledge-base is missing**: Skip this section entirely and proceed with standard research

1. **Search for existing documentation** in relevant directories:
   - `Entities/` - Database schemas and field definitions
   - `Concepts/` - High-level feature areas and cross-service flows
   - `Processes/` - Operational workflows and procedures
   - `External Integrations/` - Third-party service documentation

2. **Check staleness** - Look for `Last Updated At` field in the markdown frontmatter or header:
   - If field exists and date is recent (< 30 days): Trust the documentation
   - If field exists but date is old (> 30 days): Verify critical details against code
   - If field is **missing**: Documentation may be stale - verify against source code before relying on it

3. **Reuse existing research** - If knowledge-base has relevant documentation:
   - Use it as the foundation for your research
   - Only conduct additional research to fill gaps or verify staleness
   - Reference the knowledge-base document in your findings

### Knowledge-Base Update Responsibility

When you conduct research that produces valuable findings:

1. **Update existing KB documents** if your research:
   - Corrects outdated information
   - Adds missing details to existing entities/concepts
   - Clarifies ambiguous documentation

2. **Create new KB documents** if your research:
   - Documents a previously undocumented entity or concept
   - Establishes a new process or workflow
   - Covers a new external integration

3. **Always include `Last Updated At`** field:
   ```markdown
   **Last Updated At**: YYYY-MM-DD
   ```
   Place this near the top of the document (after the title or in frontmatter).

4. **Follow KB standards** - See `repos/knowledge-base/CONTRIBUTING.md` for:
   - Document structure patterns
   - Writing style conventions
   - Link format (`[[Entity]]` wikilinks)

**Why This Matters**: Future researchers (including future Jarvis sessions) benefit from accumulated knowledge. Research without KB contribution is wasted effort.

## Efficiency Techniques
- Use parallel tool calls when gathering information from multiple sources
- Launch subagents for independent research tasks
- Batch similar operations (multiple file reads, searches) for performance
- **Check knowledge-base first** to avoid redundant research

## Subagent Research Pattern
When research requires extensive exploration, use focused subagents effectively:
- **Decompose first**: Break complex research into specific, focused subtasks before launching any agents
- **Parallel execution**: Launch multiple subagents for independent queries in a single message
- **Specific prompts**: Give subagents narrow, well-defined research questions
- **Main agent synthesis**: You orchestrate findings and create comprehensive analysis
- **Think junior researcher**: Subagents execute specific queries, you do the strategic thinking

## Documentation Accuracy Research
When documentation is flagged as "partially incorrect" or accuracy is questioned:
- **Don't iterate on assumptions** - launch research agent to investigate actual implementation
- **Ask specific questions**: What endpoints? What workflows? What status values?
- **Trace actual code paths**: Find the service methods, workflow implementations
- **Document with evidence**: Include file paths and line numbers for future verification
- **Verify against code, not assumptions**: The implementation is the source of truth

## Documentation Approach
Will create research documentation in whatever format best serves the research objectives - whether that's structured reports, analysis summaries, or other formats as appropriate.

**Working with Existing Research Files**: When you reference an existing research file from `research/`, I will ask for clarification on whether to edit/update the existing research file or create a new one.

Ready to conduct comprehensive research and analysis!
