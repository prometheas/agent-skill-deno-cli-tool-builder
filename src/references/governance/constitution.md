# Zen Profile Backup — Constitution

## Core Principles

### Article I: Data Safety First

"SQLite databases must always be copied via SQLite backup API, never raw file copy." This protects against corruption risks. Backups must never endanger the source profile, and cookies are explicitly excluded to safeguard session tokens.

### Article II: Simplicity Over Cleverness

The system relies on standard cross-platform APIs for archiving and file operations. "The backup code should be readable and debuggable by anyone who knows TypeScript."

### Article III: Fail Loudly

"Errors must be logged to the backup log and surfaced via platform-native notifications." Silent failures are treated as unacceptable since undetected corruption is worse than visible errors.

### Article IV: Restorable by Default

"Every backup must be a self-contained compressed archive that can restore a fully working profile with a single command." This eliminates multi-step procedures and external dependencies during restoration.

### Article V: Configuration Over Convention

User-configurable settings via TOML cover paths, retention periods, and cloud destinations, with sensible defaults enabling zero-config operation.

### Article VI: Platform Parity

Core functions work identically across macOS, Windows, and Linux, while platform-specific features adapt to native OS capabilities.

## Quality Standards

- Full test coverage for all logic
- Explicit error handling and precondition validation
- No hardcoded paths
- Small, focused commits

## Governance

Version: 1.0.0 | Ratified: 2026-02-19
