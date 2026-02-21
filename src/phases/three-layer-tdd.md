# Three-Layer TDD Phase

Use this phase when implementing features, fixing bugs, or refactoring. Follow these rules to maintain test coverage and code quality.

---

## 1. Test Layers

### Unit Tests (`tests/unit/`)

**Purpose:** Test pure logic in isolation.

**Scope:**
- Formatting and parsing functions
- Mathematical calculations (retention logic, date math)
- Helper utilities
- Data transformations
- Version parsing and comparison

**Rules:**
- NO I/O operations (filesystem, network, database)
- NO side effects (state mutation outside function scope)
- NO external dependencies requiring mocks of real systems
- MUST execute in milliseconds
- MUST be deterministic (same input always produces same output)

**Example patterns:**
```typescript
// Pure function test
Deno.test("formatDate returns ISO string", () => {
  assertEquals(formatDate(new Date("2025-01-15")), "2025-01-15");
});

// Parsing test
Deno.test("parseConfig extracts profile path", () => {
  const config = parseConfig('[profile]\npath = "/home/user"');
  assertEquals(config.profile.path, "/home/user");
});
```

---

### Integration Tests (`tests/integration/`)

**Purpose:** Test CLI commands and component interactions in realistic conditions.

**Scope:**
- CLI command execution and output
- Configuration file loading and wiring
- Filesystem workflows (create, read, write, delete)
- Archive creation and extraction
- Platform adapter behavior

**Rules:**
- MUST use temporary sandbox directories (`Deno.makeTempDir()`)
- MUST clean up sandbox directories after test completion
- MUST test real filesystem operations, not mocks
- MUST verify actual command output (stdout, stderr, exit codes)
- MAY have longer timeouts for I/O-bound operations

**Example patterns:**
```typescript
Deno.test("backup daily creates archive in correct directory", async () => {
  const tempDir = await Deno.makeTempDir();
  try {
    // Setup fixture files
    await setupProfileFixtures(tempDir);

    // Run CLI command
    const result = await runCli(["backup", "daily"], { cwd: tempDir });

    // Verify behavior
    assertEquals(result.exitCode, 0);
    assertStringIncludes(result.stdout, "daily/");

    // Verify filesystem state
    const archives = await listDir(join(tempDir, "backups/daily"));
    assertEquals(archives.length, 1);
  } finally {
    await Deno.remove(tempDir, { recursive: true });
  }
});
```

---

### Acceptance Tests (`tests/acceptance/`)

**Purpose:** Verify user-story behavior matches Gherkin feature specifications.

**Scope:**
- Feature scenarios from `docs/features/**/*.feature`
- End-to-end user workflows
- Platform-specific behavior (tagged `@macos`, `@linux`, `@windows`)
- Error handling from user perspective

**Structure:**
```
tests/acceptance/
  steps/
    index.ts          # Barrel export for all step definitions
    backup-steps.ts   # Steps for backup feature
    restore-steps.ts  # Steps for restore feature
    ...
  support/
    world.ts          # Custom World class with per-scenario state
```

**Rules:**
- Step definitions MUST map to Gherkin steps in feature files
- Each scenario MUST start with fresh state via `World.initWorkspace()`
- Step definitions MUST use `this: YourWorld` type annotation
- Slow steps MUST declare explicit `{ timeout: N }` in milliseconds
- After hooks MUST clean up resources (processes, file handles)

---

## 2. Decision Guide: Which Layer?

| Scenario | Layer |
|----------|-------|
| Testing a pure function with no dependencies | Unit |
| Testing string formatting or parsing | Unit |
| Testing mathematical calculations | Unit |
| Testing CLI command end-to-end behavior | Integration |
| Testing config file loading and validation | Integration |
| Testing filesystem workflows | Integration |
| Testing archive creation/extraction | Integration |
| Testing a user story from the feature file | Acceptance |
| Testing cross-cutting user workflow | Acceptance |
| Testing platform-specific behavior | Acceptance |

**Quick decision tree:**
1. Does it involve I/O or side effects? -> NOT Unit
2. Is it a pure function or calculation? -> Unit
3. Does it test a CLI command in isolation? -> Integration
4. Does it match a Gherkin scenario? -> Acceptance
5. Does it test user-visible behavior from feature specs? -> Acceptance

