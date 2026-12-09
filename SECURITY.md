# ahead security policy

ahead holds students' Moodle and Google Calendar access and their academic data. Security and privacy are product requirements (PRD §9, §13: NFR-4…NFR-7), not extras.

**Owner:** Maya (`@MAYASAHOURY`). Changes to this file, `docs/security/`, `.claude/skills/ahead-security/`, scanner configs (`.gitleaks.toml`, `osv-scanner.toml`, `.semgrep/`), `analysis_options.yaml` and `.github/` need her review.

## Reporting a problem

Found a vulnerability, a leaked secret or real student data in the repo? **Don't open a public Issue or PR describing it.** Tell Maya directly. For a leaked secret: **rotate it first**, then remove it and clean the history.

## Rules (summary)

Full rules: `.claude/skills/ahead-security/SKILL.md`. Mobile controls: [`docs/security/masvs-checklist.md`](docs/security/masvs-checklist.md) (OWASP MASVS v2.1).

1. **Secrets:** none in git, none in the app binary (`--dart-define` is not secret). Server secrets (AI key, token-encryption key) live only in Firebase/Google Secret Manager for Cloud Functions. **Never commit service-account keys.** Firebase *client* config is not a secret, but it is handled deliberately in Maya's Week 2 feature (restricted API key, App Check decision).
2. **Data:** fake data only in development and tests (Emulator Suite, mock Moodle, Noa scenario). **No real student data, no real Moodle accounts, no production credentials** until Maya explicitly approves.
3. **Auth (FR-1):** Firebase Auth with email/password or Google, using the native or system-browser flow, never a WebView. **Firestore rules are default-deny and per-user (NFR-5)**, with negative cross-user tests for every collection.
4. **Moodle (FR-2, NFR-4):** the student pastes a **personal Web Services token**. A Cloud Function validates it and stores it **encrypted server-side** (`CONNECTION.tokenEncrypted`); it is never returned to the client, logged or put in a URL. **The Moodle password is never requested, stored or sent**, and `login/token.php` is forbidden (Semgrep rule). Only read-only WS functions are allowed.
5. **Tokens on device:** only what the Firebase SDK needs, in its own storage or `flutter_secure_storage`. Never in SharedPreferences, logs, URLs or crash reports.
6. **AI (NFR-7, PRD §11):** only course materials go to the AI provider: no name, email or uid. Output is treated as untrusted text, labelled "נוצר ב-AI, ייתכנו טעויות", and never contains assignment solutions.
7. **Least privilege:** read-only scopes, requested only when a feature is enabled. Minimal app permissions.
8. **Privacy:** explicit, withdrawable consent before sending content to AI or recording lectures. Disconnect, export and delete-my-data. No sharing without consent.
9. **Network:** HTTPS only; no cleartext; never override certificate validation.
10. **Dependencies:** new packages must pass OSV-Scanner; there's a weekly scheduled scan in CI.

## Automated checks

| Check | Where |
|---|---|
| `flutter analyze` (strict lints) and `flutter test` | CI on every PR + locally |
| Gitleaks 8.30.1: secrets in the full git history | CI + `scripts/security-scan.ps1` |
| OSV-Scanner 2.7.1: `pubspec.lock`, `android/app/gradle.lockfile` | CI (also weekly) + local |
| Semgrep CE 1.185.0: custom rules in `.semgrep/rules/` (with tests) | CI + local (WSL) |
| Dependabot alerts | GitHub (enabled) |

Suppressions (allowlist, ignore, `nosemgrep`) need a written reason, an expiry where supported, and an entry in [`docs/security/scan-log.md`](docs/security/scan-log.md).
