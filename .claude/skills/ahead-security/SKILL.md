---
name: ahead-security
description: Security rules and workflow for the ahead app (this repository). Use for any change touching authentication, authorization, OAuth/PKCE, Moodle/Google Calendar tokens, student data, privacy/consent, the backend API, secrets, dependencies, Android/iOS security settings, or when running/triaging the security scanners (Gitleaks, OSV-Scanner, Semgrep) or reviewing against OWASP MASVS.
---

# ahead security

ahead holds **students' Moodle and Google Calendar access, plus their academic data** (courses, assignments, lecture materials, confusion marks, practice answers). Treat every change that touches these as security-relevant.

This skill works together with `ahead-flutter-conventions` (section 4, security and privacy) and the checklist at `docs/security/masvs-checklist.md` (OWASP MASVS v2.1). For generic patterns, use `authentication-patterns` and `security-hardening`. **This skill wins on conflicts.**

## 1. Threat model (keep in mind for every change)

| Asset | Main threats |
|---|---|
| Moodle / Google Calendar tokens | Lost or stolen phone; malware on the device; leaks via logs/URLs/backups; a compromised backend database |
| Student academic data and personal details | Another student reading it (broken authorization / IDOR); over-collection; leaking to AI providers without consent |
| ahead backend secrets (AI keys, OAuth client secrets) | Shipped inside the app; committed to git; exposed in CI logs |
| The app binary | Reverse engineering (Flutter `libapp.so`), tampering, TLS interception on rooted devices |

## 2. Non-negotiable rules

**Authentication and authorization**
- **Backend = Firebase (PRD §11).** Sign-in with Firebase Auth (FR-1: email/password or Google), using the native or system-browser flow, never an embedded WebView.
- **Firestore rules are default-deny.** Every document is readable and writable only by its owner uid (NFR-5). SUMMARY is shared per lecture and readable only by enrolled users. Clients never write server-owned fields (tokens, summaries, explanations).
- Cloud Functions check `context.auth` on every callable and never trust a uid passed by the client.
- Every rule and callable has tests, including **negative tests** where user A tries to read or write user B's data and is denied.

**Moodle (PRD FR-2, NFR-4, §14):**
- **The student pastes a personal Moodle Web Services token** ("how do I get a token?" help in S-1). A Cloud Function validates it against Moodle and stores it **encrypted server-side** (`CONNECTION.tokenEncrypted`, key in Secret Manager). It is never returned to the client again.
- ❌ **Never** ask for, store or forward a Moodle password, and never call `login/token.php` (Semgrep rule `ahead-moodle-password-login`).
- Only read-only WS functions; nothing is ever written to Moodle.
- **No real Moodle accounts during development:** use the mock Moodle server and fake courses until Maya approves.
- If the college blocks personal tokens (open question 1), the fallback is the Moodle calendar iCal export plus manual materials (PRD §14).

**Tokens are equivalent to the student's password:**
- Never put them in URLs, logs, analytics, crash reports, notification payloads or error messages.
- "Disconnect" (FR-3, FR-17) revokes the token where possible, then deletes that system's server and device data.

