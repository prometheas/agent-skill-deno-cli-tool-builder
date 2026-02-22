#!/usr/bin/env bats

load 'test_helper'

@test "validate-task-naming.sh passes with correct naming" {
    # Create deno.json with correctly named tasks (colon format)
    cat > deno.json << 'EOF'
{
  "tasks": {
    "build": "deno compile",
    "test:unit": "deno test tests/unit",
    "test:integration": "deno test tests/integration",
    "lint:check": "deno lint"
  }
}
EOF

    # Create scripts directory with correctly named scripts (lower-kebab-case)
    mkdir -p scripts
    touch scripts/validate-structure.sh
    touch scripts/validate-doc-sync.sh

    run "$SCRIPTS_DIR/validate-task-naming.sh"
    assert_success
    assert_output --partial "passed"
}

@test "validate-task-naming.sh fails with underscore in task name" {
    # Create deno.json with incorrectly named task (underscore instead of colon)
    cat > deno.json << 'EOF'
{
  "tasks": {
    "build": "deno compile",
    "test_unit": "deno test tests/unit",
    "test:integration": "deno test tests/integration"
  }
}
EOF

    # Create valid scripts
    mkdir -p scripts
    touch scripts/validate-structure.sh

    run "$SCRIPTS_DIR/validate-task-naming.sh"
    assert_failure
    assert_output --partial "test_unit"
    assert_output --partial "underscore"
}

@test "validate-task-naming.sh fails with uppercase in script name" {
    # Create valid deno.json
    cat > deno.json << 'EOF'
{
  "tasks": {
    "build": "deno compile"
  }
}
EOF

    # Create scripts directory with incorrectly named script (uppercase)
    mkdir -p scripts
    touch scripts/ValidateStructure.sh

    run "$SCRIPTS_DIR/validate-task-naming.sh"
    assert_failure
    assert_output --partial "ValidateStructure.sh"
    assert_output --partial "uppercase"
    assert_output --partial "lower-kebab-case"
}

@test "validate-task-naming.sh fails when deno.json missing" {
    # Don't create deno.json
    mkdir -p scripts
    touch scripts/valid-script.sh

    run "$SCRIPTS_DIR/validate-task-naming.sh"
    assert_failure
    assert_output --partial "Missing deno.json"
}
