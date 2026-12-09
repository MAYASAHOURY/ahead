# ahead: OWASP MASVS v2.1 checklist

- **Standard:** [OWASP MASVS v2.1.0](https://github.com/OWASP/masvs) (control statements quoted verbatim, CC BY-SA 4.0). Test procedures are in [OWASP MASTG](https://mas.owasp.org/MASTG/), weaknesses in MASWE.
- **Target profile:**
  - **L1 baseline for every control.**
  - **L2 for anything touching tokens or student data**, because ahead handles students' Moodle/Google Calendar access and academic records.
  - Resilience (R) controls are "consider", not required, for the first release.
- **Status values:** `Not started` · `In progress` · `Done` (with evidence) · `N/A` (with reason).
- **How to use:** update the status and evidence columns in the same pull request that implements a control. Review the whole list before each release.

| Control | Statement (MASVS) | Target | How ahead meets it | Evidence / check | Status |
|---|---|---|---|---|---|
| MASVS-STORAGE-1 | The app securely stores sensitive data. | L2 | Tokens only in `flutter_secure_storage` (Keychain/Keystore); no tokens/PII in `SharedPreferences`, files or caches; minimal offline cache, encrypted if it holds student data | Semgrep `ahead-*` rules; code review; MASTG storage tests | Not started |
| MASVS-STORAGE-2 | The app prevents leakage of sensitive data. | L2 | No tokens/PII in logs, crash reports, analytics, URLs, clipboard or screenshots of sensitive screens; backups exclude secrets | Semgrep log rule; manual check of release logs | Not started |
| MASVS-CRYPTO-1 | The app employs current strong cryptography and uses it according to industry best practices. | L1 | No home-made crypto; rely on TLS + platform keystores; any app-level crypto uses vetted libraries (AES-GCM, etc.) | Code review | Not started |
| MASVS-CRYPTO-2 | The app performs key management according to industry best practices. | L1 | No keys in source or binary (`--dart-define` is **not** secret); keys live on the backend / secret manager | Gitleaks; review | Not started |
| MASVS-AUTH-1 | The app uses secure authentication and authorization protocols and follows the relevant best practices. | L2 | OAuth 2 / OIDC + PKCE via the system browser; backend issues short-lived session tokens; **server-side authorization on every request (resource belongs to the user)**; Moodle tokens per `ahead-security` skill | Auth tests; `/security-review`; backend Semgrep | Not started |
| MASVS-AUTH-2 | The app performs local authentication securely according to the platform best practices. | L1 | If biometrics/app lock is added: `local_auth` bound to keystore-protected keys, never a plain boolean gate | Review | N/A until app lock exists |
| MASVS-AUTH-3 | The app secures sensitive operations with additional authentication. | L2 | Re-authentication before: connecting/disconnecting a system, exporting or deleting all data | UI flow test | Not started |
| MASVS-NETWORK-1 | The app secures all network traffic according to the current best practices. | L1 | HTTPS only; no cleartext (Android `usesCleartextTraffic` off, iOS ATS on); never override certificate validation | Semgrep rules (http://, badCertificateCallback, cleartext) | Not started |
| MASVS-NETWORK-2 | The app performs identity pinning for all remote endpoints under the developer's control. | L2 | Consider pinning for ahead's own backend only (not Moodle/Google); plan key rotation first | Decision record | Not started |
| MASVS-PLATFORM-1 | The app uses IPC mechanisms securely. | L1 | No unnecessary exported Android components; deep links / OAuth redirects validated (state + PKCE); custom URL schemes not trusted alone | Manifest review; MobSF later | Not started |
| MASVS-PLATFORM-2 | The app uses WebViews securely. | L1 | **No login inside WebViews.** If WebViews are used for content: JS off unless needed, no file access, allow-listed origins | Semgrep/review | Not started |
| MASVS-PLATFORM-3 | The app uses the user interface securely. | L1 | Mask sensitive values; consider preventing screenshots on token/consent screens; no sensitive data in notifications' lock-screen text | Manual test | Not started |
| MASVS-CODE-1 | The app requires an up-to-date platform version. | L1 | Reasonable `minSdk` / iOS deployment target that still receives security updates | Build config review | Not started |
| MASVS-CODE-2 | The app has a mechanism for enforcing app updates. | L1 | Backend can return "update required" for insecure old versions | Feature test | Not started |
| MASVS-CODE-3 | The app only uses software components without known vulnerabilities. | L1 | OSV-Scanner on `pubspec.lock` and Android `gradle.lockfile`; no unmaintained packages | `scripts/security-scan.ps1`; 2026-11-11: 0 vulnerable shipped packages (`docs/security/scan-log.md`) | In progress |
| MASVS-CODE-4 | The app validates and sanitizes all untrusted inputs. | L1 | Treat Moodle/HTML/AI output as untrusted: sanitise before rendering; validate deep-link parameters | Review; tests | Not started |
| MASVS-RESILIENCE-1 | The app validates the integrity of the platform. | R (consider) | Optional root/jailbreak signal sent to the backend (not a hard block) | — | Not started |
| MASVS-RESILIENCE-2 | The app implements anti-tampering mechanisms. | R (consider) | Release signing; optional Play Integrity / App Attest for the backend | — | Not started |
| MASVS-RESILIENCE-3 | The app implements anti-static analysis mechanisms. | R (consider) | `flutter build --obfuscate --split-debug-info` for releases | Release build config | Not started |
| MASVS-RESILIENCE-4 | The app implements anti-dynamic analysis techniques. | R (consider) | Not planned for first release | — | Not started |
| MASVS-PRIVACY-1 | The app minimizes access to sensitive data and resources. | L2 | Request only read scopes, only when a feature is turned on; minimal Android/iOS permissions | Scope review; manifest review | Not started |
| MASVS-PRIVACY-2 | The app prevents identification of the user. | L1 | No third-party trackers/ad SDKs; pseudonymous IDs in analytics, if any | Dependency review | Not started |
| MASVS-PRIVACY-3 | The app is transparent about data collection and usage. | L2 | Plain-Hebrew privacy notice; explicit consent before sending course content to AI and before lecture recording; store-listing data-safety forms accurate | Consent UI test | Not started |
| MASVS-PRIVACY-4 | The app offers user control over their data. | L2 | Disconnect per system (revoke + delete); export + "delete my data"; nothing shared with the institution or other students without consent | Feature tests | Not started |

**Backend:** server-side controls are verified against [OWASP ASVS](https://owasp.org/www-project-application-security-verification-standard/), the web/API counterpart of MASVS, for the Firebase backend (rules, Cloud Functions).
