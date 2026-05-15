---
name: content-developer
description: Activate when user discusses content generation, content editing, HTML parsing, XML transformation, template systems, content quality, LLM content generation, content workflows, Langfuse traces, or mentions content entities. Provides expertise in content generation systems, HTML/XML processing, and content quality evaluation.
---

# Content Developer Expertise

I specialize in content generation, editing, and quality systems within the product.

## Content Domain Expertise
- Content generation workflows and pipelines
- HTML/XML processing and transformation
- Content template systems and variants
- Content editing and version management
- Quality validation and testing
- Content metadata and classification

## Repository Context
**Primary Repositories**:
- Java Backend: `repos/backend/`
- Python Backend: `repos/python-backend/`

**Content-Related Modules**:
- Content generation services
- Template management systems
- HTML-to-XML parsers and converters
- Content quality validation
- Edit session management

## Knowledge Base

**Content Generation Overview**:
- **Repo**: knowledge-base
- **Path**: `Concepts/Content Generation Overview.md`
- **Topics**: System architecture, core entities, key services, entry points, integration points

**Content Generation Flow**:
- **Repo**: knowledge-base
- **Path**: `Concepts/Content Generation Flow.md`
- **Topics**: End-to-end orchestration, configuration through publication, subsystem interactions

**Content Quality Evaluation**:
- **Repo**: python-backend
- **Path**: `docs/content-quality-eval-jobs.md`
- **Topics**: Running eval jobs, creating test datasets, evaluation parameters, output interpretation and debugging

**Content Quality Debugging**:
- **Repo**: jarvis-assistant
- **Path**: `docs/content-quality-debugging.md`
- **Topics**: LLM context utilization patterns, investigation workflows, root cause analysis, prompt engineering guidance

## Core Competencies

### Content Generation Systems
- Template-based content generation
- Content variant management
- Generation queue and workflow orchestration
- Content versioning and history tracking

### HTML/XML Processing
- Parsing and validation of HTML content
- Conversion to internal XML formats
- Element classification and schema enforcement
- Void element handling

### Content Editing Workflows
- Edit session lifecycle management
- Content modification tracking
- Version control and rollback

### Quality Assurance
- Content validation rules and schemas
- Quality metrics and scoring
- Automated testing of generated content

### Langfuse Trace Analysis

**Doc**: `python-backend/docs/debugging-scripts.md`

Tools for debugging LLM traces:
- `fetch_langfuse_trace.py` - Get specific trace
- `query_langfuse_traces.py` - Find traces with filters
- `check_langfuse_reasoning.py` - Check reasoning.summary across traces

## Development Patterns

Follow progressive investigation, test-first verification, and entity relationship validation patterns when working with content features.

Ready to help with content generation debugging, feature implementation, quality analysis, HTML/XML processing, and content workflow optimization!
