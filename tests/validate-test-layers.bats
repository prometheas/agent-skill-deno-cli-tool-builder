#!/usr/bin/env bats

load 'test_helper'

# =============================================================================
# validate-test-layers.sh tests
# =============================================================================

@test "validate-test-layers passes with correct test structure" {
    # Setup: create required test directories
    mkdir -p tests/unit
    mkdir -p tests/integration
    mkdir -p tests/acceptance

    run "$SCRIPTS_DIR/validate-test-layers.sh"
    assert_success
    assert_output --partial "Validation passed"
}

@test "validate-test-layers fails when tests/unit directory missing" {
    # Setup: create only some directories
    mkdir -p tests/integration
    mkdir -p tests/acceptance

    run "$SCRIPTS_DIR/validate-test-layers.sh"
    assert_failure
    assert_output --partial "Missing required test directory: tests/unit"
}

@test "validate-test-layers fails when tests/integration directory missing" {
    # Setup: create only some directories
    mkdir -p tests/unit
    mkdir -p tests/acceptance

    run "$SCRIPTS_DIR/validate-test-layers.sh"
    assert_failure
    assert_output --partial "Missing required test directory: tests/integration"
}

@test "validate-test-layers fails when tests/acceptance directory missing" {
    # Setup: create only some directories
    mkdir -p tests/unit
    mkdir -p tests/integration

    run "$SCRIPTS_DIR/validate-test-layers.sh"
    assert_failure
    assert_output --partial "Missing required test directory: tests/acceptance"
}

@test "validate-test-layers fails when unit test imports @cucumber" {
    # Setup: create test structure with violating unit test
    mkdir -p tests/unit
    mkdir -p tests/integration
    mkdir -p tests/acceptance

    cat > tests/unit/bad-test.ts << 'EOF'
import { Given, When, Then } from "@cucumber/cucumber";

// This should not be in a unit test
EOF

    run "$SCRIPTS_DIR/validate-test-layers.sh"
    assert_failure
    assert_output --partial "unit test imports @cucumber"
}

@test "validate-test-layers fails when unit test imports world module" {
    # Setup: create test structure with violating unit test
    mkdir -p tests/unit
    mkdir -p tests/integration
    mkdir -p tests/acceptance

    cat > tests/unit/bad-test.ts << 'EOF'
import { world } from "../acceptance/support/world.ts";

// This should not be in a unit test
EOF

    run "$SCRIPTS_DIR/validate-test-layers.sh"
    assert_failure
    assert_output --partial "unit test imports world"
}

@test "validate-test-layers passes when unit tests have proper imports" {
    # Setup: create test structure with valid unit test
    mkdir -p tests/unit
    mkdir -p tests/integration
    mkdir -p tests/acceptance

    cat > tests/unit/good-test.ts << 'EOF'
import { assertEquals } from "@std/assert";
import { someFunction } from "../../src/module.ts";

Deno.test("should work correctly", () => {
    assertEquals(someFunction(), "expected");
});
EOF

    run "$SCRIPTS_DIR/validate-test-layers.sh"
    assert_success
    assert_output --partial "Validation passed"
}

@test "validate-test-layers warns when acceptance has features but no step definitions" {
    # Setup: create acceptance with feature but no steps
    mkdir -p tests/unit
    mkdir -p tests/integration
    mkdir -p tests/acceptance

    cat > tests/acceptance/example.feature << 'EOF'
Feature: Example
  Scenario: Test
    Given something
EOF

    run "$SCRIPTS_DIR/validate-test-layers.sh"
    assert_failure
    assert_output --partial "has .feature files but no step definition files"
}

@test "validate-test-layers passes when acceptance has both features and step definitions" {
    # Setup: create acceptance with feature and steps
    mkdir -p tests/unit
    mkdir -p tests/integration
    mkdir -p tests/acceptance

    cat > tests/acceptance/example.feature << 'EOF'
Feature: Example
  Scenario: Test
    Given something
EOF

    cat > tests/acceptance/example-steps.ts << 'EOF'
import { Given } from "@cucumber/cucumber";

Given("something", () => {
    // step implementation
});
EOF

    run "$SCRIPTS_DIR/validate-test-layers.sh"
    assert_success
    assert_output --partial "Validation passed"
}
