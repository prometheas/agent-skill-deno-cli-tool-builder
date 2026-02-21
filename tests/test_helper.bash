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

# Path to templates
TEMPLATES_DIR="${BATS_TEST_DIRNAME}/../src/templates"
