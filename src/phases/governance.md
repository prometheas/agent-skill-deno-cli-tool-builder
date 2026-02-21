# Governance Phase Module

This module defines prescriptive rules for product governance documentation: vision documents,
constitutions, and user stories.

---

## Vision Document Structure

A vision document shall follow this exact structure:

### Problem Section

The Problem section must:

- State the specific pain point in one or two sentences
- Describe the consequences of the problem
- Never propose solutions in this section

### Solution Section

The Solution section must:

- Provide a 2-3 sentence summary of the proposed solution
- Describe the delivery mechanism (e.g., "single self-contained binary")
- List target platforms if applicable

### Goals Section

The Goals section must:

- Use a bulleted list format
- Begin each item with a bold category label followed by a colon
- Make items measurable and specific
- Cover: target platforms, automation, scheduling, coverage, safety, sync, retention, configuration

### Non-Goals Section

The Non-Goals section must:

- Use a bulleted list format
- Explicitly state what the tool will NOT do
- Define clear boundaries to prevent scope creep

---

## Constitution Structure

A constitution shall follow this exact structure:

### Core Principles Section

Core Principles must:

- Use numbered Roman numeral articles (Article I, Article II, Article III, etc.)
- Give each article a clear, descriptive title
- Include the key principle in quotation marks
- Provide a WHY explanation after the quoted principle
- Order articles by importance (safety-critical principles first)

### Quality Standards Section

Quality Standards must:

- Use a bulleted list format
- Define measurable quality criteria
- Include standards for: test coverage, error handling, configuration, and commits

### Governance Section

The Governance section must:

- Include a version number using semantic versioning (MAJOR.MINOR.PATCH)
- Include a ratification date in ISO format (YYYY-MM-DD)
- Format: `Version: X.Y.Z | Ratified: YYYY-MM-DD`

### Amendment Rules

When amending the constitution:

- Increment PATCH for clarifications that do not change meaning
- Increment MINOR for new articles or expanded scope
- Increment MAJOR for changes to core principles
- Always update the ratification date

---

## User Story Format

### Story Identifier

Every user story must have a unique identifier:

- Format: `US-XX` where XX is a two-digit, zero-padded number
- Examples: US-01, US-02, US-10, US-11
- Story IDs shall be sequential within each project
- Never reuse deleted story IDs

### Story Structure

Each user story must follow this exact structure:

```markdown
### US-XX Story Title

**As a** [role] **I want** [capability] **So that** [benefit]

**Acceptance criteria:**

- [Criterion 1]
- [Criterion 2]
- [Criterion 3]

---
```

### Story Components

The story narrative must:

- Use bold markers: `**As a**`, `**I want**`, `**So that**`
- Define exactly one role, one capability, and one benefit
- Keep the narrative to 2-3 lines maximum

The acceptance criteria must:

- Use the heading `**Acceptance criteria:**` (bold, with colon)
- Use a bulleted list format
- Define testable, verifiable conditions
- Be specific about commands, paths, and behaviors

### Story Grouping

User stories must:

- Be grouped by feature area using level-2 headings (`## Feature Area`)
- Use level-3 headings for individual stories (`### US-XX Title`)
- Include a horizontal rule (`---`) separator after each story's acceptance criteria

---

## Platform-Agnostic Rule

The `user-stories.md` file must NEVER mention platform-specific tools:

- Never mention: launchd, systemd, Task Scheduler, cron, Windows Services
- Never mention platform-specific paths in acceptance criteria
- Use generic terms: "native OS scheduler", "platform-appropriate location"

Platform-specific implementation details belong exclusively in:

- `docs/features/platform/` directory
- Platform-specific design documents
- Implementation code comments

---

## When to Create vs Update Stories

### Create a New Story (new US-XX)

Create a new user story when:

- Adding a new user-facing capability
- Defining a new error handling behavior
- Introducing a new command or subcommand
- Adding a new configuration option

### Update an Existing Story

Update an existing story when:

- Refining acceptance criteria for clarity
- Correcting typos or formatting
- Adding missing edge cases to existing criteria
- Clarifying ambiguous requirements

### Never Reuse Deleted IDs

When a story is deleted:

- The story ID is permanently retired
- New stories must use the next available sequential number
- Document the reason for deletion in commit history

---

## Story Numbering Convention

Story numbers shall:

- Be sequential within each project (US-01, US-02, US-03, ...)
- Use two-digit zero-padding for numbers 1-99 (US-01 through US-99)
- Continue without zero-padding after US-99 (US-100, US-101, ...)
- Never skip numbers (gaps indicate deleted stories)
- Never be reordered to fill gaps
