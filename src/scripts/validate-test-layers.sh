#!/bin/sh
# validate-test-layers.sh — Verify test files are in correct directories
set -e

violations=0

# Check test directories exist
for dir in tests/unit tests/integration tests/acceptance; do
    if [ ! -d "$dir" ]; then
        echo "Missing required test directory: $dir" >&2
        violations=$((violations + 1))
    fi
done

# Check unit tests do not import acceptance-layer modules
if [ -d "tests/unit" ]; then
    unit_tests=$(find tests/unit -type f -name "*.ts" 2>/dev/null || true)
    for test_file in $unit_tests; do
        # Check for @cucumber imports
        if grep -nE "from ['\"]@cucumber" "$test_file" 2>/dev/null; then
            line_num=$(grep -nE "from ['\"]@cucumber" "$test_file" | head -1 | cut -d: -f1)
            echo "$test_file:$line_num: unit test imports @cucumber (acceptance-layer module)" >&2
            violations=$((violations + 1))
        fi
        # Check for world imports
        if grep -nE "from ['\"].*world" "$test_file" 2>/dev/null | grep -vE "//.*from"; then
            line_num=$(grep -nE "from ['\"].*world" "$test_file" | head -1 | cut -d: -f1)
            echo "$test_file:$line_num: unit test imports world (acceptance-layer module)" >&2
            violations=$((violations + 1))
        fi
    done
fi

# Check acceptance tests have step definition files
if [ -d "tests/acceptance" ]; then
    feature_files=$(find tests/acceptance -name "*.feature" 2>/dev/null || true)
    step_files=$(find tests/acceptance -name "*steps*.ts" -o -name "*step*.ts" 2>/dev/null || true)

    if [ -n "$feature_files" ] && [ -z "$step_files" ]; then
        echo "tests/acceptance: has .feature files but no step definition files" >&2
        violations=$((violations + 1))
    fi
fi

if [ "$violations" -gt 0 ]; then
    echo "Validation failed with $violations violation(s)" >&2
    exit 1
fi

echo "Validation passed"
exit 0
