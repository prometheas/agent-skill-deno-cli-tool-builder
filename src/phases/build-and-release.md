# Build and Release Phase

This phase module governs cross-compilation, packaging, and release pipeline operations for Deno CLI tools.

## When to Load This Module

Load this module when:
- Compiling binaries for distribution
- Creating installer packages (.pkg, .dmg, .deb, .rpm, .msi)
- Generating release notes
- Running release workflows
- Setting up or modifying CI/CD pipelines

## Cross-Compilation

### Compile Command

Use Deno's compile command with full permissions for CLI tools:

```bash
deno compile --allow-all --target <TARGET> --output <OUTPUT_PATH> src/main.ts
```

**Rules:**
1. Always use `--allow-all` for CLI tools that need runtime permissions
2. Always specify `--target` explicitly for cross-compilation
3. Output path should follow the pattern: `dist/<binary-name>-<target>`
4. Entry point is configured in `.deno-cli-builder.json` as `entrypoint`

### Platform Targets

Configure enabled platforms in `.deno-cli-builder.json`:

```json
{
  "platforms": {
    "macos": true,
    "linux": true,
    "windows": true
  }
}
```

**Target Triplets:**

| Platform | Architecture | Target Triplet |
|----------|--------------|----------------|
| macOS | ARM64 (Apple Silicon) | `aarch64-apple-darwin` |
| macOS | x86_64 (Intel) | `x86_64-apple-darwin` |
| Linux | x86_64 | `x86_64-unknown-linux-gnu` |
| Linux | ARM64 | `aarch64-unknown-linux-gnu` |
| Windows | x86_64 | `x86_64-pc-windows-msvc` |

### Build Script Pattern

Create `scripts/build-target.ts`:

```typescript
import { withEmbeddedVersion } from "./embedded-version.ts";

if (import.meta.main) {
  const [target, outputPath] = Deno.args;
  if (!target || !outputPath) {
    console.error("Usage: deno run -A scripts/build-target.ts <target> <output-path>");
    Deno.exit(1);
  }

  const version = resolveVersion();
  await withEmbeddedVersion(version, async () => {
    const out = await new Deno.Command("deno", {
      args: ["compile", "--allow-all", "--target", target, "--output", outputPath, "src/main.ts"],
      stdout: "inherit",
      stderr: "inherit",
    }).output();
    if (!out.success) {
      throw new Error(`compile failed for target ${target}`);
    }
  });
}
```

## Version Embedding

### The Problem

Compiled Deno binaries cannot read `deno.json` at runtime. Version information must be embedded at compile time.

### Solution: withEmbeddedVersion Pattern

Create `scripts/embedded-version.ts`:

```typescript
const embeddedVersionFile = "src/generated/version.ts";

export async function withEmbeddedVersion<T>(version: string, fn: () => Promise<T>): Promise<T> {
  const previous = await readCurrentModule();
  await Deno.writeTextFile(embeddedVersionFile, renderEmbeddedVersionModule(version));
  try {
    return await fn();
  } finally {
    // Restore original state
    if (previous === null) {
      await Deno.remove(embeddedVersionFile).catch(() => undefined);
    } else {
      await Deno.writeTextFile(embeddedVersionFile, previous);
    }
  }
}

export function renderEmbeddedVersionModule(version: string): string {
  return `export const EMBEDDED_VERSION: string = ${JSON.stringify(version)};\n`;
}

async function readCurrentModule(): Promise<string | null> {
  try {
    return await Deno.readTextFile(embeddedVersionFile);
  } catch {
    return null;
  }
}
```

**Rules:**
1. Write version to `src/generated/version.ts` before compilation
2. Always restore original state after compilation (success or failure)
3. Use `try/finally` to guarantee cleanup
4. The generated module exports: `export const EMBEDDED_VERSION: string = "vX.Y.Z";`

### Version Resolution Priority

Resolve version in this order:

1. **`RELEASE_VERSION` environment variable** — Explicit version from CI/manual release
2. **`GITHUB_REF_NAME` environment variable** — Git tag name when triggered by tag push
3. **`git describe --tags --always --dirty`** — Derived version from git state
4. **Fallback** — `dev-YYYYMMDD` or `dev-<timestamp>`

