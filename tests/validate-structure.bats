#!/usr/bin/env bats

load 'test_helper'

@test "validate-structure.sh passes with complete structure" {
    # Create all required directories
    mkdir -p docs/product
    mkdir -p docs/features/core
    mkdir -p docs/features/platform
    mkdir -p tests/unit
    mkdir -p tests/integration
    mkdir -p tests/acceptance
    mkdir -p src
    mkdir -p scripts

    # Create all required files
    touch docs/product/vision.md
    touch docs/product/constitution.md
    touch docs/product/user-stories.md
    touch deno.json
    touch .deno-cli-builder.json
    touch README.md

    run "$SCRIPTS_DIR/validate-structure.sh"
    assert_success
    assert_output --partial "passed"
}

@test "validate-structure.sh fails when docs/product missing" {
    # Create structure without docs/product
    mkdir -p docs/features/core
    mkdir -p docs/features/platform
    mkdir -p tests/unit
    mkdir -p tests/integration
    mkdir -p tests/acceptance
    mkdir -p src
    mkdir -p scripts

    # Create required files (except those in docs/product)
    touch deno.json
    touch .deno-cli-builder.json
    touch README.md

    run "$SCRIPTS_DIR/validate-structure.sh"
    assert_failure
    assert_output --partial "Missing required directory: docs/product"
}

@test "validate-structure.sh fails when vision.md missing" {
    # Create all required directories
    mkdir -p docs/product
    mkdir -p docs/features/core
    mkdir -p docs/features/platform
    mkdir -p tests/unit
    mkdir -p tests/integration
    mkdir -p tests/acceptance
    mkdir -p src
    mkdir -p scripts

    # Create required files except vision.md
    touch docs/product/constitution.md
    touch docs/product/user-stories.md
    touch deno.json
    touch .deno-cli-builder.json
    touch README.md

    run "$SCRIPTS_DIR/validate-structure.sh"
    assert_failure
    assert_output --partial "Missing required file: docs/product/vision.md"
}

@test "validate-structure.sh reports multiple violations" {
    # Create minimal structure with multiple missing items
    mkdir -p docs/features/core
    mkdir -p tests/unit
    mkdir -p src

    # Missing: docs/product, docs/features/platform, tests/integration,
    #          tests/acceptance, scripts
    # Missing: all required files

    run "$SCRIPTS_DIR/validate-structure.sh"
    assert_failure
    # Should report multiple violations
    assert_output --partial "Missing required directory: docs/product"
    assert_output --partial "Missing required directory: scripts"
    assert_output --partial "Missing required file: docs/product/vision.md"
    assert_output --partial "violation"
}
