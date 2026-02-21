#!/usr/bin/env bats

load 'test_helper'

# =============================================================================
# validate-feature-tags.sh tests
# =============================================================================

@test "validate-feature-tags passes with correct tags" {
    # Setup: create properly tagged features
    mkdir -p docs/features/core
    mkdir -p docs/features/platform

    cat > docs/features/core/help.feature << 'EOF'
@core
Feature: Help Command
  As a user
  I want to see help information
  So that I know how to use the CLI

  Scenario: Show help
    When I run the CLI with --help
    Then I should see usage information
EOF

    cat > docs/features/platform/macos-installer.feature << 'EOF'
@platform
Feature: macOS Installer
  As a macOS user
  I want a native installer
  So that I can easily install the tool

  @macos
  Scenario: Install via PKG
    Given I have the PKG installer
    When I run the installer
    Then the tool is installed
EOF

    run "$SCRIPTS_DIR/validate-feature-tags.sh"
    assert_success
    assert_output --partial "Validation passed"
}

@test "validate-feature-tags fails when core feature missing @core tag" {
    # Setup: create core feature without @core tag
    mkdir -p docs/features/core

    cat > docs/features/core/help.feature << 'EOF'
Feature: Help Command
  As a user
  I want to see help information

  Scenario: Show help
    When I run the CLI with --help
    Then I should see usage information
EOF

    run "$SCRIPTS_DIR/validate-feature-tags.sh"
    assert_failure
    assert_output --partial "core feature missing @core tag"
}

@test "validate-feature-tags fails when core feature has @macos platform tag" {
    # Setup: create core feature with platform tag
    mkdir -p docs/features/core

    cat > docs/features/core/help.feature << 'EOF'
@core
@macos
Feature: Help Command
  As a user
  I want to see help information

  Scenario: Show help
    When I run the CLI with --help
    Then I should see usage information
EOF

    run "$SCRIPTS_DIR/validate-feature-tags.sh"
    assert_failure
    assert_output --partial "core feature must not have platform tags"
}

@test "validate-feature-tags fails when core feature has @linux platform tag" {
    # Setup: create core feature with linux tag
    mkdir -p docs/features/core

    cat > docs/features/core/help.feature << 'EOF'
@core
@linux
Feature: Help Command
  As a user
  I want to see help information

  Scenario: Show help
    When I run the CLI with --help
    Then I should see usage information
EOF

    run "$SCRIPTS_DIR/validate-feature-tags.sh"
    assert_failure
    assert_output --partial "core feature must not have platform tags"
}

@test "validate-feature-tags fails when core feature has @windows platform tag" {
    # Setup: create core feature with windows tag
    mkdir -p docs/features/core

    cat > docs/features/core/help.feature << 'EOF'
@core
@windows
Feature: Help Command
  As a user
  I want to see help information

  Scenario: Show help
    When I run the CLI with --help
    Then I should see usage information
EOF

    run "$SCRIPTS_DIR/validate-feature-tags.sh"
    assert_failure
    assert_output --partial "core feature must not have platform tags"
}

@test "validate-feature-tags fails when core feature has @platform tag" {
    # Setup: create core feature with @platform tag
    mkdir -p docs/features/core

    cat > docs/features/core/help.feature << 'EOF'
@core
@platform
Feature: Help Command
  As a user
  I want to see help information

  Scenario: Show help
    When I run the CLI with --help
    Then I should see usage information
EOF

    run "$SCRIPTS_DIR/validate-feature-tags.sh"
    assert_failure
    assert_output --partial "core feature must not have @platform tag"
}

@test "validate-feature-tags fails when platform feature missing @platform tag" {
    # Setup: create platform feature without @platform tag
    mkdir -p docs/features/platform

    cat > docs/features/platform/macos-installer.feature << 'EOF'
@macos
Feature: macOS Installer
  As a macOS user
  I want a native installer

  Scenario: Install via PKG
    Given I have the PKG installer
    When I run the installer
    Then the tool is installed
EOF

    run "$SCRIPTS_DIR/validate-feature-tags.sh"
    assert_failure
    assert_output --partial "platform feature missing @platform tag"
}

@test "validate-feature-tags passes with multiple valid core features" {
    # Setup: create multiple properly tagged core features
    mkdir -p docs/features/core

    cat > docs/features/core/help.feature << 'EOF'
@core
Feature: Help Command
  Scenario: Show help
    When I run the CLI with --help
    Then I should see usage information
EOF

    cat > docs/features/core/version.feature << 'EOF'
@core
Feature: Version Command
  Scenario: Show version
    When I run the CLI with --version
    Then I should see version information
EOF

    run "$SCRIPTS_DIR/validate-feature-tags.sh"
    assert_success
    assert_output --partial "Validation passed"
}

@test "validate-feature-tags passes with multiple valid platform features" {
    # Setup: create multiple properly tagged platform features
    mkdir -p docs/features/platform

    cat > docs/features/platform/macos-installer.feature << 'EOF'
@platform
Feature: macOS Installer
  @macos
  Scenario: Install via PKG
    Given I have the PKG installer
    When I run the installer
    Then the tool is installed
EOF

    cat > docs/features/platform/linux-installer.feature << 'EOF'
@platform
Feature: Linux Installer
  @linux
  Scenario: Install via shell script
    Given I have the shell installer
    When I run the installer
    Then the tool is installed
EOF

    run "$SCRIPTS_DIR/validate-feature-tags.sh"
    assert_success
    assert_output --partial "Validation passed"
}

@test "validate-feature-tags passes when no feature directories exist" {
    # Setup: no feature directories (nothing to validate)

    run "$SCRIPTS_DIR/validate-feature-tags.sh"
    assert_success
    assert_output --partial "Validation passed"
}
