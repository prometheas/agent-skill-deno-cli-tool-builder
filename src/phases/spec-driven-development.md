# Spec-Driven Development Phase

This phase module provides prescriptive rules for authoring Gherkin feature specifications. Follow these conventions to ensure consistent, traceable, and maintainable specifications.

---

## 1. Directory Convention

Place feature files in one of two directories based on platform dependency:

| Directory | Purpose |
|-----------|---------|
| `docs/features/core/` | Platform-agnostic features that behave identically across all operating systems |
| `docs/features/platform/` | Features with OS-specific behavior or tool dependencies |

**Rule:** If a feature contains ANY platform-specific scenario, place the entire feature file in `platform/`. Only truly universal features belong in `core/`.

---

## 2. Tagging

Apply tags at the Feature and Scenario levels to enable selective test execution.

### Feature-Level Tags

| Tag | Usage |
|-----|-------|
| `@core` | Apply to ALL Feature declarations in `docs/features/core/` |
| `@platform` | Apply to ALL Feature declarations in `docs/features/platform/` |

**Rule:** Every Feature MUST have exactly one of `@core` or `@platform` as its first tag.

### Scenario-Level Tags

| Tag | Usage |
|-----|-------|
| `@macos` | Apply to scenarios that use macOS-specific tools (launchd, etc.) |
| `@linux` | Apply to scenarios that use Linux-specific tools (systemd, etc.) |
| `@windows` | Apply to scenarios that use Windows-specific tools (Task Scheduler, etc.) |

**Rule:** Platform tags go on individual Scenarios, not on the Feature. A single feature file MAY contain scenarios for multiple platforms.

**Example:**
```gherkin
@platform
Feature: Scheduling
  As a user
  I want automatic backups to run on a schedule

  @macos
  Scenario: Daily backup scheduled via launchd
    Given the backup tool is installed
    When the scheduler is queried
    Then a launchd agent "com.example.backup.daily" is loaded

  @linux
  Scenario: Daily backup scheduled via systemd timer
    Given the backup tool is installed
    When the scheduler is queried
    Then a systemd user timer "backup-daily.timer" is active
```

---

## 3. Story Reference

Link each scenario to its originating user story for traceability.

**Format:**
```gherkin
# US-XX: Story Title
Scenario: Descriptive scenario name
```

**Rules:**
- Place the story reference comment on the line IMMEDIATELY before the Scenario
- Use format `# US-XX:` where XX is the user story number
- Include the story title after the colon for context
- If multiple scenarios implement the same story, each gets the same reference

**Example:**
```gherkin
# US-03: Manual Daily Backup
Scenario: Create a daily backup manually
  When a daily backup is created
  Then an archive exists matching pattern "backup-daily-\d{4}-\d{2}-\d{2}\.tar\.gz"

# US-03: Manual Daily Backup
Scenario: Backup adds suffix when same-day archive already exists
  Given a daily backup archive "backup-daily-2026-01-15.tar.gz" already exists
  When a daily backup is created
  Then an archive exists matching pattern "backup-daily-2026-01-15-2\.tar\.gz"
```

---

## 4. Background Blocks

Use Background to establish shared preconditions for all scenarios in a feature.

**Rules:**
- Limit Background to 2-3 steps maximum
- Include only Given steps (preconditions), never When or Then
- Use Background for state that ALL scenarios in the feature require
- If a precondition applies to only some scenarios, put it in those scenarios instead

**Example:**
```gherkin
Background:
  Given a profile directory containing:
    | file              | content                |
    | data.sqlite       | test data              |
    | config.json       | {"setting": true}      |
  And a backup directory exists at the configured path
```

**Anti-pattern:**
```gherkin
# BAD: Too many steps in Background
Background:
  Given the application is installed
  And the user is logged in
  And the database is initialized
  And the cache is cleared
  And the config file is valid
  And the network is available
```

---

## 5. DataTable Fixtures

Use Gherkin DataTables to provide structured test data in Given steps.

**Rules:**
- First row MUST be column headers
- Use meaningful, descriptive column names
- Keep tables focused on essential data only
- Use pipes for alignment and readability

**Formats:**

### Two-Column Key-Value Tables
```gherkin
Given a profile directory containing:
  | file            | content        |
  | places.sqlite   | test data      |
  | prefs.js        | user_pref();   |
```