---

## 3. TDD Iron Law

Follow this cycle for every change:

### Step 1: Write Failing Test First
- Identify the right layer for your test
- Write the smallest test that fails for the right reason
- Verify the test actually fails before proceeding

### Step 2: Minimal Fix
- Write the minimum code to make the test pass
- Do not add functionality beyond what the test requires
- Avoid premature optimization or abstraction

### Step 3: Refactor with All Green
- Only refactor when all tests pass
- Run the full test suite for the affected layer
- Commit after successful refactor

**Violating the Iron Law:**
- Writing implementation before tests -> rejected
- Writing tests that pass immediately -> indicates missing coverage
- Refactoring with failing tests -> introduces regressions

---

## 4. Run Order

Execute tests in pyramid order (fast to slow):

```bash
# Local development cycle
deno task test:unit          # Seconds
deno task test:integration   # Seconds to minutes
deno task test:acceptance    # Minutes
```

### Pre-PR Checklist

Run in this exact order before opening a pull request:

```bash
deno task lint               # Code style and formatting
deno task typecheck          # Type safety
deno task test:unit          # Fast feedback on logic
deno task test:integration   # Command behavior verification
deno task test:acceptance    # User story verification (platform scope)
```

### Platform-Specific Acceptance

Run platform-targeted acceptance tests before platform releases:

```bash
# macOS beta cut
deno task test:acceptance:platform:macos

# Linux beta cut
deno task test:acceptance:platform:linux

# Windows beta cut
deno task test:acceptance:platform:windows
```

---

## 5. Cucumber Setup

### Runtime Configuration

Acceptance tests use `@cucumber/cucumber` via npm specifier:

```typescript
// Import from npm specifier
import { Given, When, Then, After } from "npm:@cucumber/cucumber@12.6.0";
import { DataTable } from "npm:@cucumber/cucumber@12.6.0";
```

### Task Wrapper

Acceptance execution is wrapped by `scripts/task--test-acceptance.ts`:

```typescript
const baseArgs = [
  "run",
  "-A",
  "npm:@cucumber/cucumber@12.6.0",
  "--import",
  "tests/acceptance/support/world.ts",
  "--import",
  "tests/acceptance/steps/index.ts",
];
```

**Do NOT copy raw Cucumber commands.** Use the task wrapper.

### Step Definition Barrel

All step definitions MUST be exported through `tests/acceptance/steps/index.ts`:

```typescript
// tests/acceptance/steps/index.ts
export * from "./backup-steps.ts";
export * from "./restore-steps.ts";
export * from "./config-steps.ts";
// ... add new step files here
```

### World Class Pattern

Create a custom World class extending Cucumber's World:

```typescript
import { setWorldConstructor, World } from "npm:@cucumber/cucumber@12.6.0";

export class YourWorld extends World {
  // Per-scenario state
  cwd = "";
  env: Record<string, string | undefined> = {};
  stdout = "";
  stderr = "";
  exitCode = -1;

  // Feature-specific state
  profileDir = "";
  backupDir = "";

  async initWorkspace(): Promise<void> {
    this.cwd = await Deno.makeTempDir();
    this.env = { HOME: this.cwd };
    // Reset all state
  }

  resolvePath(path: string): string {
    return resolve(this.cwd, path);
  }
}

setWorldConstructor(YourWorld);
```

**Required World properties:**
- `cwd`: Current working directory for the scenario
- `env`: Environment variables for subprocess calls
- `stdout`: Captured standard output
- `stderr`: Captured standard error
- `exitCode`: Exit code from last command

---

## 6. Step Timeout

Slow steps MUST declare explicit timeouts:

```typescript
// Default step (no timeout needed for fast operations)
Given("a profile directory exists", async function (this: YourWorld) {
  await Deno.mkdir(this.profileDir, { recursive: true });
});

// Slow step with explicit timeout
When("a daily backup is created", { timeout: 15000 }, async function (this: YourWorld) {
  const result = await runCli(["backup", "daily"], {
    cwd: this.cwd,
    env: this.env,
  });
  this.stdout = result.stdout;
  this.stderr = result.stderr;
  this.exitCode = result.exitCode;
});
```

