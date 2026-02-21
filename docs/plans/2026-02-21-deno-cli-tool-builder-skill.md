# Deno CLI Tool Builder Skill Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Create a reusable, phase-triggered AI agent skill for building cross-platform Deno CLI tools with product governance, spec-driven development, three-layer TDD, and multi-platform build/release pipelines.

**Architecture:** The skill is organized under `src/` with a main `SKILL.md` entry point that routes to phase-specific modules based on current task. Shell scripts handle project initialization and validation, with bats tests ensuring script correctness. Templates provide scaffolding for new projects.

**Tech Stack:** POSIX shell (scripts), Bats (testing), Markdown (skill docs), Gherkin (feature templates), TypeScript (build script templates), GitHub Actions (CI templates)

---

## Phase 0: Project Foundation

### Task 0.1: Create Directory Structure

**Files:**
- Create: `src/` (skill root)
- Create: `src/phases/`
- Create: `src/templates/`
- Create: `src/scripts/`
- Create: `src/references/`
- Create: `tests/`
- Create: `docs/product/`

**Step 1: Create all directories**

```bash
mkdir -p src/{phases,templates,scripts,references}
mkdir -p src/templates/{governance,features,project,development,tests,scripts,ci,installers}
mkdir -p tests
mkdir -p docs/product
```

**Step 2: Verify structure**

Run: `find . -type d | grep -E '^\./(src|tests|docs)' | sort`

Expected:
```
./docs
./docs/plans
./docs/product
./src
./src/phases
./src/references
./src/scripts
./src/templates
./src/templates/ci
./src/templates/development
./src/templates/features
./src/templates/governance
./src/templates/installers
./src/templates/project
./src/templates/scripts
./src/templates/tests
./tests
```

**Step 3: Commit**

```bash
git add -A
git commit -m "chore: create initial directory structure"
```

---

### Task 0.2: Create LICENSE File

**Files:**
- Create: `LICENSE`

**Step 1: Write MIT license**

```text
MIT License

Copyright (c) 2026 Prometheas

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

**Step 2: Commit**

```bash
git add LICENSE
git commit -m "chore: add MIT license"
```

---

### Task 0.3: Create Vision Document (This Project)

**Files:**
- Create: `docs/product/vision.md`

**Step 1: Write vision document**

```markdown
# Vision: Deno CLI Tool Builder Skill

## Problem

Building cross-platform CLI tools with Deno requires mastering multiple disciplines: product governance (vision, principles, user stories), behavior-driven development (Gherkin specs), test-driven development (unit/integration/acceptance layers), and platform-specific build/release pipelines. Each discipline has established best practices, but they're scattered across documentation, blog posts, and tribal knowledge.

AI agents assisting with CLI tool development lack structured guidance for this workflow. Without a coherent methodology, agents produce inconsistent results: missing user stories, incomplete test coverage, platform-specific bugs, and manual release processes.

## Solution

A reusable, phase-triggered AI agent skill that encodes a complete methodology for Deno CLI tool development. The skill activates only the rules relevant to the current task (governance, spec authoring, TDD, or build/release), keeping context proportional. Companion shell scripts provide deterministic project scaffolding and validation.

## Goals

- Encode the four-pillar methodology (governance, specs, TDD, build/release) as actionable rules
- Provide phase-triggered loading so agents only receive relevant context
- Ship shell scripts for project initialization and validation
- Include templates for all project artifacts (docs, features, tests, scripts, CI)
- Enable agents to guide projects from empty directory to published release
- Support macOS, Linux, and Windows targets with extensible installer patterns

## Non-Goals

- Runtime framework or library code (this is documentation and scripts only)
- IDE plugins or editor integrations
- Graphical user interfaces
- Support for non-Deno runtimes (Node.js, Bun, etc.)
- Package manager publishing (npm, crates.io, etc.)
```

**Step 2: Commit**

```bash
git add docs/product/vision.md
git commit -m "docs: add vision document for skill project"
```

---

### Task 0.4: Create Constitution Document (This Project)

**Files:**
- Create: `docs/product/constitution.md`

**Step 1: Write constitution document**

```markdown
# Constitution: Deno CLI Tool Builder Skill

This constitution establishes inviolable principles governing the development and maintenance of the Deno CLI Tool Builder skill. These articles may only be amended through the governance process defined herein.

---

## Article I: Phase Isolation

**The skill shall load only context relevant to the current task.**

Phase modules (`governance.md`, `spec-driven-development.md`, `three-layer-tdd.md`, `build-and-release.md`) are loaded individually based on task detection. Cross-phase rules in `SKILL.md` are always active but minimal. This ensures agents receive focused guidance without context bloat.

---

## Article II: Spec-First Development

**Every behavioral change shall flow from specification.**

The canonical flow is: user story → feature spec → failing test → implementation → release artifact. No code change affecting behavior shall be merged without corresponding spec updates. This maintains traceability from user intent to shipped code.

---

## Article III: Platform Symmetry

**Platform-agnostic and platform-specific concerns shall remain separate.**

User stories describe intent without platform details. Core features (`docs/features/core/`) define platform-agnostic behavior. Platform features (`docs/features/platform/`) isolate OS-specific behavior with appropriate tags (`@macos`, `@linux`, `@windows`). This separation enables clear reasoning about what varies across platforms.

---

## Article IV: Shell-First Scripts

**Companion scripts shall be POSIX shell unless complexity demands otherwise.**

Initialization and validation scripts are POSIX shell for maximum portability. TypeScript is reserved for build/release script *templates* where JSON parsing, async operations, or `deno compile` wrapping justify the complexity. This minimizes runtime dependencies for the skill itself.

---

## Article V: Template Generality

**Templates shall be fully generic with explicit placeholders.**

All templates use `{{VARIABLE}}` syntax for substitution and `<!-- Guidance: ... -->` comments for agent instruction. No project-specific content shall appear in templates. Substituted templates must produce valid files (parseable JSON, YAML, Gherkin, etc.).

---

## Article VI: Validation Rigor

**Validation scripts shall be comprehensive and fail-fast.**

Each validator checks one concern, accumulates all violations, reports with file:line precision, and exits non-zero on any violation. Validators run before work begins (structure), after behavioral changes (doc-sync), and before PR (all). This catches drift early.

---

## Quality Standards

- All shell scripts pass `shellcheck` with no warnings
- All templates produce valid output when substituted
- All phase modules are actionable (prescriptive, not descriptive)
- All validation scripts have corresponding bats test coverage
- Documentation uses consistent terminology and formatting

---

## Governance

### Versioning

This skill follows semantic versioning:
- MAJOR: Breaking changes to skill structure, phase boundaries, or script interfaces
- MINOR: New templates, validators, or phase content additions
- PATCH: Fixes, clarifications, typo corrections