```typescript
function resolveVersion(): string {
  // Priority 1: Explicit release version
  const explicit = Deno.env.get("RELEASE_VERSION");
  if (explicit?.trim()) return explicit.trim();

  // Priority 2: GitHub ref name (tag)
  const refName = Deno.env.get("GITHUB_REF_NAME");
  if (refName?.trim()) return refName.trim();

  // Priority 3: Git describe
  const described = gitDescribeVersion();
  if (described) return described;

  // Priority 4: Fallback
  return `dev-${new Date().toISOString().slice(0, 10).replaceAll("-", "")}`;
}

function gitDescribeVersion(): string | null {
  const out = new Deno.Command("git", {
    args: ["describe", "--tags", "--always", "--dirty"],
    stdout: "piped",
    stderr: "null",
  }).outputSync();

  if (!out.success) return null;
  const value = new TextDecoder().decode(out.stdout).trim();
  return value.length > 0 ? value : null;
}
```

## Smoke Check

### Purpose

Verify compiled binary is functional before release.

### Implementation

```typescript
async function smokeCheckBinary(path: string): Promise<void> {
  const out = await new Deno.Command(path, {
    args: [],
    stdout: "piped",
    stderr: "piped",
  }).output();

  const stdout = new TextDecoder().decode(out.stdout);
  const stderr = new TextDecoder().decode(out.stderr);
  const combined = `${stdout}\n${stderr}`;

  // CLI tools should show usage/help when invoked with no args
  // Exit code 0 with no usage text indicates smoke check failure
  if (out.code === 0 || !combined.includes("Usage")) {
    throw new Error(`smoke check failed for ${path}`);
  }
}
```

**Rules:**
1. Execute compiled binary with no arguments
2. Expect non-zero exit code (usage error) or usage text in output
3. Fail fast if binary doesn't produce expected CLI behavior
4. Skip smoke check when cross-compiling for non-executable targets (e.g., ARM binary on x64 host)

### Cross-Platform Smoke Check

```typescript
function canExecuteOnCurrentHost(target: string): boolean {
  if (Deno.build.os === "darwin" && target.includes("apple-darwin")) {
    // macOS can run both ARM and x64 binaries (via Rosetta)
    return true;
  }
  if (Deno.build.os === "linux" && target.includes("linux")) {
    // Can only run matching architecture
    if (target.startsWith("x86_64-") && Deno.build.arch === "x86_64") return true;
    if (target.startsWith("aarch64-") && Deno.build.arch === "aarch64") return true;
  }
  return false;
}
```

## SHA-256 Checksums

### Format

Use `sha256sum`-compatible format:

```
{SHA256_HASH}  {filename}
```

Note: Two spaces between hash and filename (standard sha256sum format).

### Implementation

```typescript
async function writeChecksumsFile(path: string, artifacts: BuiltArtifact[]): Promise<void> {
  const lines: string[] = [];
  for (const artifact of artifacts) {
    const data = await Deno.readFile(artifact.path);
    const hashBuffer = await crypto.subtle.digest("SHA-256", data);
    const hashArray = Array.from(new Uint8Array(hashBuffer));
    const hashHex = hashArray.map(b => b.toString(16).padStart(2, "0")).join("");
    const filename = artifact.path.split("/").at(-1);
    lines.push(`${hashHex}  ${filename}`);
  }
  await Deno.writeTextFile(path, lines.join("\n") + "\n");
}
```

**Rules:**
1. Generate one checksum file per platform: `checksums-macos.txt`, `checksums-linux.txt`
2. Include all artifacts (binaries + installers)
3. Use Web Crypto API for hashing
4. Users verify with: `sha256sum -c checksums-<platform>.txt`

## Installer Patterns

### macOS Installer (.pkg)

**Requirements:**
- Must run on macOS host (`Deno.build.os === "darwin"`)
- Uses `pkgbuild` (ships with Xcode Command Line Tools)

**Structure:**
```
/usr/local/lib/<binary-name>/
  ├── <binary-name>-aarch64-apple-darwin    # ARM binary
  └── <binary-name>-x86_64-apple-darwin     # Intel binary
/usr/local/bin/
  └── <binary-name>                          # Symlink/copy created by postinstall
```

**Implementation:**

