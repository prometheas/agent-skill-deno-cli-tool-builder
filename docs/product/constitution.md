# Constitution: Deno CLI Tool Builder Skill

This constitution establishes inviolable principles governing the development and maintenance of the Deno CLI Tool Builder skill. These articles may only be amended through the governance process defined herein.

---

## Article I: Phase Isolation

**The skill shall load only context relevant to the current task.**

Phase modules (`governance.md`, `spec-driven-development.md`, `three-layer-tdd.md`, `build-and-release.md`) are loaded individually based on task detection. Cross-phase rules in `SKILL.md` are always active but minimal. This ensures agents receive focused guidance without context bloat.

---

## Article II: Spec-First Development

**Every behavioral change shall flow from specification.**

The canonical flow is: user story → feature spec → failing test → implementation → release artifact. No code change affecting behavior shall be merged without corresponding spec updates. This maintains traceability from user intent to shipped code.

---

## Article III: Platform Symmetry

**Platform-agnostic and platform-specific concerns shall remain separate.**

User stories describe intent without platform details. Core features (`docs/features/core/`) define platform-agnostic behavior. Platform features (`docs/features/platform/`) isolate OS-specific behavior with appropriate tags (`@macos`, `@linux`, `@windows`). This separation enables clear reasoning about what varies across platforms.

---

## Article IV: Shell-First Scripts

**Companion scripts shall be POSIX shell unless complexity demands otherwise.**

Initialization and validation scripts are POSIX shell for maximum portability. TypeScript is reserved for build/release script *templates* where JSON parsing, async operations, or `deno compile` wrapping justify the complexity. This minimizes runtime dependencies for the skill itself.

---

## Article V: Template Generality

**Templates shall be fully generic with explicit placeholders.**

All templates use `{{VARIABLE}}` syntax for substitution and `<!-- Guidance: ... -->` comments for agent instruction. No project-specific content shall appear in templates. Substituted templates must produce valid files (parseable JSON, YAML, Gherkin, etc.).

---

## Article VI: Validation Rigor

**Validation scripts shall be comprehensive and fail-fast.**

Each validator checks one concern, accumulates all violations, reports with file:line precision, and exits non-zero on any violation. Validators run before work begins (structure), after behavioral changes (doc-sync), and before PR (all). This catches drift early.

---

## Quality Standards

- All shell scripts pass `shellcheck` with no warnings
- All templates produce valid output when substituted
- All phase modules are actionable (prescriptive, not descriptive)
- All validation scripts have corresponding bats test coverage
- Documentation uses consistent terminology and formatting

---

## Governance

### Versioning

This skill follows semantic versioning:
- MAJOR: Breaking changes to skill structure, phase boundaries, or script interfaces
- MINOR: New templates, validators, or phase content additions
- PATCH: Fixes, clarifications, typo corrections

### Amendment Process

1. Propose amendment via pull request with rationale
2. Amendment must not violate existing articles (unless amending that article)
3. Article changes require explicit acknowledgment of impact
4. Constitution version increments with each amendment

### Current Version

Constitution v1.0.0 — Established 2026-02-21