### Amendment Process

1. Propose amendment via pull request with rationale
2. Amendment must not violate existing articles (unless amending that article)
3. Article changes require explicit acknowledgment of impact
4. Constitution version increments with each amendment

### Current Version

Constitution v1.0.0 — Established 2026-02-21
```

**Step 2: Commit**

```bash
git add docs/product/constitution.md
git commit -m "docs: add constitution document for skill project"
```

---

### Task 0.5: Create Initial README

**Files:**
- Create: `README.md`

**Step 1: Write README**

```markdown
# Deno CLI Tool Builder Skill

A phase-triggered AI agent skill for building cross-platform Deno CLI tools.

## Overview

This skill encodes a complete methodology for Deno CLI tool development across four pillars:

1. **Product Governance** — Vision, constitution, and user stories
2. **Spec-Driven Development** — Gherkin feature specifications
3. **Three-Layer TDD** — Unit, integration, and acceptance testing
4. **Build & Release** — Cross-compilation, packaging, and CI/CD

The skill loads only the rules relevant to your current task, keeping context proportional.

## Installation

Clone or symlink into your agent's skill directory:

```bash
# Claude Code
git clone https://github.com/prometheas/agent-skill-deno-cli-tool-builder.git \
  ~/.claude/skills/deno-cli-tool-builder

# Or symlink
ln -s /path/to/agent-skill-deno-cli-tool-builder ~/.claude/skills/deno-cli-tool-builder
```

## Quick Start

Initialize a new Deno CLI project:

```bash
./src/scripts/init.sh --name "my-tool" --binary "mytool"
```

This creates the full project structure with governance docs, test scaffolding, and CI workflows.

## Validation

Run validators to check project health:

```bash
./src/scripts/validate-structure.sh      # Required dirs/files exist
./src/scripts/validate-doc-sync.sh       # US-XX refs match stories <-> features
./src/scripts/validate-task-naming.sh    # Task naming conventions
./src/scripts/validate-test-layers.sh    # Test files in correct directories
./src/scripts/validate-feature-tags.sh   # @core/@platform tags
```

## Phase Detection

The skill automatically detects which phase you're in:

| You are...                                          | Loaded phase                |
|-----------------------------------------------------|-----------------------------|
| Defining what the tool does, its principles, stories | `phases/governance.md`      |
| Writing or updating .feature files                   | `phases/spec-driven-development.md` |
| Implementing features, fixing bugs, refactoring      | `phases/three-layer-tdd.md` |
| Compiling binaries, packaging, creating releases     | `phases/build-and-release.md` |

## Origin