```typescript
async function buildMacosPackage(distDir: string, binaryName: string): Promise<string> {
  const pkgPath = join(distDir, `${binaryName}-macos-installer.pkg`);
  const rootDir = await Deno.makeTempDir({ prefix: `${binaryName}-pkg-root-` });
  const scriptsDir = await Deno.makeTempDir({ prefix: `${binaryName}-pkg-scripts-` });

  try {
    // Create lib directory structure
    const libDir = join(rootDir, "usr", "local", "lib", binaryName);
    await Deno.mkdir(libDir, { recursive: true });

    // Copy both architecture binaries
    for (const target of ["aarch64-apple-darwin", "x86_64-apple-darwin"]) {
      const source = join(distDir, `${binaryName}-${target}`);
      const destination = join(libDir, `${binaryName}-${target}`);
      await Deno.copyFile(source, destination);
      await Deno.chmod(destination, 0o755);
    }

    // Create postinstall script for arch detection
    const postInstallPath = join(scriptsDir, "postinstall");
    await Deno.writeTextFile(postInstallPath, postInstallScript(binaryName));
    await Deno.chmod(postInstallPath, 0o755);

    // Build package
    await runCommand("pkgbuild", [
      "--root", rootDir,
      "--identifier", `com.example.${binaryName}`,
      "--version", installerVersion(),
      "--scripts", scriptsDir,
      pkgPath,
    ]);

    return pkgPath;
  } finally {
    await Deno.remove(rootDir, { recursive: true }).catch(() => undefined);
    await Deno.remove(scriptsDir, { recursive: true }).catch(() => undefined);
  }
}

function postInstallScript(binaryName: string): string {
  return `#!/bin/sh
set -eu

LIB_DIR="/usr/local/lib/${binaryName}"
TARGET_PATH="/usr/local/bin/${binaryName}"

mkdir -p /usr/local/bin

case "$(uname -m)" in
  arm64|aarch64)
    SOURCE_PATH="$LIB_DIR/${binaryName}-aarch64-apple-darwin"
    ;;
  x86_64|amd64)
    SOURCE_PATH="$LIB_DIR/${binaryName}-x86_64-apple-darwin"
    ;;
  *)
    echo "unsupported architecture for installer" >&2
    exit 1
    ;;
esac

install -m 0755 "$SOURCE_PATH" "$TARGET_PATH"
`;
}
```

### macOS Disk Image (.dmg)

**Requirements:**
- Must run on macOS host
- Uses `hdiutil` (ships with macOS)

**Contents:**
```
<Volume Name>/
  ├── <binary-name>-macos-installer.pkg
  └── README.txt
```

**Implementation:**

```typescript
async function buildMacosDmg(distDir: string, binaryName: string, pkgPath: string): Promise<string> {
  const dmgPath = join(distDir, `${binaryName}-macos-installer.dmg`);
  const dmgDir = await Deno.makeTempDir({ prefix: `${binaryName}-dmg-` });

  try {
    await Deno.copyFile(pkgPath, join(dmgDir, basename(pkgPath)));
    await Deno.writeTextFile(join(dmgDir, "README.txt"), dmgReadmeText(binaryName));

    await runCommand("hdiutil", [
      "create",
      "-volname", `${binaryName} Installer`,
      "-srcfolder", dmgDir,
      "-ov",
      "-format", "UDZO",
      dmgPath,
    ]);

    return dmgPath;
  } finally {
    await Deno.remove(dmgDir, { recursive: true }).catch(() => undefined);
  }
}
```

### Shell Installer Script

**Requirements:**
- POSIX-compliant shell (sh, not bash-specific)
- curl or wget available
- GitHub Releases as distribution mechanism

**Features:**
- OS detection (darwin/linux)
- Architecture detection (arm64/x86_64)
- Configurable install directory
- sudo elevation when needed

**Implementation:**

