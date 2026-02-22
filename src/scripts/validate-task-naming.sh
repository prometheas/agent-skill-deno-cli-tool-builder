#!/bin/sh
# validate-task-naming.sh — Verify task and script naming conventions
set -e

violations=0

deno_json="deno.json"

# Check if deno.json exists
if [ ! -f "$deno_json" ]; then
    echo "Missing deno.json file" >&2
    exit 1
fi

# Check deno.json tasks use colon format (not underscores)
# Extract task names from deno.json
task_names=$(grep -E '^\s+"[^"]+":' "$deno_json" 2>/dev/null | sed -n '/"tasks"/,/^[[:space:]]*}/p' | grep -E '^\s+"[^"]+":' | sed 's/^[[:space:]]*"\([^"]*\)".*/\1/' || true)

for task in $task_names; do
    # Skip if task name is "tasks" itself
    if [ "$task" = "tasks" ]; then
        continue
    fi
    # Check for underscores in task names
    if echo "$task" | grep -qE '_'; then
        echo "deno.json: task '$task' uses underscore, should use colon format" >&2
        violations=$((violations + 1))
    fi
done

# Check scripts are lower-kebab-case (no uppercase)
script_files=$(find scripts src/scripts -type f \( -name "*.sh" -o -name "*.ts" \) 2>/dev/null || true)

for script in $script_files; do
    basename_script=$(basename "$script")
    # Check for uppercase letters
    if echo "$basename_script" | grep -qE '[A-Z]'; then
        echo "$script: script name contains uppercase, must be lower-kebab-case" >&2
        violations=$((violations + 1))
    fi
done

# Check task scripts use -- not : (task--name.ts format)
task_scripts=$(find scripts src/scripts -type f -name "task*.ts" 2>/dev/null || true)

for script in $task_scripts; do
    basename_script=$(basename "$script")
    # Check if it starts with "task" but doesn't use -- separator
    if echo "$basename_script" | grep -qE '^task[^-]' || echo "$basename_script" | grep -qE '^task-[^-]'; then
        # It starts with task but doesn't have --
        if ! echo "$basename_script" | grep -qE '^task--'; then
            echo "$script: task script must use -- separator (task--name.ts format)" >&2
            violations=$((violations + 1))
        fi
    fi
    # Check for colon in filename (not allowed in most filesystems anyway, but check)
    if echo "$basename_script" | grep -qE ':'; then
        echo "$script: task script uses colon, must use -- separator" >&2
        violations=$((violations + 1))
    fi
done

if [ "$violations" -gt 0 ]; then
    echo "Validation failed with $violations violation(s)" >&2
    exit 1
fi

echo "Validation passed"
exit 0