This methodology was extracted from [zen-browser-profile-snapshots](https://github.com/prometheas/zen-browser-profile-snapshots), a Deno CLI tool for managing Zen Browser profile backups.

## License

MIT
```

**Step 2: Commit**

```bash
git add README.md
git commit -m "docs: add initial README"
```

---

## Phase 1: Fetch Reference Material

### Task 1.1: Fetch Governance Reference Files

**Files:**
- Create: `src/references/governance/AGENTS.md`
- Create: `src/references/governance/vision.md`
- Create: `src/references/governance/constitution.md`
- Create: `src/references/governance/user-stories.md`

**Step 1: Create governance references directory**

```bash
mkdir -p src/references/governance
```

**Step 2: Fetch AGENTS.md**

Use WebFetch to retrieve:
- URL: `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/AGENTS.md`
- Save to: `src/references/governance/AGENTS.md`

**Step 3: Fetch vision.md**

Use WebFetch to retrieve:
- URL: `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/docs/product/vision.md`
- Save to: `src/references/governance/vision.md`

**Step 4: Fetch constitution.md**

Use WebFetch to retrieve:
- URL: `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/docs/product/constitution.md`
- Save to: `src/references/governance/constitution.md`

**Step 5: Fetch user-stories.md**

Use WebFetch to retrieve:
- URL: `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/docs/product/user-stories.md`
- Save to: `src/references/governance/user-stories.md`

**Step 6: Commit**

```bash
git add src/references/governance/
git commit -m "docs: fetch governance reference files from zen-browser-profile-snapshots"
```

---

### Task 1.2: Fetch Gherkin Reference Files

**Files:**
- Create: `src/references/features/backup.feature`
- Create: `src/references/features/restore.feature`
- Create: `src/references/features/configuration.feature`
- Create: `src/references/features/scheduling.feature`
- Create: `src/references/features/install.feature`

**Step 1: Create features references directory**

```bash
mkdir -p src/references/features
```

**Step 2: Fetch core features**

Use WebFetch to retrieve:
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/docs/features/core/backup.feature`
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/docs/features/core/restore.feature`
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/docs/features/core/configuration.feature`

**Step 3: Fetch platform features**

Use WebFetch to retrieve:
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/docs/features/platform/scheduling.feature`
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/docs/features/platform/install.feature`

**Step 4: Commit**

```bash
git add src/references/features/
git commit -m "docs: fetch gherkin reference files from zen-browser-profile-snapshots"
```

---

### Task 1.3: Fetch Testing Reference Files

**Files:**
- Create: `src/references/testing/TESTING.md`
- Create: `src/references/testing/OVERVIEW.md`
- Create: `src/references/testing/backup-steps.ts`
- Create: `src/references/testing/world.ts`
- Create: `src/references/testing/task--test-acceptance.ts`

**Step 1: Create testing references directory**

```bash
mkdir -p src/references/testing
```

**Step 2: Fetch testing docs**

Use WebFetch to retrieve:
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/docs/development/TESTING.md`
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/docs/development/OVERVIEW.md`

**Step 3: Fetch step definitions and world**

Use WebFetch to retrieve:
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/tests/acceptance/steps/backup-steps.ts`
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/tests/acceptance/support/world.ts`
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/scripts/task--test-acceptance.ts`

**Step 4: Commit**

```bash
git add src/references/testing/
git commit -m "docs: fetch testing reference files from zen-browser-profile-snapshots"
```

---

### Task 1.4: Fetch Build & Release Reference Files

**Files:**
- Create: `src/references/build/deno.json`
- Create: `src/references/build/build-target.ts`
- Create: `src/references/build/embedded-version.ts`
- Create: `src/references/build/task--release-macos.ts`
- Create: `src/references/build/task--release-linux.ts`
- Create: `src/references/build/generate-combined-release-notes.ts`
- Create: `src/references/build/install-from-release.sh`

**Step 1: Create build references directory**

```bash
mkdir -p src/references/build
```

**Step 2: Fetch build scripts**

Use WebFetch to retrieve:
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/deno.json`
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/scripts/build-target.ts`
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/scripts/embedded-version.ts`
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/scripts/task--release-macos.ts`
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/scripts/task--release-linux.ts`
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/scripts/generate-combined-release-notes.ts`
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/scripts/install-from-release.sh`

**Step 3: Commit**

```bash
git add src/references/build/
git commit -m "docs: fetch build and release reference files from zen-browser-profile-snapshots"
```

---

### Task 1.5: Fetch CI/CD Reference Files

**Files:**
- Create: `src/references/ci/ci-linux.yml`
- Create: `src/references/ci/release-combined.yml`
- Create: `src/references/ci/release-macos.yml`
- Create: `src/references/ci/release-linux.yml`

**Step 1: Create ci references directory**

```bash
mkdir -p src/references/ci
```

**Step 2: Fetch CI workflows**

Use WebFetch to retrieve:
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/.github/workflows/ci-linux.yml`
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/.github/workflows/release-combined.yml`
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/.github/workflows/release-macos.yml`
- `https://raw.githubusercontent.com/prometheas/zen-browser-profile-snapshots/8ea20f7/.github/workflows/release-linux.yml`

**Step 3: Commit**

```bash
git add src/references/ci/
git commit -m "docs: fetch CI/CD reference files from zen-browser-profile-snapshots"
```

---

## Phase 2: Write Core Skill Files

### Task 2.1: Write SKILL.md

**Files:**
- Create: `src/SKILL.md`

**Step 1: Write the main skill file**

Study the reference files fetched in Phase 1, then write `src/SKILL.md` following the Content Specification from the project definition:

1. Metadata (YAML frontmatter with name and description)
2. Overview (four-pillar methodology)
3. Phase Detection Table
4. Cross-Phase Rules (Doc-Sync, Story/Spec Boundary, Naming Conventions, Validation)
5. Config Schema (`.deno-cli-builder.json`)
6. Claude Code Integration instructions

Reference: Project definition "SKILL.md Content Specification" section

**Step 2: Verify skill file structure**

Run: `head -50 src/SKILL.md`

Expected: YAML frontmatter followed by Overview section

**Step 3: Commit**

```bash
git add src/SKILL.md
git commit -m "feat: add main SKILL.md entry point"
```

---

### Task 2.2: Write Governance Phase Module

**Files:**
- Create: `src/phases/governance.md`

**Step 1: Study reference files**

Read and analyze:
- `src/references/governance/vision.md`
- `src/references/governance/constitution.md`
- `src/references/governance/user-stories.md`

**Step 2: Write governance.md**

Generalize patterns into rules covering:
- Vision document structure (Problem, Solution, Goals, Non-Goals)
- Constitution structure (Numbered Articles, Quality Standards, Governance)
- User story format (US-XX IDs, As a/I want/So that, Acceptance Criteria)
- Platform-agnostic rule
- When to create vs update stories
- Story numbering convention

**Step 3: Commit**

```bash
git add src/phases/governance.md
git commit -m "feat: add governance phase module"
```

---

### Task 2.3: Write Spec-Driven Development Phase Module

**Files:**
- Create: `src/phases/spec-driven-development.md`

**Step 1: Study reference files**

Read and analyze:
- `src/references/features/backup.feature`
- `src/references/features/scheduling.feature`
- `src/references/features/configuration.feature`

**Step 2: Write spec-driven-development.md**

Generalize patterns into rules covering:
- Directory convention (core/ vs platform/)
- Tagging (@core, @platform, @macos/@linux/@windows)
- Story references (# US-XX: Title)
- Background blocks
- DataTable fixtures
- Scenario naming
- Scenario Outline usage
- Core vs platform decision criteria
- Feature-to-step mapping

**Step 3: Commit**

```bash
git add src/phases/spec-driven-development.md
git commit -m "feat: add spec-driven-development phase module"
```

---

### Task 2.4: Write Three-Layer TDD Phase Module

**Files:**
- Create: `src/phases/three-layer-tdd.md`

**Step 1: Study reference files**

Read and analyze:
- `src/references/testing/TESTING.md`
- `src/references/testing/backup-steps.ts`
- `src/references/testing/world.ts`
- `src/references/testing/task--test-acceptance.ts`

**Step 2: Write three-layer-tdd.md**

Generalize patterns into rules covering:
- Unit tests (tests/unit/) — pure logic, no I/O
- Integration tests (tests/integration/) — CLI in temp sandbox
- Acceptance tests (tests/acceptance/) — Gherkin step definitions
- Decision guide (which layer for what)
- TDD iron law (failing test first)
- Run order
- Pre-PR checklist
- Cucumber setup (World class, step imports, setWorldConstructor)
- Step timeout
- Test task naming
- BDD framework escape hatch

**Step 3: Commit**

```bash
git add src/phases/three-layer-tdd.md
git commit -m "feat: add three-layer-tdd phase module"
```

---

### Task 2.5: Write Build and Release Phase Module

**Files:**
- Create: `src/phases/build-and-release.md`

**Step 1: Study reference files**

Read and analyze:
- `src/references/build/build-target.ts`
- `src/references/build/embedded-version.ts`
- `src/references/build/task--release-macos.ts`
- `src/references/build/task--release-linux.ts`
- `src/references/build/generate-combined-release-notes.ts`
- `src/references/build/install-from-release.sh`
- `src/references/ci/release-combined.yml`

**Step 2: Write build-and-release.md**

Generalize patterns into rules covering:
- Cross-compilation (deno compile --target)
- Platform targets
- Version embedding pattern
- Version resolution priority
- Smoke check
- SHA-256 checksums
- Installer patterns (full: pkg, dmg, shell; documented: deb, rpm, msi, nix, homebrew)
- Release notes generation
- CI workflow patterns
- Task-to-script mapping

**Step 3: Commit**

```bash
git add src/phases/build-and-release.md
git commit -m "feat: add build-and-release phase module"
```

---

## Phase 3: Write Templates

### Task 3.1: Write Governance Templates

**Files:**
- Create: `src/templates/governance/vision.md.tmpl`
- Create: `src/templates/governance/constitution.md.tmpl`
- Create: `src/templates/governance/user-stories.md.tmpl`

**Step 1: Write vision.md.tmpl**

Generalize `src/references/governance/vision.md` with:
- `{{PROJECT_NAME}}` placeholder
- `<!-- Guidance: ... -->` comments explaining each section

**Step 2: Write constitution.md.tmpl**

Generalize `src/references/governance/constitution.md` with:
- `{{PROJECT_NAME}}` placeholder
- `{{DATE}}` placeholder
- Guidance comments for adding articles

**Step 3: Write user-stories.md.tmpl**

Generalize `src/references/governance/user-stories.md` with:
- `{{PROJECT_NAME}}` placeholder
- Example story structure with guidance

**Step 4: Commit**

```bash
git add src/templates/governance/
git commit -m "feat: add governance templates"
```

---

### Task 3.2: Write Project Templates

**Files:**
- Create: `src/templates/project/deno.json.tmpl`
- Create: `src/templates/project/AGENTS.md.tmpl`
- Create: `src/templates/project/gitignore.tmpl`

**Step 1: Write deno.json.tmpl**

Generalize `src/references/build/deno.json` with:
- `{{PROJECT_NAME}}` placeholder
- `{{BINARY_NAME}}` placeholder
- Task naming convention (colon format)
- Platform-conditional tasks marked with comments

**Step 2: Write AGENTS.md.tmpl**

Generalize `src/references/governance/AGENTS.md` with:
- `{{PROJECT_NAME}}` placeholder
- Reference to governance docs
- Source of truth hierarchy

**Step 3: Write gitignore.tmpl**

Create standard .gitignore for Deno CLI projects:
- dist/
- coverage/
- .env
- *.local

**Step 4: Commit**

```bash
git add src/templates/project/
git commit -m "feat: add project templates"
```

---

### Task 3.3: Write Development Doc Templates

**Files:**
- Create: `src/templates/development/OVERVIEW.md.tmpl`
- Create: `src/templates/development/TESTING.md.tmpl`

**Step 1: Write OVERVIEW.md.tmpl**

Generalize `src/references/testing/OVERVIEW.md` with:
- `{{PROJECT_NAME}}` placeholder
- `{{BINARY_NAME}}` placeholder
- Generic environment setup
- Task conventions

**Step 2: Write TESTING.md.tmpl**

Generalize `src/references/testing/TESTING.md` with:
- Three-layer explanation
- When to use each layer
- Commands

**Step 3: Commit**

```bash
git add src/templates/development/
git commit -m "feat: add development documentation templates"
```

---

### Task 3.4: Write Feature Templates

**Files:**
- Create: `src/templates/features/core-feature.feature.tmpl`
- Create: `src/templates/features/platform-feature.feature.tmpl`

**Step 1: Write core-feature.feature.tmpl**

Create template with:
- `@core` tag
- `{{FEATURE_NAME}}` placeholder
- Background block example
- Scenario with US-XX reference
- DataTable example

**Step 2: Write platform-feature.feature.tmpl**

Create template with:
- `@platform` tag
- Platform-specific scenario tags
- `{{FEATURE_NAME}}` placeholder
- Platform-specific step examples

**Step 3: Verify templates are valid Gherkin**

Run: `grep -E '^Feature:|^Scenario:|^Given|^When|^Then' src/templates/features/*.tmpl`

**Step 4: Commit**

```bash
git add src/templates/features/
git commit -m "feat: add feature templates"
```

---

### Task 3.5: Write Test Templates

**Files:**
- Create: `src/templates/tests/unit-test.ts.tmpl`
- Create: `src/templates/tests/integration-test.ts.tmpl`
- Create: `src/templates/tests/world.ts.tmpl`
- Create: `src/templates/tests/step-definition.ts.tmpl`

**Step 1: Write unit-test.ts.tmpl**

Create Deno test skeleton with:
- `Deno.test()` pattern
- `assertEquals` import
- `{{TEST_NAME}}` placeholder

**Step 2: Write integration-test.ts.tmpl**

Create integration test skeleton with:
- Temp directory setup
- CLI invocation pattern
- Cleanup

**Step 3: Write world.ts.tmpl**

Generalize `src/references/testing/world.ts` with:
- Per-scenario state (cwd, env, stdout, stderr, exitCode)
- `{{PROJECT_NAME}}` placeholder

**Step 4: Write step-definition.ts.tmpl**

Generalize `src/references/testing/backup-steps.ts` with:
- World usage pattern
- DataTable parsing
- `{{FEATURE_NAME}}` placeholder

**Step 5: Commit**

```bash
git add src/templates/tests/
git commit -m "feat: add test templates"
```

---

### Task 3.6: Write Script Templates

**Files:**
- Create: `src/templates/scripts/build-target.ts.tmpl`
- Create: `src/templates/scripts/embedded-version.ts.tmpl`
- Create: `src/templates/scripts/release-platform.ts.tmpl`
- Create: `src/templates/scripts/task--test-acceptance.ts.tmpl`
- Create: `src/templates/scripts/install-from-release.sh.tmpl`

**Step 1: Generalize build-target.ts**

Create template from `src/references/build/build-target.ts` with:
- `{{BINARY_NAME}}` placeholder
- `{{ENTRYPOINT}}` placeholder

**Step 2: Generalize embedded-version.ts**

Create template from `src/references/build/embedded-version.ts`

**Step 3: Generalize release-platform.ts**

Create template combining macOS and Linux patterns with:
- Platform detection
- `{{BINARY_NAME}}` placeholder
- Conditional installer steps

**Step 4: Generalize task--test-acceptance.ts**

Create template from `src/references/testing/task--test-acceptance.ts` with:
- Mode selection
- Tag filtering

**Step 5: Generalize install-from-release.sh**

Create template from `src/references/build/install-from-release.sh` with:
- `{{REPO_OWNER}}` placeholder
- `{{REPO_NAME}}` placeholder
- `{{BINARY_NAME}}` placeholder

**Step 6: Commit**

```bash
git add src/templates/scripts/
git commit -m "feat: add script templates"
```

---

### Task 3.7: Write CI Templates

**Files:**
- Create: `src/templates/ci/ci.yml.tmpl`
- Create: `src/templates/ci/release-platform.yml.tmpl`
- Create: `src/templates/ci/release-combined.yml.tmpl`

**Step 1: Generalize ci.yml**

Create template from `src/references/ci/ci-linux.yml` with:
- Lint, typecheck, unit, integration, acceptance jobs
- `{{PROJECT_NAME}}` placeholder

**Step 2: Generalize release-platform.yml**

Create template combining macOS and Linux release patterns with:
- Platform parameter
- Version resolution
- Artifact upload

**Step 3: Generalize release-combined.yml**

Create template from `src/references/ci/release-combined.yml` with:
- Parallel platform builds
- Combined release notes
- `{{REPO_OWNER}}` placeholder

**Step 4: Verify YAML validity**

Run: `deno eval "import yaml from 'npm:yaml'; console.log('valid')" < src/templates/ci/ci.yml.tmpl`

**Step 5: Commit**

```bash
git add src/templates/ci/
git commit -m "feat: add CI workflow templates"
```

---

### Task 3.8: Write Installer Templates

**Files:**
- Create: `src/templates/installers/macos-pkg-postinstall.sh.tmpl`
- Create: `src/templates/installers/macos-dmg-readme.txt.tmpl`

**Step 1: Write macos-pkg-postinstall.sh.tmpl**

Create POSIX shell script template for arch detection and binary symlinking:
- `{{BINARY_NAME}}` placeholder
- `uname -m` detection
- Symlink to /usr/local/bin

**Step 2: Write macos-dmg-readme.txt.tmpl**

Create README template for DMG contents:
- Installation instructions
- `{{PROJECT_NAME}}` placeholder

**Step 3: Verify shell script validity**

Run: `shellcheck src/templates/installers/macos-pkg-postinstall.sh.tmpl`

**Step 4: Commit**

```bash
git add src/templates/installers/
git commit -m "feat: add installer templates"
```

---

## Phase 4: Write Shell Scripts

### Task 4.1: Write validate-structure.sh

**Files:**
- Create: `src/scripts/validate-structure.sh`

**Step 1: Write the validation script**

```bash
#!/bin/sh
# validate-structure.sh — Verify required directories and files exist
set -e

violations=0

check_dir() {
    if [ ! -d "$1" ]; then
        echo "VIOLATION: Missing required directory: $1" >&2
        violations=$((violations + 1))
    fi
}

check_file() {
    if [ ! -f "$1" ]; then
        echo "VIOLATION: Missing required file: $1" >&2
        violations=$((violations + 1))
    fi
}

# Required directories
check_dir "docs/product"
check_dir "docs/features/core"
check_dir "docs/features/platform"
check_dir "tests/unit"
check_dir "tests/integration"
check_dir "tests/acceptance"
check_dir "src"
check_dir "scripts"

# Required files
check_file "docs/product/vision.md"
check_file "docs/product/constitution.md"
check_file "docs/product/user-stories.md"
check_file "deno.json"
check_file ".deno-cli-builder.json"
check_file "README.md"

if [ "$violations" -gt 0 ]; then
    echo "Structure validation failed with $violations violation(s)" >&2
    exit 1
fi

echo "Structure validation passed"
exit 0
```

**Step 2: Make executable**

```bash
chmod +x src/scripts/validate-structure.sh
```

**Step 3: Run shellcheck**

Run: `shellcheck src/scripts/validate-structure.sh`

Expected: No warnings

**Step 4: Commit**

```bash
git add src/scripts/validate-structure.sh
git commit -m "feat: add validate-structure.sh script"
```

---

### Task 4.2: Write validate-doc-sync.sh

**Files:**
- Create: `src/scripts/validate-doc-sync.sh`

**Step 1: Write the validation script**

```bash
#!/bin/sh
# validate-doc-sync.sh — Verify US-XX references match between stories and features
set -e

violations=0

# Extract US-XX IDs from user-stories.md
stories_file="docs/product/user-stories.md"
if [ ! -f "$stories_file" ]; then
    echo "VIOLATION: Missing $stories_file" >&2
    exit 1
fi

# Get all US-XX IDs defined in user-stories.md
story_ids=$(grep -oE 'US-[0-9]+' "$stories_file" | sort -u)

# Check each .feature file for US-XX references
for feature in docs/features/core/*.feature docs/features/platform/*.feature; do
    [ -f "$feature" ] || continue

    # Find US-XX references in feature file
    feature_refs=$(grep -oE 'US-[0-9]+' "$feature" 2>/dev/null || true)

    for ref in $feature_refs; do
        if ! echo "$story_ids" | grep -q "^${ref}$"; then
            line=$(grep -n "$ref" "$feature" | head -1 | cut -d: -f1)
            echo "VIOLATION: $ref referenced in $feature:$line but not defined in user-stories.md" >&2
            violations=$((violations + 1))
        fi
    done
done

if [ "$violations" -gt 0 ]; then
    echo "Doc sync validation failed with $violations violation(s)" >&2
    exit 1
fi

echo "Doc sync validation passed"
exit 0
```

**Step 2: Make executable**

```bash
chmod +x src/scripts/validate-doc-sync.sh
```

**Step 3: Run shellcheck**

Run: `shellcheck src/scripts/validate-doc-sync.sh`

Expected: No warnings

**Step 4: Commit**

```bash
git add src/scripts/validate-doc-sync.sh
git commit -m "feat: add validate-doc-sync.sh script"
```

---

### Task 4.3: Write validate-task-naming.sh

**Files:**
- Create: `src/scripts/validate-task-naming.sh`

**Step 1: Write the validation script**

```bash
#!/bin/sh
# validate-task-naming.sh — Verify task and script naming conventions
set -e

violations=0

# Check deno.json tasks use colon format
if [ -f "deno.json" ]; then
    # Extract task names (keys under "tasks")
    task_names=$(deno eval "
        const config = JSON.parse(Deno.readTextFileSync('deno.json'));
        if (config.tasks) {
            Object.keys(config.tasks).forEach(t => console.log(t));
        }
    " 2>/dev/null || true)

    for task in $task_names; do
        # Tasks should use colons, not underscores or hyphens as separators
        case "$task" in
            *_*)
                echo "VIOLATION: Task '$task' uses underscore; use colon format (e.g., test:unit)" >&2
                violations=$((violations + 1))
                ;;
        esac
    done
fi

# Check scripts directory naming
if [ -d "scripts" ]; then
    for script in scripts/*; do
        [ -f "$script" ] || continue
        basename=$(basename "$script")

        # Should be lower-kebab-case
        if echo "$basename" | grep -qE '[A-Z]'; then
            echo "VIOLATION: Script '$basename' contains uppercase; use lower-kebab-case" >&2
            violations=$((violations + 1))
        fi

        # Task scripts should use -- not :
        if echo "$basename" | grep -qE 'task:[^-]'; then
            echo "VIOLATION: Script '$basename' uses colon; use task--name.ts format" >&2
            violations=$((violations + 1))
        fi
    done
fi

if [ "$violations" -gt 0 ]; then
    echo "Task naming validation failed with $violations violation(s)" >&2
    exit 1
fi

echo "Task naming validation passed"
exit 0
```

**Step 2: Make executable**

```bash
chmod +x src/scripts/validate-task-naming.sh
```

**Step 3: Run shellcheck**

Run: `shellcheck src/scripts/validate-task-naming.sh`

Expected: No warnings

**Step 4: Commit**

```bash
git add src/scripts/validate-task-naming.sh
git commit -m "feat: add validate-task-naming.sh script"
```

---

### Task 4.4: Write validate-test-layers.sh

**Files:**
- Create: `src/scripts/validate-test-layers.sh`

**Step 1: Write the validation script**

```bash
#!/bin/sh
# validate-test-layers.sh — Verify test files are in correct directories
set -e

violations=0

# Check that test directories exist
for dir in tests/unit tests/integration tests/acceptance; do
    if [ ! -d "$dir" ]; then
        echo "VIOLATION: Missing test directory: $dir" >&2
        violations=$((violations + 1))
    fi
done

# Check unit tests don't import acceptance-only modules
for test in tests/unit/*.ts tests/unit/**/*.ts 2>/dev/null; do
    [ -f "$test" ] || continue

    if grep -qE "from.*@cucumber|from.*world" "$test" 2>/dev/null; then
        echo "VIOLATION: Unit test $test imports acceptance-layer modules" >&2
        violations=$((violations + 1))
    fi
done

# Check acceptance tests have step definitions
if [ -d "tests/acceptance/steps" ]; then
    step_count=$(find tests/acceptance/steps -name "*-steps.ts" 2>/dev/null | wc -l)
    if [ "$step_count" -eq 0 ]; then
        echo "VIOLATION: No step definition files found in tests/acceptance/steps/" >&2
        violations=$((violations + 1))
    fi
fi

if [ "$violations" -gt 0 ]; then
    echo "Test layers validation failed with $violations violation(s)" >&2
    exit 1
fi

echo "Test layers validation passed"
exit 0
```

**Step 2: Make executable**

```bash
chmod +x src/scripts/validate-test-layers.sh
```

**Step 3: Run shellcheck**

Run: `shellcheck src/scripts/validate-test-layers.sh`

Expected: No warnings

**Step 4: Commit**

```bash
git add src/scripts/validate-test-layers.sh
git commit -m "feat: add validate-test-layers.sh script"
```

---

### Task 4.5: Write validate-feature-tags.sh

**Files:**
- Create: `src/scripts/validate-feature-tags.sh`

**Step 1: Write the validation script**

```bash
#!/bin/sh
# validate-feature-tags.sh — Verify @core/@platform tags are correct
set -e

violations=0

# Check core features have @core tag
for feature in docs/features/core/*.feature; do
    [ -f "$feature" ] || continue

    if ! grep -q '@core' "$feature"; then
        echo "VIOLATION: Core feature $feature missing @core tag" >&2
        violations=$((violations + 1))
    fi

    # Core features should NOT have platform tags
    if grep -qE '@(macos|linux|windows)' "$feature"; then
        line=$(grep -nE '@(macos|linux|windows)' "$feature" | head -1 | cut -d: -f1)
        echo "VIOLATION: Core feature $feature:$line has platform-specific tag" >&2
        violations=$((violations + 1))
    fi
done

# Check platform features have @platform tag and at least one OS tag
for feature in docs/features/platform/*.feature; do
    [ -f "$feature" ] || continue

    if ! grep -q '@platform' "$feature"; then
        echo "VIOLATION: Platform feature $feature missing @platform tag" >&2
        violations=$((violations + 1))
    fi

    # Each scenario should have at least one platform tag
    scenario_count=$(grep -c '^[[:space:]]*Scenario' "$feature" || echo 0)
    tagged_count=$(grep -cE '@(macos|linux|windows)' "$feature" || echo 0)

    if [ "$scenario_count" -gt 0 ] && [ "$tagged_count" -eq 0 ]; then
        echo "VIOLATION: Platform feature $feature has scenarios without @macos/@linux/@windows tags" >&2
        violations=$((violations + 1))
    fi
done

if [ "$violations" -gt 0 ]; then
    echo "Feature tags validation failed with $violations violation(s)" >&2
    exit 1
fi

echo "Feature tags validation passed"
exit 0
```

**Step 2: Make executable**

```bash
chmod +x src/scripts/validate-feature-tags.sh
```

**Step 3: Run shellcheck**

Run: `shellcheck src/scripts/validate-feature-tags.sh`

Expected: No warnings

**Step 4: Commit**

```bash
git add src/scripts/validate-feature-tags.sh
git commit -m "feat: add validate-feature-tags.sh script"
```

---

### Task 4.6: Write init.sh

**Files:**
- Create: `src/scripts/init.sh`

**Step 1: Write the initialization script**

This is the most complex script. It should:
- Accept `--name`, `--binary`, `--platforms`, `--installers`, `--bdd-framework` flags
- Fall back to interactive prompts
- Create directory structure
- Copy templates with sed substitution
- Generate `.deno-cli-builder.json`
- Print next steps

The script will be approximately 200-300 lines. Key sections:
- Argument parsing
- Interactive fallback
- Directory creation
- Template copying with substitution
- Config file generation
- Success message

**Step 2: Make executable**

```bash
chmod +x src/scripts/init.sh
```

**Step 3: Run shellcheck**

Run: `shellcheck src/scripts/init.sh`

Expected: No warnings (may need SC directives for intentional behaviors)

**Step 4: Commit**

```bash
git add src/scripts/init.sh
git commit -m "feat: add init.sh project scaffolding script"
```

---

## Phase 5: Write Bats Tests

### Task 5.1: Set Up Bats Test Infrastructure

**Files:**
- Create: `tests/test_helper.bash`
- Create: `tests/bats-assert/` (git submodule or copy)
- Create: `tests/bats-support/` (git submodule or copy)

**Step 1: Create test helper**

```bash
#!/usr/bin/env bash
# test_helper.bash — Common setup for bats tests

# Load bats libraries
load 'bats-support/load'
load 'bats-assert/load'

# Create temp directory for each test
setup() {
    TEST_TEMP_DIR="$(mktemp -d)"
    cd "$TEST_TEMP_DIR" || exit 1
}

# Clean up temp directory after each test
teardown() {
    cd /
    rm -rf "$TEST_TEMP_DIR"
}

# Path to scripts under test
SCRIPTS_DIR="${BATS_TEST_DIRNAME}/../src/scripts"
```

**Step 2: Add bats libraries as submodules**

```bash
git submodule add https://github.com/bats-core/bats-support.git tests/bats-support
git submodule add https://github.com/bats-core/bats-assert.git tests/bats-assert
```

**Step 3: Commit**

```bash
git add tests/test_helper.bash .gitmodules tests/bats-support tests/bats-assert
git commit -m "test: add bats test infrastructure"
```

---

### Task 5.2: Write validate-structure.sh Tests

**Files:**
- Create: `tests/validate-structure.bats`

**Step 1: Write tests**

```bash
#!/usr/bin/env bats

load 'test_helper'

@test "validate-structure.sh passes with complete structure" {
    # Create complete structure
    mkdir -p docs/product docs/features/core docs/features/platform
    mkdir -p tests/unit tests/integration tests/acceptance
    mkdir -p src scripts

    touch docs/product/vision.md
    touch docs/product/constitution.md
    touch docs/product/user-stories.md
    touch deno.json
    touch .deno-cli-builder.json
    touch README.md

    run "$SCRIPTS_DIR/validate-structure.sh"
    assert_success
    assert_output --partial "Structure validation passed"
}

@test "validate-structure.sh fails when docs/product missing" {
    mkdir -p docs/features/core docs/features/platform
    mkdir -p tests/unit tests/integration tests/acceptance
    mkdir -p src scripts
    touch deno.json .deno-cli-builder.json README.md

    run "$SCRIPTS_DIR/validate-structure.sh"
    assert_failure
    assert_output --partial "Missing required directory: docs/product"
}

@test "validate-structure.sh fails when vision.md missing" {
    # Create dirs but not vision.md
    mkdir -p docs/product docs/features/core docs/features/platform
    mkdir -p tests/unit tests/integration tests/acceptance
    mkdir -p src scripts

    touch docs/product/constitution.md
    touch docs/product/user-stories.md
    touch deno.json .deno-cli-builder.json README.md

    run "$SCRIPTS_DIR/validate-structure.sh"
    assert_failure
    assert_output --partial "Missing required file: docs/product/vision.md"
}

@test "validate-structure.sh reports multiple violations" {
    # Missing multiple things
    mkdir -p src
    touch deno.json

    run "$SCRIPTS_DIR/validate-structure.sh"
    assert_failure
    assert_output --partial "violation(s)"
}
```

**Step 2: Run tests**

Run: `bats tests/validate-structure.bats`

Expected: All tests pass

**Step 3: Commit**

```bash
git add tests/validate-structure.bats
git commit -m "test: add bats tests for validate-structure.sh"
```

---

### Task 5.3: Write validate-doc-sync.sh Tests

**Files:**
- Create: `tests/validate-doc-sync.bats`

**Step 1: Write tests**

```bash
#!/usr/bin/env bats

load 'test_helper'

@test "validate-doc-sync.sh passes when all refs match" {
    mkdir -p docs/product docs/features/core

    cat > docs/product/user-stories.md << 'EOF'
# User Stories

## US-01: First Story
As a user...

## US-02: Second Story
As a user...
EOF

    cat > docs/features/core/example.feature << 'EOF'
@core
Feature: Example
  # US-01: First Story
  Scenario: Do something
    Given something
EOF

    run "$SCRIPTS_DIR/validate-doc-sync.sh"
    assert_success
}

@test "validate-doc-sync.sh fails when feature refs undefined story" {
    mkdir -p docs/product docs/features/core

    cat > docs/product/user-stories.md << 'EOF'
## US-01: First Story
EOF

    cat > docs/features/core/example.feature << 'EOF'
@core
Feature: Example
  # US-99: Undefined Story
  Scenario: Do something
    Given something
EOF

    run "$SCRIPTS_DIR/validate-doc-sync.sh"
    assert_failure
    assert_output --partial "US-99 referenced in"
    assert_output --partial "but not defined in user-stories.md"
}

@test "validate-doc-sync.sh fails when user-stories.md missing" {
    run "$SCRIPTS_DIR/validate-doc-sync.sh"
    assert_failure
    assert_output --partial "Missing docs/product/user-stories.md"
}
```

**Step 2: Run tests**

Run: `bats tests/validate-doc-sync.bats`

Expected: All tests pass

**Step 3: Commit**

```bash
git add tests/validate-doc-sync.bats
git commit -m "test: add bats tests for validate-doc-sync.sh"
```

---

### Task 5.4: Write validate-task-naming.sh Tests

**Files:**
- Create: `tests/validate-task-naming.bats`

**Step 1: Write tests**

```bash
#!/usr/bin/env bats

load 'test_helper'

@test "validate-task-naming.sh passes with correct naming" {
    cat > deno.json << 'EOF'
{
  "tasks": {
    "test:unit": "deno test tests/unit/",
    "test:integration": "deno test tests/integration/",
    "build:macos:arm64": "deno run scripts/build.ts"
  }
}
EOF
    mkdir -p scripts
    touch scripts/build-target.ts
    touch scripts/task--test-acceptance.ts

    run "$SCRIPTS_DIR/validate-task-naming.sh"
    assert_success
}

@test "validate-task-naming.sh fails with underscore in task name" {
    cat > deno.json << 'EOF'
{
  "tasks": {
    "test_unit": "deno test"
  }
}
EOF

    run "$SCRIPTS_DIR/validate-task-naming.sh"
    assert_failure
    assert_output --partial "uses underscore"
}

@test "validate-task-naming.sh fails with uppercase in script name" {
    mkdir -p scripts
    touch scripts/BuildTarget.ts
    cat > deno.json << 'EOF'
{ "tasks": {} }
EOF

    run "$SCRIPTS_DIR/validate-task-naming.sh"
    assert_failure
    assert_output --partial "contains uppercase"
}
```

**Step 2: Run tests**

Run: `bats tests/validate-task-naming.bats`

Expected: All tests pass

**Step 3: Commit**

```bash
git add tests/validate-task-naming.bats
git commit -m "test: add bats tests for validate-task-naming.sh"
```

---

### Task 5.5: Write validate-test-layers.sh Tests

**Files:**
- Create: `tests/validate-test-layers.bats`

**Step 1: Write tests**

```bash
#!/usr/bin/env bats

load 'test_helper'

@test "validate-test-layers.sh passes with correct structure" {
    mkdir -p tests/unit tests/integration tests/acceptance/steps
    echo "// unit test" > tests/unit/example.ts
    echo "export {}" > tests/acceptance/steps/example-steps.ts

    run "$SCRIPTS_DIR/validate-test-layers.sh"
    assert_success
}

@test "validate-test-layers.sh fails when test directories missing" {
    run "$SCRIPTS_DIR/validate-test-layers.sh"
    assert_failure
    assert_output --partial "Missing test directory"
}

@test "validate-test-layers.sh fails when unit test imports cucumber" {
    mkdir -p tests/unit tests/integration tests/acceptance/steps
    echo "import { Given } from '@cucumber/cucumber';" > tests/unit/bad.ts
    touch tests/acceptance/steps/example-steps.ts

    run "$SCRIPTS_DIR/validate-test-layers.sh"
    assert_failure
    assert_output --partial "imports acceptance-layer modules"
}
```

**Step 2: Run tests**

Run: `bats tests/validate-test-layers.bats`

Expected: All tests pass

**Step 3: Commit**

```bash
git add tests/validate-test-layers.bats
git commit -m "test: add bats tests for validate-test-layers.sh"
```

---

### Task 5.6: Write validate-feature-tags.sh Tests

**Files:**
- Create: `tests/validate-feature-tags.bats`

**Step 1: Write tests**

```bash
#!/usr/bin/env bats

load 'test_helper'

@test "validate-feature-tags.sh passes with correct tags" {
    mkdir -p docs/features/core docs/features/platform

    cat > docs/features/core/example.feature << 'EOF'
@core
Feature: Core Example
  Scenario: Do core thing
    Given something
EOF

    cat > docs/features/platform/example.feature << 'EOF'
@platform
Feature: Platform Example
  @macos
  Scenario: Do mac thing
    Given something
EOF

    run "$SCRIPTS_DIR/validate-feature-tags.sh"
    assert_success
}

@test "validate-feature-tags.sh fails when core feature missing @core" {
    mkdir -p docs/features/core

    cat > docs/features/core/example.feature << 'EOF'
Feature: Missing Core Tag
  Scenario: Something
    Given something
EOF

    run "$SCRIPTS_DIR/validate-feature-tags.sh"
    assert_failure
    assert_output --partial "missing @core tag"
}

@test "validate-feature-tags.sh fails when core feature has platform tag" {
    mkdir -p docs/features/core

    cat > docs/features/core/example.feature << 'EOF'
@core @macos
Feature: Core with Platform
  Scenario: Something
    Given something
EOF

    run "$SCRIPTS_DIR/validate-feature-tags.sh"
    assert_failure
    assert_output --partial "has platform-specific tag"
}

@test "validate-feature-tags.sh fails when platform feature missing @platform" {
    mkdir -p docs/features/platform

    cat > docs/features/platform/example.feature << 'EOF'
@macos
Feature: Missing Platform Tag
  Scenario: Something
    Given something
EOF

    run "$SCRIPTS_DIR/validate-feature-tags.sh"
    assert_failure
    assert_output --partial "missing @platform tag"
}
```

**Step 2: Run tests**

Run: `bats tests/validate-feature-tags.bats`

Expected: All tests pass

**Step 3: Commit**

```bash
git add tests/validate-feature-tags.bats
git commit -m "test: add bats tests for validate-feature-tags.sh"
```

---

### Task 5.7: Write init.sh Tests

**Files:**
- Create: `tests/init.bats`

**Step 1: Write tests**

```bash
#!/usr/bin/env bats

load 'test_helper'

@test "init.sh creates basic structure with flags" {
    run "$SCRIPTS_DIR/init.sh" --name "test-tool" --binary "testtool"
    assert_success

    # Check directories created
    [ -d "docs/product" ]
    [ -d "docs/features/core" ]
    [ -d "docs/features/platform" ]
    [ -d "tests/unit" ]
    [ -d "tests/integration" ]
    [ -d "tests/acceptance" ]
    [ -d "src" ]
    [ -d "scripts" ]
}

@test "init.sh creates config file" {
    run "$SCRIPTS_DIR/init.sh" --name "my-cli" --binary "mycli"
    assert_success

    [ -f ".deno-cli-builder.json" ]

    # Verify config content
    run deno eval "
        const c = JSON.parse(Deno.readTextFileSync('.deno-cli-builder.json'));
        console.log(c.projectName);
    "
    assert_output "my-cli"
}

@test "init.sh creates deno.json with correct tasks" {
    run "$SCRIPTS_DIR/init.sh" --name "test-app" --binary "testapp"
    assert_success

    [ -f "deno.json" ]

    # Check task exists
    run deno eval "
        const c = JSON.parse(Deno.readTextFileSync('deno.json'));
        console.log('test:unit' in c.tasks ? 'yes' : 'no');
    "
    assert_output "yes"
}

@test "init.sh substitutes placeholders in templates" {
    run "$SCRIPTS_DIR/init.sh" --name "awesome-tool" --binary "awesome"
    assert_success

    # Check project name appears in files
    run grep -l "awesome-tool" docs/product/vision.md
    assert_success
}

@test "init.sh respects platform flags" {
    run "$SCRIPTS_DIR/init.sh" --name "mac-only" --binary "mactool" --platforms "macos"
    assert_success

    run deno eval "
        const c = JSON.parse(Deno.readTextFileSync('.deno-cli-builder.json'));
        console.log(c.platforms.macos, c.platforms.linux, c.platforms.windows);
    "
    assert_output "true false false"
}
```

**Step 2: Run tests**

Run: `bats tests/init.bats`

Expected: All tests pass

**Step 3: Commit**

```bash
git add tests/init.bats
git commit -m "test: add bats tests for init.sh"
```

---

## Phase 6: Final Integration

### Task 6.1: Run All Validators on Self

**Step 1: Verify shellcheck passes on all scripts**

Run: `shellcheck src/scripts/*.sh`

Expected: No warnings

**Step 2: Run all bats tests**

Run: `bats tests/*.bats`

Expected: All tests pass

**Step 3: Commit any fixes**

```bash
git add -A
git commit -m "fix: address shellcheck and test failures"
```

---

### Task 6.2: Create .gitignore

**Files:**
- Create: `.gitignore`

**Step 1: Write .gitignore**

```gitignore
# Test artifacts
tests/tmp/

# Editor
.idea/
.vscode/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db
```

**Step 2: Commit**

```bash
git add .gitignore
git commit -m "chore: add .gitignore"
```

---

### Task 6.3: Final README Update

**Files:**
- Modify: `README.md`

**Step 1: Update README with complete documentation**

Add sections for:
- All validation scripts with examples
- Template listing
- Phase module descriptions
- Contributing guidelines

**Step 2: Commit**

```bash
git add README.md
git commit -m "docs: complete README documentation"
```

---

### Task 6.4: Create v0.1.0 Tag

**Step 1: Create annotated tag**

```bash
git tag -a v0.1.0 -m "Initial release of Deno CLI Tool Builder skill"
```

**Step 2: Verify tag**

Run: `git tag -l`

Expected: `v0.1.0`

---

## Verification Checklist

After completing all tasks, verify:

- [ ] `src/SKILL.md` exists and has correct metadata
- [ ] All four phase modules exist in `src/phases/`
- [ ] All templates exist in `src/templates/` subdirectories
- [ ] All validation scripts exist and are executable
- [ ] `init.sh` exists and creates complete project structure
- [ ] All bats tests pass
- [ ] shellcheck passes on all shell scripts
- [ ] README.md documents full usage
- [ ] LICENSE file exists
- [ ] `docs/product/vision.md` and `docs/product/constitution.md` exist for this project

---

**Estimated Tasks:** 30+
**Key Dependencies:** Phase 1 (fetch) must complete before Phase 2 (write modules) and Phase 3 (write templates)
