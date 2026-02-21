#!/usr/bin/env bats

load 'test_helper'

# =============================================================================
# init.sh tests
# =============================================================================

@test "init.sh creates basic directory structure with flags" {
    run "$SCRIPTS_DIR/init.sh" --name test-cli --binary testcli
    assert_success

    # Verify directory structure
    [ -d "docs/product" ]
    [ -d "docs/features/core" ]
    [ -d "docs/features/platform" ]
    [ -d "docs/development" ]
    [ -d "tests/unit" ]
    [ -d "tests/integration" ]
    [ -d "tests/acceptance/steps" ]
    [ -d "tests/acceptance/support" ]
    [ -d "src" ]
    [ -d "src/generated" ]
    [ -d "scripts" ]
    [ -d ".github/workflows" ]
}

@test "init.sh creates config file with correct content" {
    run "$SCRIPTS_DIR/init.sh" --name my-app --binary myapp
    assert_success

    # Verify config file exists
    [ -f ".deno-cli-builder.json" ]

    # Verify config content
    run cat ".deno-cli-builder.json"
    assert_output --partial '"projectName": "my-app"'
    assert_output --partial '"binaryName": "myapp"'
}

@test "init.sh creates deno.json with correct tasks" {
    # Verify templates directory exists
    [ -d "$TEMPLATES_DIR" ]
    [ -f "$TEMPLATES_DIR/project/deno.json.tmpl" ]

    run "$SCRIPTS_DIR/init.sh" --name demo-tool --binary demo
    assert_success

    # Verify deno.json exists
    [ -f "deno.json" ]

    # Verify deno.json content has expected tasks
    run cat "deno.json"
    assert_output --partial '"name": "demo-tool"'
    assert_output --partial '"lint":'
    assert_output --partial '"test:unit":'
    assert_output --partial '"build:macos:arm64":'
}

@test "init.sh substitutes placeholders in templates" {
    run "$SCRIPTS_DIR/init.sh" --name placeholder-test --binary ptest
    assert_success

    # Verify deno.json has substituted PROJECT_NAME
    [ -f "deno.json" ]
    run cat "deno.json"
    assert_output --partial '"name": "placeholder-test"'

    # Verify BINARY_NAME is substituted in build tasks
    assert_output --partial 'ptest-aarch64-apple-darwin'
    assert_output --partial 'ptest-x86_64-apple-darwin'
}

@test "init.sh respects --platforms flag for macOS only" {
    run "$SCRIPTS_DIR/init.sh" --name platform-test --binary plattest --platforms macos
    assert_success

    # Verify config has correct platform settings
    [ -f ".deno-cli-builder.json" ]
    run cat ".deno-cli-builder.json"
    assert_output --partial '"macos": true'
    assert_output --partial '"linux": false'
    assert_output --partial '"windows": false'
}

@test "init.sh respects --platforms flag for multiple platforms" {
    run "$SCRIPTS_DIR/init.sh" --name multi-plat --binary mplat --platforms macos,linux
    assert_success

    # Verify config has correct platform settings
    [ -f ".deno-cli-builder.json" ]
    run cat ".deno-cli-builder.json"
    assert_output --partial '"macos": true'
    assert_output --partial '"linux": true'
    assert_output --partial '"windows": false'
}

@test "init.sh respects --installers flag" {
    run "$SCRIPTS_DIR/init.sh" --name inst-test --binary itest --installers pkg,shell,homebrew
    assert_success

    # Verify config has correct installer settings
    [ -f ".deno-cli-builder.json" ]
    run cat ".deno-cli-builder.json"
    assert_output --partial '"pkg": true'
    assert_output --partial '"dmg": false'
    assert_output --partial '"shell": true'
    assert_output --partial '"homebrew": true'
}

@test "init.sh creates main.ts entry point" {
    run "$SCRIPTS_DIR/init.sh" --name entry-test --binary etest
    assert_success

    # Verify main.ts exists
    [ -f "src/main.ts" ]

    # Verify content has binary name
    run cat "src/main.ts"
    assert_output --partial 'etest - A cross-platform CLI tool'
}

@test "init.sh creates acceptance test support files" {
    # Verify template exists
    [ -f "$TEMPLATES_DIR/tests/world.ts.tmpl" ]

    run "$SCRIPTS_DIR/init.sh" --name accept-test --binary atest
    assert_success

    # Verify world.ts exists
    [ -f "tests/acceptance/support/world.ts" ]

    # Verify step index exists
    [ -f "tests/acceptance/steps/index.ts" ]
}

@test "init.sh creates CI workflow files" {
    # Verify template exists
    [ -f "$TEMPLATES_DIR/ci/ci.yml.tmpl" ]

    run "$SCRIPTS_DIR/init.sh" --name ci-test --binary citest
    assert_success

    # Verify CI workflow exists
    [ -f ".github/workflows/ci.yml" ]
}

@test "init.sh creates governance documents" {
    # Verify templates exist
    [ -f "$TEMPLATES_DIR/governance/vision.md.tmpl" ]
    [ -f "$TEMPLATES_DIR/governance/constitution.md.tmpl" ]
    [ -f "$TEMPLATES_DIR/governance/user-stories.md.tmpl" ]

    run "$SCRIPTS_DIR/init.sh" --name gov-test --binary gtest
    assert_success

    # Verify governance docs exist
    [ -f "docs/product/vision.md" ]
    [ -f "docs/product/constitution.md" ]
    [ -f "docs/product/user-stories.md" ]
}

@test "init.sh validates project name is kebab-case" {
    run "$SCRIPTS_DIR/init.sh" --name InvalidName --binary test
    assert_failure
    assert_output --partial "Project name must be kebab-case"
}

@test "init.sh validates binary name has no spaces" {
    run "$SCRIPTS_DIR/init.sh" --name test-cli --binary "test binary"
    assert_failure
    assert_output --partial "Binary name cannot contain spaces"
}

@test "init.sh shows help with --help flag" {
    run "$SCRIPTS_DIR/init.sh" --help
    assert_success
    assert_output --partial "Usage:"
    assert_output --partial "--name"
    assert_output --partial "--binary"
    assert_output --partial "--platforms"
}

@test "init.sh respects --bdd-framework flag" {
    run "$SCRIPTS_DIR/init.sh" --name bdd-test --binary bddtest --bdd-framework "@behave/cucumber"
    assert_success

    # Verify config has correct BDD framework
    [ -f ".deno-cli-builder.json" ]
    run cat ".deno-cli-builder.json"
    assert_output --partial '"bddFramework": "@behave/cucumber"'
}

@test "init.sh creates development documentation" {
    # Verify templates exist
    [ -f "$TEMPLATES_DIR/development/OVERVIEW.md.tmpl" ]
    [ -f "$TEMPLATES_DIR/development/TESTING.md.tmpl" ]

    run "$SCRIPTS_DIR/init.sh" --name dev-test --binary devtest
    assert_success

    # Verify development docs exist
    [ -f "docs/development/OVERVIEW.md" ]
    [ -f "docs/development/TESTING.md" ]
}

@test "init.sh creates build scripts" {
    # Verify templates exist
    [ -f "$TEMPLATES_DIR/scripts/build-target.ts.tmpl" ]

    run "$SCRIPTS_DIR/init.sh" --name build-test --binary buildtest
    assert_success

    # Verify build scripts exist
    [ -f "scripts/build-target.ts" ]
}
