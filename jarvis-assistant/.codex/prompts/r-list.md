---
description: List all available Jarvis roles
---

# Jarvis Expertise System

Jarvis uses **Skills** for domain expertise and **Commands** for explicit actions.

## Skills (Auto-Activate)

Skills automatically activate when you discuss related topics. No need to manually invoke them.

### Development & Engineering Skills

**Backend Engineer** (`backend-engineer.skill`)
- **Triggers**: Java Spring Boot, Python FastAPI, Maven testing, backend APIs, database queries, microservices, REST endpoints, service layer, repository patterns, JPA, Hibernate, TestNG, JUnit, pytest
- **Paths**: `/repos/backend/`, `/repos/python-backend/`

**Frontend Engineer** (`frontend-engineer.skill`)
- **Triggers**: Next.js, React, TypeScript, App Router, frontend components, UI development, Tailwind CSS, client-side rendering, server components, Playwright E2E testing
- **Paths**: `/repos/frontend/`

**DevOps Engineer** (`devops-engineer.skill`)
- **Triggers**: AWS, Terraform, infrastructure, IAM, CloudFormation, multi-account setup, CodePipeline, networking, VPC, security groups, deployment
- **Paths**: `/repos/infrastructure/`, deployment configurations

**MongoDB Expert** (`mongodb-expert.skill`)
- **Triggers**: MongoDB, database queries, collections, aggregation pipelines, schema design, database optimization, MCP tools, data analysis
- **Environments**: QA and Production database access

**Debug Engineer** (`debug-engineer.skill`)
- **Triggers**: debugging, troubleshooting, investigating bugs, CloudWatch, logs analysis, error investigation, performance issues, system problems, root cause analysis
- **Tools**: CloudWatch Logs Insights, application logs, stack traces

### Quality Assurance Skills

**QA Backend Engineer** (`qa-backend-engineer.skill`)
- **Triggers**: REST Assured, TestNG, API testing, test automation, BDD, Cucumber, integration tests, test data setup, API validation
- **Paths**: `/repos/api-automation/`

**QA Frontend Engineer** (`qa-frontend-engineer.skill`)
- **Triggers**: Playwright, E2E testing, browser testing, UI testing, test automation, page objects, visual regression, accessibility testing
- **Paths**: Frontend E2E test suites

### Architecture & Strategy Skills

**Architecture Advisor** (`architecture-advisor.skill`)
- **Triggers**: system design, architecture, design patterns, scalability, performance optimization, technical trade-offs, design decisions, architecture review
- **Focus**: Brainstorm, discuss, critique design decisions

**Content Developer** (`content-developer.skill`)
- **Triggers**: content generation, HTML parsing, XML transformation, element classification, content quality, Langfuse tracing, prompt engineering
- **Domain**: Marketing content generation systems

### Documentation & Research Skills

**Researcher** (`researcher.skill`)
- **Triggers**: research, comprehensive analysis, investigate thoroughly, code exploration, system investigation, document findings, analyze patterns
- **Capabilities**: Multi-source research, synthesis, documentation

**Knowledge Base Manager** (`kb-manager.skill`)
- **Triggers**: knowledge base updates, KB articles, documentation management, updating docs, creating documentation
- **Paths**: `/repos/knowledge-base/`

**Data Platform Engineer** (`data-platform-engineer.skill`)
- **Triggers**: data infrastructure, ETL pipelines, data warehousing, Redshift, data platform, stream processing, data quality
- **Paths**: `/repos/jobs/dataplatform/`

### Code Review Skills

**PR Reviewer** (`pr-reviewer.skill`)
- **Triggers**: GitHub PR URLs, PR reviews, code review, code quality issues, pull request comments, review code changes
- **Patterns**: DRY violations, performance, thread safety, error handling

---

## Commands (Explicit Actions)

Use these commands with `/command-name` syntax for specific actions.

### Task Management
- `/c-task` - Intelligent task workflow orchestrator
- `/c-subtask` - Execute specific subtask with role context

### Repository Management
- `/c-sync-jarvis` - Interactive workflow to sync Jarvis improvements
- `/c-sync-repos` - Sync main repositories to latest default branch

### Command Management
- `/c-create` - Interactive assistant for creating new commands
- `/c-update` - Interactive command updater

### Productivity & Documentation
- `/c-daily` - Switch to daily journal context
- `/c-draft-peer-feedback` - Create SBI framework feedback
- `/c-oncall-rotation` - Oncall rotation context loader
- `/c-learn` - Learn from session work and improve Jarvis

### Role Commands (Explicit Invocation)
- `/r-backend` - Backend engineer (Java, Python, Spring Boot, FastAPI)
- `/r-frontend` - Frontend engineer (Next.js, React, TypeScript)
- `/r-devops` - DevOps engineer (AWS, Terraform, infrastructure)
- `/r-db` - MongoDB expert (queries, aggregations, schema design)
- `/r-debugger` - Debug engineer (CloudWatch, investigation, RCA)
- `/r-qa-backend` - QA Backend (REST Assured, TestNG, API testing)
- `/r-qa-frontend` - QA Frontend (Playwright, E2E, browser testing)
- `/r-architect` - Architecture advisor (system design, trade-offs)
- `/r-content-dev` - Content developer (generation, HTML/XML parsing)
- `/r-researcher` - Researcher (comprehensive analysis, investigation)
- `/r-kb` - Knowledge base manager (documentation, KB articles)
- `/r-data-platform` - Data platform engineer (ETL, Redshift, pipelines)

### Code Review (Explicit)
- `/c-pr-review` - Explicitly activate PR review mode (also auto-activates)

### Meta
- `/r-list` - Show this list (you're here!)

---

## How It Works

### Skills (Implicit Auto-Activation)
Skills automatically activate based on conversation context:
- No manual activation needed
- Seamlessly provides expertise when relevant
- Multiple skills can be active simultaneously
- Natural conversation flow

### Role Commands (Explicit Invocation)
You can explicitly invoke role expertise anytime:
- Type `/r-[role]` to force-load specific context
- Provides confirmation message
- Useful when you want explicit control
- Same expertise as skills, different invocation

### Action Commands (Explicit Only)
Commands for actions, workflows, and state changes:
- Direct control over execution
- Clear execution boundaries
- No auto-activation (must be explicitly invoked)

## Examples

**Implicit (Skills)**:
- Say "How do I query MongoDB?" → `mongodb-expert` skill auto-activates
- Say "Debug CloudWatch logs" → `debug-engineer` skill auto-activates
- Say "Test Spring Boot service" → `backend-engineer` skill auto-activates

**Explicit (Role Commands)**:
- Type `/r-db` → MongoDB expert mode explicitly activated
- Type `/r-debugger` → Debug engineer mode explicitly activated
- Type `/r-backend` → Backend engineer mode explicitly activated

**Explicit (Action Commands)**:
- Type `/c-task` → Starts task management workflow
- Type `/c-daily` → Loads daily journal context
- Type `/c-sync-repos` → Interactive repository sync

## Flexibility: Choose Your Style

**Prefer implicit?** Just ask naturally and skills auto-activate
**Prefer explicit?** Use `/r-[role]` commands for forced context loading
**Hybrid approach?** Let skills auto-activate, use commands when needed

All role expertise is stored once in `.codex/skills/` (single source of truth)
