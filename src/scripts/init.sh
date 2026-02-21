#!/bin/sh
# init.sh — Initialize a new Deno CLI project
#
# This script scaffolds a new Deno CLI project with the full structure required
# by the deno-cli-tool-builder methodology:
# - Product governance docs (vision, constitution, user stories)
# - Feature specifications (core and platform directories)
# - Three-layer test structure (unit, integration, acceptance)
# - Build scripts and CI workflows
#
# Usage:
#   init.sh --name <project-name> --binary <binary-name> [options]
#
# Options:
#   --name <name>           Project name (kebab-case)
#   --binary <name>         Binary name (no spaces)
#   --platforms <list>      Comma-separated platforms (default: macos,linux,windows)
#   --installers <list>     Comma-separated installers (default: pkg,dmg,shell)
#   --bdd-framework <name>  BDD framework (default: @cucumber/cucumber)
#
# If required options are missing, the script prompts interactively.

set -e

# ==============================================================================
# Configuration
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TEMPLATES_DIR="$SCRIPT_DIR/../templates"

# Default values
PROJECT_NAME=""
BINARY_NAME=""
PLATFORMS="macos,linux,windows"
INSTALLERS="pkg,dmg,shell"
BDD_FRAMEWORK="@cucumber/cucumber"

# ==============================================================================
# Argument Parsing
# ==============================================================================

while [ $# -gt 0 ]; do
    case "$1" in
        --name)
            PROJECT_NAME="$2"
            shift 2
            ;;
        --binary)
            BINARY_NAME="$2"
            shift 2
            ;;
        --platforms)
            PLATFORMS="$2"
            shift 2
            ;;
        --installers)
            INSTALLERS="$2"
            shift 2
            ;;
        --bdd-framework)
            BDD_FRAMEWORK="$2"
            shift 2
            ;;
        --help|-h)
            echo "Usage: $0 --name <project-name> --binary <binary-name> [options]"
            echo ""
            echo "Options:"
            echo "  --name <name>           Project name (kebab-case)"
            echo "  --binary <name>         Binary name (no spaces)"
            echo "  --platforms <list>      Comma-separated platforms (default: macos,linux,windows)"
            echo "  --installers <list>     Comma-separated installers (default: pkg,dmg,shell)"
            echo "  --bdd-framework <name>  BDD framework (default: @cucumber/cucumber)"
            echo ""
            echo "Examples:"
            echo "  $0 --name my-cli-tool --binary mytool"
            echo "  $0 --name backup-tool --binary backup --platforms macos,linux"
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            echo "Run '$0 --help' for usage information." >&2
            exit 1
            ;;
    esac
done

# ==============================================================================
# Interactive Prompts (fallback if arguments not provided)
# ==============================================================================

prompt_value() {
    prompt_text="$1"
    default_value="$2"
    if [ -n "$default_value" ]; then
        printf "%s [%s]: " "$prompt_text" "$default_value"
    else
        printf "%s: " "$prompt_text"
    fi
    read -r input
    if [ -z "$input" ]; then
        echo "$default_value"
    else
        echo "$input"
    fi
}

if [ -z "$PROJECT_NAME" ]; then
    PROJECT_NAME=$(prompt_value "Project name (kebab-case)" "")
    if [ -z "$PROJECT_NAME" ]; then
        echo "Error: Project name is required." >&2
        exit 1
    fi
fi

if [ -z "$BINARY_NAME" ]; then
    # Default binary name to project name without dashes
    default_binary=$(echo "$PROJECT_NAME" | tr -d '-')
    BINARY_NAME=$(prompt_value "Binary name" "$default_binary")
    if [ -z "$BINARY_NAME" ]; then
        BINARY_NAME="$default_binary"
    fi
fi

# ==============================================================================
# Validation
# ==============================================================================

# Validate project name is kebab-case
if ! echo "$PROJECT_NAME" | grep -qE '^[a-z][a-z0-9-]*[a-z0-9]$|^[a-z]$'; then
    echo "Error: Project name must be kebab-case (lowercase letters, numbers, and hyphens)." >&2
    exit 1
fi

# Validate binary name is not empty and has no spaces
if [ -z "$BINARY_NAME" ]; then
    echo "Error: Binary name is required." >&2
    exit 1
fi
if echo "$BINARY_NAME" | grep -q ' '; then
    echo "Error: Binary name cannot contain spaces." >&2
    exit 1
fi

# Validate templates directory exists
if [ ! -d "$TEMPLATES_DIR" ]; then
    echo "Error: Templates directory not found at $TEMPLATES_DIR" >&2
    exit 1
fi

# ==============================================================================
# Platform/Installer Parsing
# ==============================================================================

# Parse platforms into boolean flags
PLATFORM_MACOS="false"
PLATFORM_LINUX="false"
PLATFORM_WINDOWS="false"

IFS=','
for platform in $PLATFORMS; do
    case "$platform" in
        macos) PLATFORM_MACOS="true" ;;
        linux) PLATFORM_LINUX="true" ;;
        windows) PLATFORM_WINDOWS="true" ;;
        *) echo "Warning: Unknown platform '$platform' ignored." >&2 ;;
    esac
