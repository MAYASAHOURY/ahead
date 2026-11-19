---
name: ahead-security
description: Security rules and workflow for the ahead app (this repository). Use for any change touching authentication, authorization, OAuth/PKCE, Moodle/Google/Microsoft tokens, student data, privacy/consent, the backend API, secrets, dependencies, Android/iOS security settings, or when running/triaging the security scanners (Gitleaks, OSV-Scanner, Semgrep) or reviewing against OWASP MASVS.
---

# ahead security

ahead holds **students' access to Moodle, Google and Microsoft accounts, plus their academic data** (courses, grades, assignments, emails, lecture material). Treat every change that touches these as security-relevant.

This skill works together with `ahead-flutter-conventions` (section 4, security and privacy) and the checklist at `docs/security/masvs-checklist.md` (OWASP MASVS v2.1). For generic patterns, use `authentication-patterns` and `security-hardening`. **This skill wins on conflicts.**

## 1. Threat model (keep in mind for every change)

| Asset | Main threats |
|---|---|
| Moodle / Google / Microsoft tokens | Lost or stolen phone; malware on the device; leaks via logs/URLs/backups; a compromised backend database |
| Student academic data and personal details | Another student reading it (broken authorization / IDOR); over-collection; leaking to AI providers without consent |
| ahead backend secrets (AI keys, OAuth client secrets) | Shipped inside the app; committed to git; exposed in CI logs |
| The app binary | Reverse engineering (Flutter `libapp.so`), tampering, TLS interception on rooted devices |

## 2. Non-negotiable rules

**Authentication and authorization**
- OAuth 2 / OIDC with **PKCE through the system browser**. Never use an embedded WebView for sign-in. Always validate `state`.
- The backend issues its own **short-lived** session tokens (minutes to hours) with refresh tokens it can revoke.
- **Every backend endpoint checks that the requested resource belongs to the signed-in user.** IDs from the client are never trusted on their own.
- Every authorization rule has a test, including a negative test where user A requests user B's data and gets 403/404.

**Moodle**, in order of preference:
1. **Moodle ≥ 5.3 OAuth 2 client + scoped REST API tokens.** Request the narrowest scopes ("own" not "any user"). Note these tokens work only with the new REST API, which covers only part of Moodle so far.
2. **Classic web-service token, institution-approved.**
   - The institution's admin creates a **dedicated external service containing only the read functions ahead needs**.
   - The student obtains the token through the institution's **SSO/launch flow with a forced URL scheme**.
   - Ask the admin to set a short token lifetime.
   - Require a patched Moodle (the launch flow had a token-leaking open redirect, CVE-2019-14830).
3. ❌ **Never** `login/token.php` with the student's username/password, and never ask for, store or forward a Moodle password.

**Moodle tokens are equivalent to the student's password:**
- Store them in Keychain/Keystore (`flutter_secure_storage`), or encrypted on the backend with per-user keys.
- Never put them in URLs, logs, analytics, crash reports or error messages.
- "Disconnect" revokes the token where possible, then deletes all of that system's local and server data.

**Google and Microsoft:**
- Read-only scopes only (`calendar.readonly`, `gmail.readonly`; Graph `Calendars.Read`, `Mail.Read`).
- Request each scope only when its feature is turned on.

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