**Timeout guidelines:**
- Fast filesystem operations: no timeout (default)
- Archive operations: `{ timeout: 15000 }` (15 seconds)
- Network operations: `{ timeout: 30000 }` (30 seconds)
- Long-running processes: `{ timeout: 60000 }` (60 seconds)

---

## 7. Test Task Naming

Follow this convention for test task names in `deno.json`:

```json
{
  "tasks": {
    "test:unit": "deno test tests/unit/",
    "test:integration": "deno test tests/integration/",
    "test:acceptance": "deno run -A scripts/task--test-acceptance.ts all",
    "test:acceptance:platform": "deno run -A scripts/task--test-acceptance.ts platform",
    "test:acceptance:platform:macos": "deno run -A scripts/task--test-acceptance.ts platform-macos",
    "test:acceptance:platform:linux": "deno run -A scripts/task--test-acceptance.ts platform-linux",
    "test:acceptance:platform:windows": "deno run -A scripts/task--test-acceptance.ts platform-windows",
    "test:acceptance:m1": "deno run -A scripts/task--test-acceptance.ts m1"
  }
}
```

**Tag-based filtering:**

Platform-specific scenarios use Cucumber tags:

```gherkin
@macos
Scenario: Install on macOS
  ...

@linux
Scenario: Install on Linux
  ...
```

Task wrapper maps mode to tag filter:

```typescript
if (mode === "platform-macos") {
  return ["--tags", "@macos", "docs/features/platform/*.feature"];
}
```

---

## 8. After Hooks and Cleanup

Declare After hooks to clean up resources:

```typescript
After(async function (this: YourWorld) {
  // Clean up any spawned processes
  if (this.childProcess) {
    this.childProcess.kill();
    await this.childProcess.status.catch(() => undefined);
    this.childProcess = null;
  }

  // Release any file handles
  if (this.fileWriter) {
    this.fileWriter.releaseLock();
    this.fileWriter = null;
  }

  // Temp directories cleaned up automatically by OS
});
```

---

## 9. BDD Framework Escape Hatch

If you need to swap Cucumber for an alternative BDD runner:

### Step 1: Update Task Wrapper

Modify `scripts/task--test-acceptance.ts`:

```typescript
// Before: Cucumber
const baseArgs = [
  "run", "-A",
  "npm:@cucumber/cucumber@12.6.0",
  "--import", "tests/acceptance/support/world.ts",
  "--import", "tests/acceptance/steps/index.ts",
];

// After: Alternative runner (e.g., behave-like)
const baseArgs = [
  "run", "-A",
  "npm:alternative-bdd-runner",
  "--config", "tests/acceptance/config.ts",
];
```

### Step 2: Update deno.json Tasks

Ensure all `test:acceptance*` tasks point to the updated wrapper.

### Step 3: Migrate Step Definitions

Convert step definitions to the new runner's format:

```typescript
// Cucumber format
Given("a profile exists", async function (this: YourWorld) { ... });

// Alternative format (varies by runner)
step("a profile exists", async (ctx) => { ... });
```

### Step 4: Migrate World Class

Adapt the World pattern to the new runner's context mechanism.

### Step 5: Verify All Scenarios Pass

```bash
deno task test:acceptance
```

---

## 10. Adding New Test Files

### New Unit Test

1. Create file in `tests/unit/` following pattern `*_test.ts`
2. Import from `jsr:@std/assert`
3. Export nothing (Deno auto-discovers `Deno.test` calls)

### New Integration Test

1. Create file in `tests/integration/` following pattern `*_test.ts`
2. Use `Deno.makeTempDir()` for sandbox
3. Clean up in `finally` block

### New Step Definition File

1. Create file in `tests/acceptance/steps/`
2. Import Given/When/Then from Cucumber
3. Import and type-annotate with your World class
4. Export the file from `tests/acceptance/steps/index.ts`

---

## Summary Checklist

Before completing any implementation task:

- [ ] Wrote failing test at correct layer first
- [ ] Test fails for the expected reason
- [ ] Implemented minimal fix to pass
- [ ] All tests in affected layer pass
- [ ] Refactored with all green
- [ ] Ran `deno task lint`
- [ ] Ran `deno task typecheck`
- [ ] Ran `deno task test:unit`
- [ ] Ran `deno task test:integration`
- [ ] Ran relevant acceptance tests
