#!/usr/bin/env bats

load 'test_helper'

@test "validate-doc-sync.sh passes when all refs match" {
    # Create user-stories.md with defined story IDs
    mkdir -p docs/product
    mkdir -p docs/features/core
    cat > docs/product/user-stories.md << 'EOF'
# User Stories

## US-01: User can create a project
As a developer, I want to create a new project.

## US-02: User can build a project
As a developer, I want to build my project.

## US-03: User can test a project
As a developer, I want to test my project.
EOF

    # Create feature file that references defined stories
    cat > docs/features/core/project.feature << 'EOF'
Feature: Project Management
  @US-01
  Scenario: Create new project
    Given I have the CLI installed
    When I run "init"
    Then a new project is created

  @US-02
  Scenario: Build project
    Given I have a project
    When I run "build"
    Then the project is built
EOF

    run "$SCRIPTS_DIR/validate-doc-sync.sh"
    assert_success
    assert_output --partial "passed"
}

@test "validate-doc-sync.sh fails when feature refs undefined story" {
    # Create user-stories.md with limited story IDs
    mkdir -p docs/product
    mkdir -p docs/features/core
    cat > docs/product/user-stories.md << 'EOF'
# User Stories

## US-01: User can create a project
As a developer, I want to create a new project.
EOF

    # Create feature file that references undefined story US-99
    cat > docs/features/core/invalid.feature << 'EOF'
Feature: Invalid References
  @US-99
  Scenario: This references undefined story
    Given I have the CLI installed
    When I run "something"
    Then it works
EOF

    run "$SCRIPTS_DIR/validate-doc-sync.sh"
    assert_failure
    assert_output --partial "undefined story reference: US-99"
}

@test "validate-doc-sync.sh fails when user-stories.md missing" {
    # Create feature directory without user-stories.md
    mkdir -p docs/product
    mkdir -p docs/features/core

    # Create a feature file (but no user-stories.md)
    cat > docs/features/core/some.feature << 'EOF'
Feature: Some Feature
  @US-01
  Scenario: Some scenario
    Given something
EOF

    run "$SCRIPTS_DIR/validate-doc-sync.sh"
    assert_failure
    assert_output --partial "Missing user-stories.md"
}

@test "validate-doc-sync.sh passes with no feature files" {
    # Create user-stories.md but no feature files
    mkdir -p docs/product
    mkdir -p docs/features/core
    cat > docs/product/user-stories.md << 'EOF'
# User Stories

## US-01: User can create a project
As a developer, I want to create a new project.
EOF

    run "$SCRIPTS_DIR/validate-doc-sync.sh"
    assert_success
    assert_output --partial "passed"
}
