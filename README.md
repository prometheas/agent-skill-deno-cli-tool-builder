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

### Init Options

| Flag | Description | Default |
|------|-------------|---------|
| `--name` | Project name (kebab-case) | Required |
| `--binary` | Binary name | Required |
| `--platforms` | Target platforms (comma-separated) | `macos,linux,windows` |
| `--installers` | Installer types | `shell,powershell` |
| `--bdd-framework` | BDD framework | `cucumber` |

## Phase Detection

The skill automatically detects which phase you're in:

| You are...                                          | Loaded phase                |
|-----------------------------------------------------|-----------------------------|
| Defining what the tool does, its principles, stories | `phases/governance.md`      |
| Writing or updating .feature files                   | `phases/spec-driven-development.md` |
| Implementing features, fixing bugs, refactoring      | `phases/three-layer-tdd.md` |
| Compiling binaries, packaging, creating releases     | `phases/build-and-release.md` |

## Validation

Run validators to check project health:

```bash
./src/scripts/validate-structure.sh      # Required dirs/files exist
./src/scripts/validate-doc-sync.sh       # US-XX refs match stories <-> features
./src/scripts/validate-task-naming.sh    # Task naming conventions
./src/scripts/validate-test-layers.sh    # Test files in correct directories
./src/scripts/validate-feature-tags.sh   # @core/@platform tags
```

## Project Structure

```
src/
├── SKILL.md                 # Main skill entry point
├── phases/                  # Phase-specific guidance
│   ├── governance.md
│   ├── spec-driven-development.md
│   ├── three-layer-tdd.md
│   └── build-and-release.md
├── templates/               # Project scaffolding templates
│   ├── governance/
│   ├── project/
│   ├── development/
│   ├── features/
│   ├── tests/
│   ├── scripts/
│   ├── ci/
│   └── installers/
├── references/              # Real-world examples
└── scripts/                 # Validation and init scripts
tests/                       # Bats test suite
```

## Development

This project uses Nix flakes for reproducible development:

```bash
# Enter development shell (requires Nix with flakes)
nix develop

# Or with direnv
direnv allow
```

### Running Tests

```bash
# Run all bats tests
bats tests/*.bats

# Lint shell scripts
shellcheck src/scripts/*.sh
```

### Test Coverage

- 48 bats tests covering all validation scripts and init.sh
- Tests use bats-support and bats-assert (git submodules)

## Origin

This methodology was extracted from [zen-browser-profile-snapshots](https://github.com/prometheas/zen-browser-profile-snapshots), a Deno CLI tool for managing Zen Browser profile backups.

## License

MIT