done
unset IFS

# Parse installers into boolean flags
INSTALLER_PKG="false"
INSTALLER_DMG="false"
INSTALLER_DEB="false"
INSTALLER_RPM="false"
INSTALLER_MSI="false"
INSTALLER_SHELL="false"
INSTALLER_NIX="false"
INSTALLER_HOMEBREW="false"

IFS=','
for installer in $INSTALLERS; do
    case "$installer" in
        pkg) INSTALLER_PKG="true" ;;
        dmg) INSTALLER_DMG="true" ;;
        deb) INSTALLER_DEB="true" ;;
        rpm) INSTALLER_RPM="true" ;;
        msi) INSTALLER_MSI="true" ;;
        shell) INSTALLER_SHELL="true" ;;
        nix) INSTALLER_NIX="true" ;;
        homebrew) INSTALLER_HOMEBREW="true" ;;
        *) echo "Warning: Unknown installer '$installer' ignored." >&2 ;;
    esac
done
unset IFS

# ==============================================================================
# Helper Functions
# ==============================================================================

# Get current date in YYYY-MM-DD format
get_date() {
    date +%Y-%m-%d
}

# Convert project name to PascalCase for class names
to_pascal_case() {
    echo "$1" | sed 's/-/ /g' | awk '{for(i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) substr($i,2)} 1' | tr -d ' '
}

# Substitute template variables in a file
# Usage: substitute_template <input_file> <output_file>
substitute_template() {
    input_file="$1"
    output_file="$2"
    current_date=$(get_date)
    pascal_name=$(to_pascal_case "$PROJECT_NAME")

    sed -e "s/{{PROJECT_NAME}}/$PROJECT_NAME/g" \
        -e "s/{{BINARY_NAME}}/$BINARY_NAME/g" \
        -e "s/{{DATE}}/$current_date/g" \
        -e "s/{{PASCAL_NAME}}/$pascal_name/g" \
        -e "s|{{ENTRYPOINT}}|src/main.ts|g" \
        -e "s|{{BDD_FRAMEWORK}}|$BDD_FRAMEWORK|g" \
        "$input_file" > "$output_file"
}

# Create directory if it doesn't exist
ensure_dir() {
    if [ ! -d "$1" ]; then
        mkdir -p "$1"
    fi
}

# ==============================================================================
# Create Directory Structure
# ==============================================================================

echo "Creating project structure for '$PROJECT_NAME'..."

# Documentation directories
ensure_dir "docs/product"
ensure_dir "docs/features/core"
ensure_dir "docs/features/platform"
ensure_dir "docs/development"

# Test directories
ensure_dir "tests/unit"
ensure_dir "tests/integration"
ensure_dir "tests/acceptance/steps"
ensure_dir "tests/acceptance/support"

# Source directories
ensure_dir "src"
ensure_dir "src/generated"

# Scripts directory
ensure_dir "scripts"

# CI/CD workflows
ensure_dir ".github/workflows"

# ==============================================================================
# Copy and Substitute Templates
# ==============================================================================

echo "Copying templates..."

# Project files
if [ -f "$TEMPLATES_DIR/project/deno.json.tmpl" ]; then
    substitute_template "$TEMPLATES_DIR/project/deno.json.tmpl" "deno.json"
fi

if [ -f "$TEMPLATES_DIR/project/AGENTS.md.tmpl" ]; then
    substitute_template "$TEMPLATES_DIR/project/AGENTS.md.tmpl" "AGENTS.md"
fi

if [ -f "$TEMPLATES_DIR/project/gitignore.tmpl" ]; then
    substitute_template "$TEMPLATES_DIR/project/gitignore.tmpl" ".gitignore"
fi

# Governance documents
if [ -f "$TEMPLATES_DIR/governance/vision.md.tmpl" ]; then
    substitute_template "$TEMPLATES_DIR/governance/vision.md.tmpl" "docs/product/vision.md"
fi

if [ -f "$TEMPLATES_DIR/governance/constitution.md.tmpl" ]; then
    substitute_template "$TEMPLATES_DIR/governance/constitution.md.tmpl" "docs/product/constitution.md"
fi

if [ -f "$TEMPLATES_DIR/governance/user-stories.md.tmpl" ]; then
    substitute_template "$TEMPLATES_DIR/governance/user-stories.md.tmpl" "docs/product/user-stories.md"
fi

# Development documentation
if [ -f "$TEMPLATES_DIR/development/OVERVIEW.md.tmpl" ]; then
    substitute_template "$TEMPLATES_DIR/development/OVERVIEW.md.tmpl" "docs/development/OVERVIEW.md"
fi

if [ -f "$TEMPLATES_DIR/development/TESTING.md.tmpl" ]; then
    substitute_template "$TEMPLATES_DIR/development/TESTING.md.tmpl" "docs/development/TESTING.md"
fi

# Test support files
if [ -f "$TEMPLATES_DIR/tests/world.ts.tmpl" ]; then
    substitute_template "$TEMPLATES_DIR/tests/world.ts.tmpl" "tests/acceptance/support/world.ts"
fi

