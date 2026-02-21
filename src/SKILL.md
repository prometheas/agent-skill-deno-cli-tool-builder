---
name: deno-cli-tool-builder
description: Phase-triggered skill for building cross-platform Deno CLI tools — activates governance, spec-driven development, TDD, or build/release rules based on current task
---

# Deno CLI Tool Builder Skill

## Overview

This skill encodes a four-pillar methodology for building cross-platform Deno CLI tools:

1. **Product Governance** — Vision, constitution, and user stories that define what the tool does and why
2. **Spec-Driven Development** — Gherkin feature specifications that describe behavior before implementation
3. **Three-Layer TDD** — Unit, integration, and acceptance tests that verify behavior at appropriate granularity
4. **Build & Release** — Cross-compilation, packaging, and CI/CD pipelines that deliver artifacts to users

**Core Principle:** Every behavioral change flows from user story → feature spec → failing test → implementation → release artifact. This traceability ensures code changes are intentional, testable, and documented.

## Phase Detection

Load only the phase module(s) relevant to your current task:

| You are...                                           | Load phase(s)                                          |
|------------------------------------------------------|--------------------------------------------------------|
| Defining what the tool does, its principles, stories | `phases/governance.md`                                 |
| Writing or updating .feature files                   | `phases/spec-driven-development.md`                    |
| Implementing features, fixing bugs, refactoring      | `phases/three-layer-tdd.md`                            |
| Compiling binaries, packaging, creating releases     | `phases/build-and-release.md`                          |
| Changing behavior (both code and docs)               | `phases/three-layer-tdd.md` + doc-sync rules (below)   |

When in doubt, load `phases/three-layer-tdd.md` — most development work falls under TDD.

## Cross-Phase Rules

These rules apply regardless of which phase you are in.

### Doc-Sync Discipline

When implementation changes behavior, update in the **same changeset**:

1. `docs/product/user-stories.md` — if product-level intent changes (new story or acceptance criteria)
2. Affected `docs/features/**/*.feature` files — if observable behavior changes
3. `README.md` and any CLI documentation — if user-facing commands or options change

**Validation:** Run `scripts/validate-doc-sync.sh` after changing behavior to verify US-XX references match between stories and features.

### Story/Spec Boundary

Maintain strict separation between levels of abstraction:

| Document | Scope | Example |
|----------|-------|---------|
| `docs/product/user-stories.md` | Platform-agnostic intent, outcomes, acceptance criteria | "As a user, I want to back up my profiles so I can restore them later" |
| `docs/features/core/` | Platform-agnostic behavior specs | Backup command creates archive with specific structure |
| `docs/features/platform/` | OS-specific behavior with `@macos`/`@linux`/`@windows` tags | macOS scheduling uses launchd, Linux uses systemd |

**Rule:** Platform-specific decisions go in `docs/features/platform/`, never in `user-stories.md`.

### Naming Conventions

| Element | Convention | Examples |
|---------|------------|----------|
| File names | `lower-kebab-case` | `backup-steps.ts`, `user-stories.md` |
| Exceptions | UPPERCASE.md | `AGENTS.md`, `README.md`, `TESTING.md` |
| deno.json tasks | colon-separated | `test:unit`, `test:integration`, `build:macos:arm64` |
| Script files | `scripts/task--<family>.ts` | `scripts/task--release-macos.ts` |

**When adding/changing tasks:**
1. Update `deno.json` with the task definition
2. Update CI workflows (`.github/workflows/`) if the task runs in CI
3. Update docs (`docs/development/OVERVIEW.md`, `README.md`) if user-facing

**Validation:** Run `scripts/validate-task-naming.sh` after adding tasks.

### Validation Checkpoints

Run validators at specific points in your workflow:

| When | Run | Purpose |
|------|-----|---------|
| Before starting work | `scripts/validate-structure.sh` | Verify project structure is intact |
| After changing behavior | `scripts/validate-doc-sync.sh` | Verify story/feature references match |
| After adding tasks | `scripts/validate-task-naming.sh` | Verify naming conventions |
| After modifying tests | `scripts/validate-test-layers.sh` | Verify test files in correct directories |
| After modifying features | `scripts/validate-feature-tags.sh` | Verify @core/@platform tags |
| Before PR | All validators | Catch all drift before merge |

## Config Schema

Projects using this skill have a `.deno-cli-builder.json` configuration file:

```json
{
  "projectName": "my-cli-tool",
  "binaryName": "my-tool",
  "platforms": {
    "macos": true,
    "linux": true,
    "windows": true
  },
  "installers": {
    "pkg": true,
    "dmg": true,
    "deb": false,
    "rpm": false,
    "msi": false,
    "shell": true,
    "nix": false,
    "homebrew": false
  },
  "bddFramework": "@cucumber/cucumber",
  "entrypoint": "src/main.ts"
}
```