```bash
#!/usr/bin/env sh
set -eu

REPO="${<BINARY_NAME_UPPER>_REPO:-owner/repo-name}"
VERSION="${<BINARY_NAME_UPPER>_VERSION:-latest}"
INSTALL_DIR="${<BINARY_NAME_UPPER>_INSTALL_DIR:-/usr/local/bin}"
BINARY_NAME="<binary-name>"

OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH="$(uname -m)"

case "$OS" in
  darwin) OS_TARGET="apple-darwin" ;;
  linux) OS_TARGET="unknown-linux-gnu" ;;
  *)
    echo "unsupported operating system: $OS" >&2
    exit 1
    ;;
esac

case "$ARCH" in
  arm64|aarch64) ARCH_TARGET="aarch64" ;;
  x86_64|amd64) ARCH_TARGET="x86_64" ;;
  *)
    echo "unsupported architecture: $ARCH" >&2
    exit 1
    ;;
esac

ASSET="${BINARY_NAME}-${ARCH_TARGET}-${OS_TARGET}"
if [ "$VERSION" = "latest" ]; then
  DOWNLOAD_URL="https://github.com/${REPO}/releases/latest/download/${ASSET}"
else
  DOWNLOAD_URL="https://github.com/${REPO}/releases/download/${VERSION}/${ASSET}"
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT INT TERM
TMP_BIN="$TMP_DIR/$BINARY_NAME"

if command -v curl >/dev/null 2>&1; then
  curl -fsSL "$DOWNLOAD_URL" -o "$TMP_BIN"
elif command -v wget >/dev/null 2>&1; then
  wget -qO "$TMP_BIN" "$DOWNLOAD_URL"
else
  echo "curl or wget is required" >&2
  exit 1
fi

chmod +x "$TMP_BIN"

TARGET_PATH="$INSTALL_DIR/$BINARY_NAME"
if [ -w "$INSTALL_DIR" ]; then
  install -m 0755 "$TMP_BIN" "$TARGET_PATH"
else
  sudo install -m 0755 "$TMP_BIN" "$TARGET_PATH"
fi

echo "installed $BINARY_NAME to $TARGET_PATH"
"$TARGET_PATH" --version || true
```

**Rules:**
1. Use `set -eu` for strict error handling
2. Detect OS/arch using `uname`
3. Support environment variable overrides for repo, version, install dir
4. Prefer curl, fall back to wget
5. Clean up temp files with trap
6. Use sudo only when install directory is not writable

## Documented Installer Patterns (Future Implementation)

These installers are documented for future implementation but not yet templated.

### Linux .deb Package

```bash
# Structure
package/
├── DEBIAN/
│   ├── control          # Package metadata
│   └── postinst         # Post-install script
└── usr/
    └── local/
        └── bin/
            └── <binary-name>

# Build
dpkg-deb --build package <binary-name>_<version>_amd64.deb
```

### Linux .rpm Package

```bash
# Requires: rpmbuild, .spec file
rpmbuild -bb <binary-name>.spec
```

### Windows .msi Installer

```powershell
# Requires: WiX Toolset
# 1. Create .wxs file defining product, directory structure, components
# 2. Run candle.exe to compile
# 3. Run light.exe to link
```

### Nix Flake

```nix
{
  description = "<project-name>";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  outputs = { self, nixpkgs }: {
    packages.x86_64-linux.default = nixpkgs.legacyPackages.x86_64-linux.stdenv.mkDerivation {
      pname = "<binary-name>";
      version = "<version>";
      src = ./.;
      installPhase = ''
        mkdir -p $out/bin
        cp <binary-name> $out/bin/
      '';
    };
  };
}
```

### Homebrew Formula

```ruby
class BinaryName < Formula
  desc "<description>"
  homepage "https://github.com/owner/repo"
  version "<version>"

  on_macos do
    on_arm do
      url "https://github.com/owner/repo/releases/download/v#{version}/<binary-name>-aarch64-apple-darwin"
      sha256 "<sha256>"
    end
    on_intel do
      url "https://github.com/owner/repo/releases/download/v#{version}/<binary-name>-x86_64-apple-darwin"
      sha256 "<sha256>"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/owner/repo/releases/download/v#{version}/<binary-name>-aarch64-unknown-linux-gnu"
      sha256 "<sha256>"
    end
    on_intel do
      url "https://github.com/owner/repo/releases/download/v#{version}/<binary-name>-x86_64-unknown-linux-gnu"
      sha256 "<sha256>"
    end
  end

  def install
    bin.install "<binary-name>"
  end
end
```

## Release Notes

### Per-Platform Release Notes

Generate platform-specific notes during platform builds:

```typescript
function renderPlatformReleaseNotes(
  metadata: { version: string; date: string; commit: string },
  artifacts: BuiltArtifact[],
  platform: "macos" | "linux"
): string {
  const artifactLines = artifacts.map(a =>
    `- \`${basename(a.path)}\` (${a.target})`
  );

  return `# ${projectName} ${metadata.version}

Release date: ${metadata.date}
Commit: ${metadata.commit}

## Artifacts

${artifactLines.join("\n")}

## Checksums

- SHA-256 checksums provided in \`checksums-${platform}.txt\`.

## Smoke Validation

- Each ${platform} binary was executed with no arguments and returned CLI usage output.
`;
}
```

### Combined Release Notes

Parse git log between tags and group by conventional commit type:

```typescript
interface CommitInfo {
  sha: string;
  subject: string;
  type: string;  // feat, fix, docs, test, ci, chore, etc.
}

async function commitsSince(previousTag: string | null): Promise<CommitInfo[]> {
  const range = previousTag ? `${previousTag}..HEAD` : "HEAD";
  const out = await new Deno.Command("git", {
    args: ["log", "--pretty=format:%h%x09%s", range],
    stdout: "piped",
    stderr: "null",
  }).output();

  if (!out.success) return [];

  const lines = new TextDecoder().decode(out.stdout).split("\n").filter(Boolean);
  return lines.map(line => {
    const [sha, subject] = line.split("\t");
    const match = subject?.match(/^([a-z]+)(\([^)]+\))?(!)?:\s+/);
    return {
      sha,
      subject: subject ?? "",
      type: match?.[1] ?? "other",
    };
  });
}

function renderCombinedReleaseNotes(input: {
  version: string;
  date: string;
  commit: string;
  previousTag: string | null;
  commits: CommitInfo[];
  artifacts: string[];
}): string {
  const section = (title: string, type: string): string => {
    const items = input.commits.filter(c => c.type === type);
    if (items.length === 0) return "";
    const lines = items.map(c => `- ${stripTypePrefix(c.subject)} (\`${c.sha}\`)`);
    return `## ${title}\n\n${lines.join("\n")}\n\n`;
  };

  return `# ${projectName} ${input.version}

Release date: ${input.date}
Commit: ${input.commit}

${section("Features", "feat")}${section("Fixes", "fix")}${section("Documentation", "docs")}${section("Tests", "test")}${section("CI", "ci")}${section("Other Changes", "other")}
## Artifacts

${input.artifacts.map(a => `- \`${a}\``).join("\n")}

## Checksums

- SHA-256 checksum files attached per platform.
`;
}

function stripTypePrefix(subject: string): string {
  return subject.replace(/^([a-z]+)(\([^)]+\))?(!)?:\s+/, "");
}
```

**Rules:**
1. Use conventional commit prefixes: `feat`, `fix`, `docs`, `test`, `ci`, `chore`, `refactor`
2. Find previous tag with `git tag --sort=-version:refname`
3. Parse commits between previous tag and HEAD
4. Group by commit type in release notes
5. Strip type prefix for cleaner bullet points

## CI Workflow Pattern

### Continuous Integration (Every PR/Push)

```yaml
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  validate:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: denoland/setup-deno@v2
      - run: deno task lint
      - run: deno task typecheck
      - run: deno task test:unit
      - run: deno task test:integration
      - run: deno task test:acceptance
```

### Per-Platform Release

```yaml
name: Release macOS

on:
  push:
    tags: ["v*"]
  workflow_dispatch:
    inputs:
      release_version:
        description: "Version (e.g., v1.0.0)"
        required: false

jobs:
  build:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0  # Required for git describe/tags

      - uses: denoland/setup-deno@v2

      - name: Validate
        run: |
          deno task lint
          deno task typecheck
          deno task test:unit
          deno task test:integration
          deno task test:acceptance

      - name: Build
        env:
          RELEASE_VERSION: ${{ inputs.release_version || github.ref_name }}
        run: deno task release:macos

      - uses: actions/upload-artifact@v4
        with:
          name: macos-artifacts
          path: dist/
```

### Combined Release

