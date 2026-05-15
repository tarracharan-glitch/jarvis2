---
description: Create technical presentation content for tech talks with research and Notion export
---

# Tech Content Creation Workflow

I'll help you create a technical presentation document for your tech talk session. This workflow will research the technology, structure the content, and generate a Notion-compatible markdown document.

## What You'll Need to Provide

To create effective tech talk content, I need:

1. **Topic/Technology**: What technology or solution are you presenting?
   - Example: "AWS Step Functions for workflow orchestration"
   - Example: "Our custom content generation pipeline"
   - Example: "Temporal.io for durable workflows"

2. **Level of Detail**: How deep should we go?
   - **Overview** (20-30%): High-level architecture and key concepts
   - **Intermediate** (40-60%): Include implementation details and code examples
   - **Deep Dive** (70-100%): Comprehensive coverage with advanced patterns and edge cases

3. **Key Aspects to Cover**: What specific areas should we focus on?
   - Architecture & Components
   - Implementation patterns
   - Performance & Scalability
   - Integration patterns
   - Common pitfalls & best practices
   - Real-world examples
   - Comparison with alternatives

4. **Session Format**: Single session or multi-part?
   - **Single** (1 hour): Focused on one aspect
   - **Multi-part** (2-3 sessions): Progressive deep-dive across multiple sessions

5. **Audience Context** (optional):
   - Prior knowledge assumptions
   - Specific interests or pain points
   - Preferred depth in certain areas

## Workflow Steps

### Step 1: Activate Tech Speaker Role
I'll switch to the tech-speaker role to ensure content is created with the right perspective and expertise.

### Step 2: Gather Information
I'll ask you the questions above to understand your requirements.

### Step 3: Research Phase
Based on the topic type, I'll conduct research:

**For General Technologies** (AWS services, open-source tools, frameworks):
- Review official documentation
- Understand architecture and core concepts
- Research best practices and common patterns
- Identify key features and limitations
- Find real-world use cases and examples

**For Custom/Internal Technologies**:
- Analyze relevant codebase and implementation
- Review architecture documentation
- Understand design decisions and trade-offs
- Identify usage patterns in your system
- Extract learnings and gotchas

### Step 4: Content Structuring
I'll organize the content following the standard tech talk structure:
- Introduction & Problem Statement
- Core Concepts & Architecture
- Deep Dive (code, patterns, examples)
- Best Practices & Gotchas
- Practical Demo/Walkthrough
- Resources & Further Reading

### Step 5: Visual Planning
I'll identify where visual aids would enhance understanding:
- Architecture diagrams
- Flow charts
- Sequence diagrams
- Code snippets
- Comparison tables
- Screenshots/UI mockups

### Step 6: Document Generation
I'll create a Notion-compatible markdown document with:
- Clear section hierarchy
- Visual placeholders with descriptions
- Code blocks with syntax highlighting
- Callout blocks for important notes
- Toggle blocks for optional content
- Tables for comparisons

### Step 7: Review & Refine
I'll present the draft document for your review and iterate based on your feedback.

### Step 8: Notion Upload (Optional)
If you have the Notion MCP integration configured, I can:
- Upload the document to your Notion workspace
- Create a new page in your specified database
- Preserve formatting and structure
- Add tags and metadata

## Output Format

The generated document will follow this structure:

```markdown
# [Technology Name]: [Engaging Subtitle]

> 🎯 **Session Goal**: [Clear learning objective]
> 📅 **Duration**: 1 hour
> 👥 **Audience**: Software Engineers (All Levels)

---

## 📋 Table of Contents
1. Introduction
2. Core Concepts
3. Implementation Deep Dive
4. Best Practices
5. Demo/Example
6. Resources

---

## 🎯 Introduction

### What is [Technology]?
[Clear definition and positioning]

### Why Should You Care?
[Problem statement and value proposition]

### When to Use It?
[Use cases and scenarios]

![Architecture Overview](placeholder-architecture.png)
*High-level architecture diagram*

---

## 🏗️ Core Concepts

### Component 1: [Name]
[Explanation with diagrams]

### Component 2: [Name]
[Explanation with code examples]

```language
// Code example
```

> 💡 **Key Insight**: [Important takeaway]

---

## 💻 Implementation Deep Dive

### Pattern 1: [Pattern Name]
[Detailed explanation]

```language
// Implementation example
```

### Pattern 2: [Pattern Name]
[Detailed explanation with edge cases]

---

## ⚡ Best Practices & Gotchas

### ✅ Do This
- [Best practice 1]
- [Best practice 2]

### ❌ Avoid This
- [Anti-pattern 1]
- [Anti-pattern 2]

### 🔍 Common Pitfalls
| Pitfall | Impact | Solution |
|---------|--------|----------|
| [Issue] | [Why it matters] | [How to fix] |

---

## 🎬 Demo / Practical Example

[Step-by-step walkthrough or code demonstration]

---

## 📚 Resources & Further Reading

- [Official Documentation](link)
- [Related Articles](link)
- [Code Repository](link)

---

## ❓ Q&A

**Q: [Common question 1]?**
A: [Answer]

**Q: [Common question 2]?**
A: [Answer]

---

**Prepared by**: [Your Name]
**Last Updated**: [Date]
```

## Example Invocation

**User**: "I want to create a tech talk on AWS Step Functions"

**Jarvis**:
1. Activates tech-speaker role
2. Asks clarifying questions about depth, aspects to cover, audience
3. Researches Step Functions architecture, features, best practices
4. Creates structured document with diagrams, code examples
5. Presents draft for review
6. Optionally uploads to Notion

## Prerequisites

- Tech speaker role available at @.claude/commands/r-tech-speaker.md
- (Optional) Notion MCP integration configured for direct uploads

## Getting Started

Please provide:
1. **What technology or topic** do you want to present?
2. **How deep** should the content go? (overview / intermediate / deep-dive)
3. **What specific aspects** should we focus on?
4. **Session format**: Single 1-hour session or multi-part series?

Let's create an engaging tech talk presentation!
