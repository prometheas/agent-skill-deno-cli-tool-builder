# Vision: Deno CLI Tool Builder Skill

## Problem

Building cross-platform CLI tools with Deno requires mastering multiple disciplines: product governance (vision, principles, user stories), behavior-driven development (Gherkin specs), test-driven development (unit/integration/acceptance layers), and platform-specific build/release pipelines. Each discipline has established best practices, but they're scattered across documentation, blog posts, and tribal knowledge.

AI agents assisting with CLI tool development lack structured guidance for this workflow. Without a coherent methodology, agents produce inconsistent results: missing user stories, incomplete test coverage, platform-specific bugs, and manual release processes.

## Solution

A reusable, phase-triggered AI agent skill that encodes a complete methodology for Deno CLI tool development. The skill activates only the rules relevant to the current task (governance, spec authoring, TDD, or build/release), keeping context proportional. Companion shell scripts provide deterministic project scaffolding and validation.

## Goals

- Encode the four-pillar methodology (governance, specs, TDD, build/release) as actionable rules
- Provide phase-triggered loading so agents only receive relevant context
- Ship shell scripts for project initialization and validation
- Include templates for all project artifacts (docs, features, tests, scripts, CI)
- Enable agents to guide projects from empty directory to published release
- Support macOS, Linux, and Windows targets with extensible installer patterns

## Non-Goals

- Runtime framework or library code (this is documentation and scripts only)
- IDE plugins or editor integrations
- Graphical user interfaces
- Support for non-Deno runtimes (Node.js, Bun, etc.)
- Package manager publishing (npm, crates.io, etc.)
