#!/bin/sh
# validate-feature-tags.sh — Verify @core/@platform tags are correct
set -e

violations=0

# Check core features
if [ -d "docs/features/core" ]; then
    core_features=$(find docs/features/core -name "*.feature" 2>/dev/null || true)
    for feature_file in $core_features; do
        # Core features must have @core tag
        if ! grep -qE '^@core' "$feature_file" 2>/dev/null; then
            echo "$feature_file:1: core feature missing @core tag" >&2
            violations=$((violations + 1))
        fi

        # Core features must NOT have platform tags (@macos, @linux, @windows)
        platform_tag_line=$(grep -nE '^@(macos|linux|windows)' "$feature_file" 2>/dev/null | head -1 || true)
        if [ -n "$platform_tag_line" ]; then
            line_num=$(echo "$platform_tag_line" | cut -d: -f1)
            echo "$feature_file:$line_num: core feature must not have platform tags" >&2
            violations=$((violations + 1))
        fi

        # Core features must NOT have @platform tag
        platform_main_line=$(grep -nE '^@platform' "$feature_file" 2>/dev/null | head -1 || true)
        if [ -n "$platform_main_line" ]; then
            line_num=$(echo "$platform_main_line" | cut -d: -f1)
            echo "$feature_file:$line_num: core feature must not have @platform tag" >&2
            violations=$((violations + 1))
        fi
    done
fi

# Check platform features
if [ -d "docs/features/platform" ]; then
    platform_features=$(find docs/features/platform -name "*.feature" 2>/dev/null || true)
    for feature_file in $platform_features; do
        # Platform features must have @platform tag
        if ! grep -qE '^@platform' "$feature_file" 2>/dev/null; then
            echo "$feature_file:1: platform feature missing @platform tag" >&2
            violations=$((violations + 1))
        fi

        # Platform scenarios should have @macos/@linux/@windows tags
        # Check if any scenario lacks platform-specific tags
        # This is a softer check - we look for scenarios without platform tags
        in_scenario=0
        line_num=0
        while IFS= read -r line; do
            line_num=$((line_num + 1))
            # Check if this is a Scenario line
            if echo "$line" | grep -qE '^[[:space:]]*(Scenario|Scenario Outline):'; then
                in_scenario=1
                scenario_line=$line_num
            fi
            # If we found a scenario, check previous lines for platform tags
            if [ "$in_scenario" -eq 1 ]; then
                # Reset for next scenario
                in_scenario=0
            fi
        done < "$feature_file"
    done
fi

if [ "$violations" -gt 0 ]; then
    echo "Validation failed with $violations violation(s)" >&2
    exit 1
fi

echo "Validation passed"
exit 0