**Google Calendar (FR-3):**
- OAuth with PKCE, `calendar.readonly` only, requested only when the user connects the calendar.
- No email or other Google scopes in the MVP (email is a Won't).

**AI service (PRD §11, NFR-7):**
- Called only from Cloud Functions. The key lives in Secret Manager.
- Requests contain **course material only**: no name, email, uid or other student identifiers.
- Outputs are validated strictly (summary JSON with 3 fields ≤200 words; explanation ≤250 words; 3×4-option questions), retried per PRD §9, rendered as plain text, labelled AI-generated, and never contain assignment solutions.
- Respect free-tier quotas: one shared summary per lecture, cached.

**Student data**
- Data minimisation: fetch and keep only what a feature needs, with a defined retention period.
- Explicit, withdrawable consent before sending course content to an AI provider and before any lecture recording.
- Prefer AI provider settings with no training on and minimal retention of ahead data.
- Never share data with the institution or other students without consent.
- Provide export and "delete my data".
- Privacy law (Israeli Privacy Protection Law incl. Amendment 13; GDPR for EU users) needs legal review. Flag it, don't decide it.

**Secrets**
- **No secret in the app.** APK, IPA and web bundles are public, and `--dart-define` values are visible in the binary.
- AI keys and OAuth client secrets stay on the backend, in a secret manager or environment variables. Never in git.
- If a secret is ever committed: treat it as leaked, **rotate it first**, then clean history.

**Mobile platform**
- HTTPS only: no Android cleartext traffic, iOS ATS stays on, never override certificate checks.
- Minimal permissions, and no unnecessary exported Android components.
- Release builds use `--obfuscate --split-debug-info=<dir>`. Release signing keys are never in the repo.

**Backend API** (when it exists; verify against OWASP ASVS)
- Validate all input with schemas, and rate-limit auth endpoints.
- Use TLS, security headers and CORS allow-lists.
- Keep a structured audit log of logins, connections and data exports, with no tokens in it.
- Treat Moodle HTML and AI output as untrusted: sanitise before rendering or storing.

## 3. Scanners: how to run and triage

Run everything with:
```powershell
powershell -ExecutionPolicy Bypass -File scripts/security-scan.ps1
```
Add `-RefreshAndroidLocks` after adding or upgrading a Flutter plugin or Android dependency.

| Tool | Checks | Config | On a finding |
|---|---|---|---|
| **Gitleaks 8.30.1** (Windows, `~/.local/bin`) | Secrets in the working tree and git history | `.gitleaks.toml` | Real secret → **rotate**, remove, purge history. False positive → add a narrow allowlist entry with a comment saying why |
| **OSV-Scanner 2.7.1** (Windows) | Known vulnerabilities in `pubspec.lock` and `android/app/gradle.lockfile` | `osv-scanner.toml` | Upgrade the package. If no fix exists, add an ignore with `reason` + `ignoreUntil` (max 90 days) and note it in the PR |
| **Semgrep CE 1.185.0** (WSL venv, metrics off) | ahead's custom rules in `.semgrep/rules/` (Dart, Android, iOS) (Dart support in Semgrep is *experimental*, so the rules are pattern-light); later the backend | `.semgrep/rules/*.yml` + matching tests in `.semgrep/tests/` (same file name) | Fix the code. Suppress only with `// nosemgrep: <rule-id> -- <reason>` |
| `flutter analyze` | Strict lints in `analysis_options.yaml` | `analysis_options.yaml` | Fix. Don't disable lints project-wide without agreement |

**Android lockfile scope:** `android/app/gradle.lockfile` locks only the app's `*CompileClasspath`/`*RuntimeClasspath` configurations, which is what ships. Gradle/AGP/Kotlin build-tool internals are deliberately out of scope; they had known vulnerabilities on 2026-11-11 (see `docs/security/scan-log.md`) and are handled by keeping Flutter, AGP and Kotlin updated, not by suppressions.

Record first runs, new findings and every suppression in `docs/security/scan-log.md`.

**Rules for suppressions:** never add an allowlist, ignore or `nosemgrep` entry without telling the user what was suppressed and why. Never weaken a rule to make a scan pass.

When you add a Semgrep rule, add test cases to the matching file in `.semgrep/tests/` (`// ruleid:` / `// ok:` annotations). `scripts/semgrep-scan.sh` runs the rule tests before every scan.

## 4. Definition of done for a security-relevant change

1. `scripts/security-scan.ps1` passes, with no new findings or suppressions unless explained.
2. `flutter analyze` and `flutter test` pass, including the authorization and negative tests.
3. The `docs/security/masvs-checklist.md` rows for the affected controls are updated (status + evidence).
4. `/security-review` has been run on the change, or the read-only `security-auditor` agent has reviewed it, and its findings are resolved or explained.
5. No new permissions, scopes, third-party SDKs or data flows without saying so explicitly in the summary.