```yaml
name: Release Combined

on:
  push:
    tags: ["v*"]
  workflow_dispatch:
    inputs:
      release_version:
        description: "Version (e.g., v1.0.0)"
        required: false

permissions:
  contents: write

jobs:
  resolve-version:
    runs-on: ubuntu-latest
    outputs:
      value: ${{ steps.version.outputs.value }}
    steps:
      - id: version
        run: |
          if [ -n "${{ inputs.release_version }}" ]; then
            echo "value=${{ inputs.release_version }}" >> "$GITHUB_OUTPUT"
          elif [[ "${GITHUB_REF}" == refs/tags/* ]]; then
            echo "value=${GITHUB_REF_NAME}" >> "$GITHUB_OUTPUT"
          else
            echo "value=dev-${GITHUB_SHA::7}" >> "$GITHUB_OUTPUT"
          fi

  build-macos:
    needs: resolve-version
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - uses: denoland/setup-deno@v2
      - name: Validate
        run: |
          deno task lint
          deno task typecheck
          deno task test:unit
          deno task test:integration
          deno task test:acceptance
      - name: Build
        env:
          RELEASE_VERSION: ${{ needs.resolve-version.outputs.value }}
        run: deno task release:macos
      - uses: actions/upload-artifact@v4
        with:
          name: macos-${{ needs.resolve-version.outputs.value }}
          path: dist/

  build-linux:
    needs: resolve-version
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - uses: denoland/setup-deno@v2
      - name: Validate
        run: |
          deno task lint
          deno task typecheck
          deno task test:unit
          deno task test:integration
          deno task test:acceptance
      - name: Build
        env:
          RELEASE_VERSION: ${{ needs.resolve-version.outputs.value }}
        run: deno task release:linux
      - uses: actions/upload-artifact@v4
        with:
          name: linux-${{ needs.resolve-version.outputs.value }}
          path: dist/

  publish:
    needs: [resolve-version, build-macos, build-linux]
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - uses: denoland/setup-deno@v2
      - uses: actions/download-artifact@v4
        with:
          merge-multiple: true
          path: dist
      - name: Generate combined release notes
        env:
          RELEASE_VERSION: ${{ needs.resolve-version.outputs.value }}
        run: deno run -A scripts/generate-combined-release-notes.ts
      - uses: softprops/action-gh-release@v2
        with:
          tag_name: ${{ needs.resolve-version.outputs.value }}
          body_path: dist/release-notes.md
          files: dist/*
```

**Rules:**
1. Always validate (lint, typecheck, test) before build
2. Use `fetch-depth: 0` for full git history (needed for tags/describe)
3. Pass version through job outputs for consistency
4. Build platform artifacts in parallel
5. Merge artifacts before publishing
6. Use `softprops/action-gh-release` for GitHub Releases

## Task-to-Script Mapping

Define tasks in `deno.json`:

```json
{
  "tasks": {
    "build:macos:arm64": "deno run -A scripts/build-target.ts aarch64-apple-darwin dist/<binary-name>-aarch64-apple-darwin",
    "build:macos:x64": "deno run -A scripts/build-target.ts x86_64-apple-darwin dist/<binary-name>-x86_64-apple-darwin",
    "build:linux:arm64": "deno run -A scripts/build-target.ts aarch64-unknown-linux-gnu dist/<binary-name>-aarch64-unknown-linux-gnu",
    "build:linux:x64": "deno run -A scripts/build-target.ts x86_64-unknown-linux-gnu dist/<binary-name>-x86_64-unknown-linux-gnu",
    "build:windows:x64": "deno run -A scripts/build-target.ts x86_64-pc-windows-msvc dist/<binary-name>-x86_64-pc-windows-msvc.exe",
    "release:macos": "deno run -A scripts/task--release-macos.ts",
    "release:linux": "deno run -A scripts/task--release-linux.ts",
    "release:notes": "deno run -A scripts/generate-combined-release-notes.ts"
  }
}
```

**Naming Convention:**
- `build:<platform>:<arch>` — Single binary compilation
- `release:<platform>` — Full platform release (binaries + installers + checksums + notes)
- `release:notes` — Combined release notes generation

**Script Naming:**
- `scripts/build-target.ts` — Generic cross-compilation script
- `scripts/task--release-<platform>.ts` — Platform-specific release orchestration
- `scripts/generate-combined-release-notes.ts` — Release notes generator

## Checklist

Before releasing, verify:

- [ ] All tests pass (`deno task test:unit && deno task test:integration && deno task test:acceptance`)
- [ ] Lint passes (`deno task lint`)
- [ ] Type check passes (`deno task typecheck`)
- [ ] Version is correctly resolved (check `RELEASE_VERSION` or tag)
- [ ] Smoke check passes for executable binaries
- [ ] Checksums generated for all artifacts
- [ ] Release notes include all commits since last tag
- [ ] CI workflow includes validation before build