# Scripts
if [ -f "$TEMPLATES_DIR/scripts/build-target.ts.tmpl" ]; then
    substitute_template "$TEMPLATES_DIR/scripts/build-target.ts.tmpl" "scripts/build-target.ts"
fi

if [ -f "$TEMPLATES_DIR/scripts/embedded-version.ts.tmpl" ]; then
    substitute_template "$TEMPLATES_DIR/scripts/embedded-version.ts.tmpl" "scripts/embedded-version.ts"
fi

if [ -f "$TEMPLATES_DIR/scripts/task--test-acceptance.ts.tmpl" ]; then
    substitute_template "$TEMPLATES_DIR/scripts/task--test-acceptance.ts.tmpl" "scripts/task--test-acceptance.ts"
fi

# CI workflows
if [ -f "$TEMPLATES_DIR/ci/ci.yml.tmpl" ]; then
    substitute_template "$TEMPLATES_DIR/ci/ci.yml.tmpl" ".github/workflows/ci.yml"
fi

# ==============================================================================
# Generate Configuration File
# ==============================================================================

echo "Generating .deno-cli-builder.json..."

cat > .deno-cli-builder.json << EOF
{
  "projectName": "$PROJECT_NAME",
  "binaryName": "$BINARY_NAME",
  "platforms": {
    "macos": $PLATFORM_MACOS,
    "linux": $PLATFORM_LINUX,
    "windows": $PLATFORM_WINDOWS
  },
  "installers": {
    "pkg": $INSTALLER_PKG,
    "dmg": $INSTALLER_DMG,
    "deb": $INSTALLER_DEB,
    "rpm": $INSTALLER_RPM,
    "msi": $INSTALLER_MSI,
    "shell": $INSTALLER_SHELL,
    "nix": $INSTALLER_NIX,
    "homebrew": $INSTALLER_HOMEBREW
  },
  "bddFramework": "$BDD_FRAMEWORK",
  "entrypoint": "src/main.ts"
}
EOF

# ==============================================================================
# Create Minimal Source Files
# ==============================================================================

echo "Creating minimal source files..."

# Create main entry point if it doesn't exist
if [ ! -f "src/main.ts" ]; then
    cat > src/main.ts << EOF
/**
 * $PROJECT_NAME — Main Entry Point
 *
 * This is the CLI entry point for the application.
 */

if (import.meta.main) {
  const args = Deno.args;

  if (args.length === 0 || args[0] === "--help" || args[0] === "-h") {
    console.log("$BINARY_NAME - A cross-platform CLI tool");
    console.log("");
    console.log("Usage:");
    console.log("  $BINARY_NAME [command] [options]");
    console.log("");
    console.log("Commands:");
    console.log("  --help, -h     Show this help message");
    console.log("  --version, -V  Show version information");
    Deno.exit(0);
  }

  if (args[0] === "--version" || args[0] === "-V") {
    // Import version from generated file when available
    console.log("$BINARY_NAME version dev");
    Deno.exit(0);
  }

  console.error(\`Unknown command: \${args[0]}\`);
  console.error("Run '$BINARY_NAME --help' for usage information.");
  Deno.exit(1);
}
EOF
fi

# Create step definitions index
if [ ! -f "tests/acceptance/steps/index.ts" ]; then
    cat > tests/acceptance/steps/index.ts << EOF
/**
 * Step Definitions Index
 *
 * Import all step definition files here to register them with Cucumber.
 * This file is imported by the test runner.
 */

// Import step definition files as they are created
// import "./core-steps.ts";
// import "./platform-steps.ts";

export {};
EOF
fi

# ==============================================================================
# Success Message
# ==============================================================================

echo ""
echo "=============================================================================="
echo "Project '$PROJECT_NAME' initialized successfully!"
echo "=============================================================================="
echo ""
echo "Directory structure created:"
echo "  docs/product/          - Governance documents (vision, constitution, user stories)"
echo "  docs/features/core/    - Core feature specifications"
echo "  docs/features/platform/- Platform-specific feature specifications"
echo "  docs/development/      - Development documentation"
echo "  tests/unit/            - Unit tests"
echo "  tests/integration/     - Integration tests"
echo "  tests/acceptance/      - Acceptance test support"
echo "  src/                   - Source code"
echo "  scripts/               - Build and task scripts"
echo "  .github/workflows/     - CI/CD workflows"
echo ""
echo "Configuration:"
echo "  Platforms: $PLATFORMS"
echo "  Installers: $INSTALLERS"
echo "  BDD Framework: $BDD_FRAMEWORK"
echo ""
echo "Next steps:"
echo "  1. cd into the project directory (if not already there)"
echo "  2. Review and customize docs/product/vision.md"
echo "  3. Define your principles in docs/product/constitution.md"
echo "  4. Write user stories in docs/product/user-stories.md"
echo "  5. Run: deno task test:unit"
echo "  6. Start developing!"
echo ""
echo "Useful commands:"
echo "  deno task lint         - Run linter"
echo "  deno task typecheck    - Run type checker"
echo "  deno task test:unit    - Run unit tests"
echo "  deno task test         - Run unit and integration tests"
echo ""
