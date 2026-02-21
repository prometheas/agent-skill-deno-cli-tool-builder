#!/bin/sh
# validate-structure.sh — Verify required directories and files exist
set -e

violations=0

# Required directories
required_dirs="docs/product docs/features/core docs/features/platform tests/unit tests/integration tests/acceptance src scripts"

# Required files
required_files="docs/product/vision.md docs/product/constitution.md docs/product/user-stories.md deno.json .deno-cli-builder.json README.md"

# Check required directories
for dir in $required_dirs; do
    if [ ! -d "$dir" ]; then
        echo "Missing required directory: $dir" >&2
        violations=$((violations + 1))
    fi
done

# Check required files
for file in $required_files; do
    if [ ! -f "$file" ]; then
        echo "Missing required file: $file" >&2
        violations=$((violations + 1))
    fi
done

if [ "$violations" -gt 0 ]; then
    echo "Validation failed with $violations violation(s)" >&2
    exit 1
fi

echo "Validation passed"
exit 0