### Multi-Column Data Tables
```gherkin
Given a config file exists at the platform default location:
  | platform | path                                     |
  | macos    | ~/.config/app/settings.toml              |
  | linux    | ~/.config/app/settings.toml              |
  | windows  | %APPDATA%\app\settings.toml              |
```

**Rule:** Column headers use lowercase_snake_case. Content uses appropriate casing for the data type.

---

## 6. Scenario Naming

Write scenario names in imperative voice describing what is being verified.

**Rules:**
- Start with a noun or verb that describes the action/subject
- Describe observable behavior, not implementation details
- Keep names concise but descriptive (aim for 3-8 words)
- Avoid "should" or "test that" phrasing

**Good Examples:**
- `Backup creates timestamped archive`
- `SQLite databases are backed up safely`
- `Security-sensitive files are excluded`
- `Error when profile directory does not exist`
- `Configuration is read from default location`

**Bad Examples:**
- `Test that the backup works` (vague, uses "test that")
- `It should create a backup file` (uses "should", starts with "It")
- `Verify the backup functionality operates correctly` (wordy, vague)
- `testBackupCreation` (camelCase, not descriptive)

---

## 7. Scenario Outline

Use Scenario Outline for matrix testing when behavior is identical across variations.

**Rules:**
- Use when the same steps apply with different input values
- Place the Examples table at the end of the Scenario Outline
- Use `<placeholder>` syntax in steps to reference Examples columns
- Tag the Scenario Outline (not the Examples table) with relevant tags

**Platform Matrix Example:**
```gherkin
Scenario Outline: Scheduled backup runs without user interaction
  Given the backup tool is installed on <platform>
  And no user is logged in interactively
  When the scheduled backup time is reached
  Then a backup archive is created
  And no interactive prompts are displayed

  Examples:
    | platform |
    | macos    |
    | linux    |
    | windows  |
```

**Rule:** Prefer Scenario Outline over copy-pasting scenarios with minor variations. If behavior differs significantly between variations, use separate Scenarios instead.

---

## 8. Core vs Platform Decision

Use this decision tree to determine where a feature file belongs:

```
Does the feature mention ANY of these?
  - launchd, systemd, Task Scheduler
  - Platform-specific paths (%APPDATA%, ~/Library, etc.)
  - OS-specific APIs or commands
  - Different behavior per OS
     |
     v
   YES --> docs/features/platform/ with @platform tag
     |
     v
    NO --> Does behavior work identically on macOS, Linux, AND Windows?
            |
            v
          YES --> docs/features/core/ with @core tag
            |
            v
           NO --> docs/features/platform/ with @platform tag
```

**Quick Reference:**

| Contains | Classification |
|----------|----------------|
| launchd agent | platform |
| systemd timer | platform |
| Task Scheduler | platform |
| Platform-specific paths | platform |
| File I/O only | core |
| Database operations | core |
| Configuration parsing | core |
| Archive creation | core |

---

## 9. Feature-to-Step Mapping

Organize step definition files to mirror feature files.

**Rules:**
- Create one step definition file per feature area
- Name the step file after the feature: `{feature}-steps.ts`
- Place step files in `tests/steps/` directory
- Import shared step utilities from a common module

**Mapping:**

| Feature File | Step Definition File |
|--------------|---------------------|
| `backup.feature` | `backup-steps.ts` |
| `scheduling.feature` | `scheduling-steps.ts` |
| `configuration.feature` | `configuration-steps.ts` |

**Step File Structure:**
```typescript
// tests/steps/backup-steps.ts
import { Given, When, Then } from "@cucumber/cucumber";
import { World } from "../support/world.ts";

Given("a profile directory containing:", async function(this: World, table) {
  // Implementation
});

When("a daily backup is created", async function(this: World) {
  // Implementation
});

Then("an archive exists matching pattern {string}", async function(this: World, pattern: string) {
  // Implementation
});
```

**Rule:** Reusable steps (e.g., "the exit code is 0") belong in a shared file like `common-steps.ts`.

---

## Checklist

Before committing a feature file, verify:

- [ ] Feature has `@core` or `@platform` tag
- [ ] Feature is in the correct directory (`core/` or `platform/`)
- [ ] All scenarios have `# US-XX:` story references
- [ ] Background has 2-3 steps maximum (if present)
- [ ] DataTables have header rows
- [ ] Scenario names are in imperative voice
- [ ] Platform-specific scenarios have `@macos`, `@linux`, or `@windows` tags
- [ ] Scenario Outlines are used for identical cross-platform behavior
- [ ] A corresponding step definition file exists or is planned