### Config Fields

| Field | Type | Description |
|-------|------|-------------|
| `projectName` | string | Human-readable project name (used in docs, release notes) |
| `binaryName` | string | Name of compiled binary (used in build commands, install paths) |
| `platforms` | object | Target platforms for compilation |
| `installers` | object | Installer formats to generate per platform |
| `bddFramework` | string | BDD framework for acceptance tests (default: `@cucumber/cucumber`) |
| `entrypoint` | string | Main TypeScript entry point for the CLI |

### Platform/Installer Matrix

| Installer | macOS | Linux | Windows |
|-----------|-------|-------|---------|
| `pkg` | Supported | N/A | N/A |
| `dmg` | Supported | N/A | N/A |
| `deb` | N/A | Documented | N/A |
| `rpm` | N/A | Documented | N/A |
| `msi` | N/A | N/A | Documented |
| `shell` | Supported | Supported | N/A |
| `nix` | Documented | Documented | N/A |
| `homebrew` | Documented | Documented | N/A |

**Legend:** Supported = templates provided, Documented = guidance only

## Claude Code Integration

### Installation

Clone or symlink this skill into the agent's skill directory:

```bash
# Clone
git clone https://github.com/prometheas/agent-skill-deno-cli-tool-builder.git \
  ~/.claude/skills/deno-cli-tool-builder

# Or symlink from local checkout
ln -s /path/to/agent-skill-deno-cli-tool-builder ~/.claude/skills/deno-cli-tool-builder
```

### Project Setup

The consuming project's `AGENTS.md` should reference this skill:

```markdown
## Skills

This project uses the [Deno CLI Tool Builder](~/.claude/skills/deno-cli-tool-builder/src/SKILL.md) skill.

Load the appropriate phase module based on your current task:
- Governance: `phases/governance.md`
- Specs: `phases/spec-driven-development.md`
- TDD: `phases/three-layer-tdd.md`
- Build: `phases/build-and-release.md`
```

### Agent Workflow

When the agent receives a task:

1. **Read the phase detection table** (above) to determine which module(s) to load
2. **Load the phase module(s)** for detailed rules and patterns
3. **Apply cross-phase rules** (doc-sync, naming conventions, validation) always
4. **Run validators** at appropriate checkpoints

### Project Initialization

To create a new Deno CLI project with this methodology:

```bash
~/.claude/skills/deno-cli-tool-builder/src/scripts/init.sh \
  --name "my-cli-tool" \
  --binary "mytool"
```

This scaffolds the full project structure including:
- Governance docs (`docs/product/`)
- Feature directories (`docs/features/core/`, `docs/features/platform/`)
- Test directories (`tests/unit/`, `tests/integration/`, `tests/acceptance/`)
- Build configuration (`deno.json`, `.deno-cli-builder.json`)
- CI workflows (`.github/workflows/`)

## Quick Reference

### File Structure

```
project/
├── AGENTS.md                    # Agent instructions, references this skill
├── README.md                    # User-facing documentation
├── deno.json                    # Tasks, imports, config
├── .deno-cli-builder.json       # Skill configuration
├── docs/
│   ├── product/
│   │   ├── vision.md            # Problem, solution, goals
│   │   ├── constitution.md      # Inviolable principles
│   │   └── user-stories.md      # US-XX stories with acceptance criteria
│   ├── features/
│   │   ├── core/                # Platform-agnostic .feature files
│   │   └── platform/            # OS-specific .feature files
│   └── development/
│       ├── OVERVIEW.md          # Dev environment setup
│       └── TESTING.md           # Test layer guide
├── src/
│   └── main.ts                  # CLI entrypoint
├── scripts/
│   ├── build-target.ts          # Cross-compilation
│   └── task--*.ts               # deno task implementations
└── tests/
    ├── unit/                    # Pure logic tests
    ├── integration/             # CLI sandbox tests
    └── acceptance/              # Gherkin step definitions
        ├── steps/
        └── support/
```

### Common Commands

```bash
# Validation
scripts/validate-structure.sh    # Check required dirs/files
scripts/validate-doc-sync.sh     # Check US-XX references
scripts/validate-task-naming.sh  # Check naming conventions

# Testing
deno task test:unit              # Run unit tests
deno task test:integration       # Run integration tests
deno task test:acceptance        # Run acceptance tests

# Building
deno task build:macos:arm64      # Build for macOS ARM
deno task build:linux:x64        # Build for Linux x64
deno task release:macos          # Full macOS release
```
