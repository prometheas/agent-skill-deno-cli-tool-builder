#!/bin/sh
# validate-doc-sync.sh — Verify US-XX references match between stories and features
set -e

violations=0

user_stories_file="docs/product/user-stories.md"

# Check if user-stories.md exists
if [ ! -f "$user_stories_file" ]; then
    echo "Missing user-stories.md file" >&2
    exit 1
fi

# Extract US-XX IDs from user-stories.md
story_ids=$(grep -oE 'US-[0-9]+' "$user_stories_file" 2>/dev/null | sort -u)

# Find all .feature files
feature_files=$(find docs/features -name "*.feature" 2>/dev/null || true)

if [ -z "$feature_files" ]; then
    echo "No .feature files found"
    echo "Validation passed"
    exit 0
fi

# Check each feature file for US-XX references
for feature_file in $feature_files; do
    # Extract US-XX references from this feature file with line numbers
    grep -nE 'US-[0-9]+' "$feature_file" 2>/dev/null | while IFS=: read -r line_num line_content; do
        # Extract all US-XX IDs from this line
        refs=$(echo "$line_content" | grep -oE 'US-[0-9]+' || true)
        for ref in $refs; do
            # Check if this reference exists in user-stories.md
            if ! echo "$story_ids" | grep -qx "$ref"; then
                echo "$feature_file:$line_num: undefined story reference: $ref" >&2
                violations=$((violations + 1))
            fi
        done
    done || true
done

# Re-count violations since subshell doesn't propagate
violations=0
for feature_file in $feature_files; do
    refs_in_file=$(grep -oE 'US-[0-9]+' "$feature_file" 2>/dev/null || true)
    for ref in $refs_in_file; do
        if ! echo "$story_ids" | grep -qx "$ref"; then
            violations=$((violations + 1))
        fi
    done
done

if [ "$violations" -gt 0 ]; then
    # Re-print violations for stderr
    for feature_file in $feature_files; do
        grep -nE 'US-[0-9]+' "$feature_file" 2>/dev/null | while IFS=: read -r line_num line_content; do
            refs=$(echo "$line_content" | grep -oE 'US-[0-9]+' || true)
            for ref in $refs; do
                if ! echo "$story_ids" | grep -qx "$ref"; then
                    echo "$feature_file:$line_num: undefined story reference: $ref" >&2
                fi
            done
        done || true
    done
    echo "Validation failed with $violations violation(s)" >&2
    exit 1
fi

echo "Validation passed"
exit 0
