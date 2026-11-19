# ahead: proposed security toolkit

Date: 2026-11-11. This is a **proposal only**. Nothing has been installed or run, and your Claude Code permissions are unchanged. Every repository fact below was checked against GitHub's API or the project's official documentation on the date above.

---

## 1. Recommendation

| Tier | What | Why |
|---|---|---|
| **Now (dev machine + first CI)** | **Gitleaks**, **OSV-Scanner**, **Semgrep Community Edition**, **OWASP MASVS v2.1 + MASTG/MASWE** as the security standard, stricter `flutter analyze` lints | Covers secrets, vulnerable dependencies, code patterns and a mobile security checklist for $0 |
| **Before the first beta** | **MobSF** (needs Docker), **Dependabot** (once the repo is on GitHub) | Scans the built APK/IPA; opens automatic dependency-update PRs |
| **Claude Code** | Built-in `/security-review` (already available) plus **one new project skill, `ahead-security`**, written by me | Ties MASVS, the ahead threat model and the three scanners together. No plugins, hooks or MCP servers |
| **Not now** | Trail of Bits `skills` plugin, Anthropic's `claude-code-security-review` Action, Opengrep, OWASP ZAP | Useful later; reasons in §6 |

---

## 2. The tools: verified facts (2026-11-11)

| Tool | Official repo | Licence | Latest release | Last activity | Stars | Verdict |
|---|---|---|---|---|---|---|
| **Gitleaks** | gitleaks/gitleaks | MIT | v8.30.1 (2026-03-21) | 2026-10-28 | ~30.9k | ✅ Healthy. Releases have slowed but commits continue |
| **OSV-Scanner** | google/osv-scanner | Apache-2.0 | v2.7.1 (2026-11-09) | 2026-11-11 | ~11.5k | ✅ Very active, Google-maintained |
| **Semgrep CE** | semgrep/semgrep | Engine LGPL-2.1; **rules: Semgrep Rules License v1.0** | v1.185.0 (2026-11-10) | 2026-11-11 | ~17.6k | ✅ Very active; licence caveat below |
| **OWASP MASVS** | OWASP/masvs | CC BY-SA 4.0 | v2.1.0 (2024-01-18) | 2026-09-21 | ~2.5k | ✅ The industry standard for mobile security. The standard is stable; tests evolve in MASTG |
| **OWASP MASTG** (+ MASWE weaknesses) | OWASP/mastg | CC BY-SA 4.0 | (continuous) | 2026-11-10 | ~13.3k | ✅ Very active; defines how to test each MASVS control |
| **MobSF** | MobSF/Mobile-Security-Framework-MobSF | **GPL-3.0** | (frequent) | 2026-11-11 | ~22.2k | ✅ Active. Tier 2 |
| Opengrep (alternative) | opengrep/opengrep | LGPL-2.1 | (active) | 2026-11-11 | ~3.3k | Semgrep engine fork; not needed |
| Trail of Bits skills (Claude) | trailofbits/skills | CC BY-SA 4.0 | (active) | 2026-11-11 | ~8.1k | Reputable; later, after its own audit |
| Claude security-review Action | anthropics/claude-code-security-review | MIT | — | 2026-02-11 | ~6.8k | Slower maintenance (100 open issues); later |

---

## 3. Compatibility with ahead

ahead's architecture: a **Flutter app** (Android, iOS, web) plus a **backend** that doesn't exist yet. The backend holds AI keys and the Moodle/Google/Microsoft integrations; I've assumed TypeScript/Node or Python, and all the tools below are language-neutral for the backend.

| Tool | Flutter / Dart | Android native (Kotlin/Gradle) | iOS native (Swift) | Backend (TS/Python/Go) | Runs on this PC? |
|---|---|---|---|---|---|
| Gitleaks | ✅ any file | ✅ | ✅ | ✅ | ✅ single binary |
| OSV-Scanner | ✅ `pubspec.lock` | ⚠️ needs Gradle **dependency locking** (`gradle.lockfile`); `build.gradle` alone isn't read | ⚠️ `Podfile.lock`/SwiftPM **not listed** as supported | ✅ npm/pnpm/yarn, Python, Go lockfiles | ✅ single binary |
| Semgrep CE | ⚠️ **Dart is "Experimental"** (few rules) | ✅ Kotlin GA | ✅ Swift GA | ✅ GA | ⚠️ Best on Linux: run in CI or WSL (WSL is installed) |
| MASVS/MASTG | ✅ framework-neutral checklist | ✅ | ✅ | n/a (backend → OWASP ASVS) | ✅ (documents) |
| MobSF | ⚠️ Flutter Dart code is compiled into `libapp.so`, which MobSF can't meaningfully decompile. It still checks the manifest, permissions, network config, signing, exported components and iOS Info.plist/ATS | ✅ | ✅ (IPA needs a Mac build) | ❌ | ❌ **Docker not installed** |

**What this means:** for Dart code itself, the strongest automated checks are `flutter analyze` with strict lints, the `ahead-flutter-conventions` rules, tests, and `/security-review`. Semgrep adds the most value on the backend and native code.

---

## 4. Mapping to your 8 priorities

| # | Priority | Tools | Practices (enforced through the `ahead-security` skill + review) |
|---|---|---|---|
| 1 | Authentication and authorization | Semgrep (backend), `/security-review`, MASVS-AUTH | OAuth 2 + **PKCE through the system browser** (no WebView); the backend issues its own short-lived session tokens; **every backend endpoint checks that the resource belongs to the user** (stops one student reading another's data); automated authorization tests |
| 2 | Moodle OAuth / token security | Gitleaks, MASVS-AUTH/STORAGE | See §5. Never ask for the Moodle password; least-privilege service; tokens in Keychain/Keystore or server-side encrypted; revoke on disconnect |
| 3 | Student data protection | MASVS-STORAGE/PRIVACY, Gitleaks | Data minimisation; encryption at rest on the backend; retention limits; explicit consent before sending course content to AI; no personal data in logs/crash reports; an export/delete-my-data flow. **Check Israeli Privacy Protection Law (Amendment 13, in force Aug 2025) and GDPR obligations with a legal adviser** |
| 4 | API and backend security | Semgrep CE, OSV-Scanner, OWASP ASVS (backend counterpart to MASVS); later ZAP | Input validation, rate limiting, TLS only, security headers, secrets in a secret manager, structured audit log |
| 5 | Secret detection | **Gitleaks** (pre-commit + CI + full-history scan); GitHub push protection when on GitHub | No keys in the app at all. Note that `--dart-define` values are **embedded in the binary and are not secret** |
| 6 | Dependency vulnerability scanning | **OSV-Scanner** (pub, npm/Python, Gradle once locked); Dependabot later | Fail CI on known high/critical vulnerabilities; weekly scheduled scan |
| 7 | Mobile application security | **MASVS L1** as the baseline (+ selected L2 for tokens), MobSF later | Secure storage, certificate validation, no cleartext traffic, minimal permissions, `--obfuscate --split-debug-info`, release signing kept out of git |
| 8 | Automated security testing | One `security-scan` script locally + a CI workflow | Gitleaks + OSV + Semgrep + `flutter analyze` + auth/RTL tests on every push; MobSF on release candidates |

---

## 5. Moodle token security (verified against Moodle docs)

There are three ways to get Moodle access, from best to worst:

1. **Moodle 5.3+ native OAuth 2 clients + REST API tokens.** ⭐ Best when available.
   - The institution's admin registers ahead as an OAuth 2 client; students sign in and approve **scoped** access (e.g. their own user, their course content).
   - **Limitation:** these tokens work **only with the new REST API, which so far exposes just a few parts of Moodle**, and not with classic web-service functions. Coverage depends on the institution's Moodle version.
2. **Classic web-service token, institution-approved.** Realistic for most Israeli institutions today.
   - The institution creates a **dedicated external service with only the read functions ahead needs**. That's how Moodle scopes web-service tokens; the token itself has no scopes.
   - Students get the token via **SSO** (the launch flow with a forced URL scheme), never by typing their password into ahead.
   - Ask the admin to **shorten token lifetime**.
   - Older Moodle versions had a token-leaking open redirect in this launch flow (CVE-2019-14830), so require patched versions and a forced URL scheme.
3. **`login/token.php` with username + password.** ❌ **Reject.** ahead would handle the student's password, which violates the proposal's privacy promise.

**Also:**
- Treat the Moodle token like a password: Keychain/Keystore on the device, or encrypted server-side with per-user keys.
- Never put it in URLs or logs.
- Revoke it on "disconnect".
- The third-party plugin `local_oauth2` exists but **its tokens may not work with web services**, so don't depend on it.

---

## 6. Risks of each proposal, and how to contain them

| Item | Risk | Containment |
|---|---|---|
| Gitleaks | False positives/negatives. The **gitleaks-action v2 has a custom (non-MIT) licence and needs a free key for organisation repos** | Run the MIT binary directly in CI instead of the action; keep a reviewed `.gitleaks.toml` allowlist |
| OSV-Scanner | Uploads package names/versions to osv.dev to query vulnerabilities (no source code). Gaps for Gradle without lockfiles and for CocoaPods | Acceptable (public package metadata only). Enable Gradle locking; check iOS pods manually until supported |
| Semgrep CE | **Rules licence restricts redistribution/SaaS use** (fine for internal use on ahead). Dart is experimental. Semgrep's CLI can send anonymous metrics | Use rules internally only; run with `--metrics=off`; pin the version; don't log in to the cloud platform |
| MASVS/MASTG | None technical (documents). CC BY-SA applies only if you redistribute modified copies | Reference, don't copy, in the skill |
| MobSF | GPL-3.0 (fine for a tool you don't ship). Needs Docker (a large install). Uploading APKs to a **public** MobSF instance would leak the app | Local Docker only, never a public instance; Tier 2 |
| Installing any binary | Supply-chain risk of a tampered download | Install only from official GitHub releases or winget, **verify checksums/signatures**, pin versions |
| CI tokens | CI with write access could be abused | Read-only `permissions:` in workflows; no secrets in PR jobs |
| Trail of Bits plugin | A plugin may bring hooks/permissions | Audit it the same way as the earlier toolkit before any install |
| Your global Claude allow rules (`npx *`, `curl *`, `node *`, `python *`) | They let any session run or fetch code without asking, which weakens everything above | **Left unchanged, as you asked**. I'm flagging them as the largest residual risk |

---

## 7. How it would plug into ahead (proposed files, **not created**)

```
ahead/
├─ .claude/skills/ahead-security/SKILL.md   ← new: MASVS L1(+L2) checklist, ahead threat model,
│                                              Moodle token rules, how to run and triage the scanners
├─ .gitleaks.toml                           ← default rules + reviewed allowlist
├─ osv-scanner.toml                         ← ignore list with reasons + expiry dates
├─ .semgrep/rules/*.yml (+ tests/)          ← small custom rules (e.g. no tokens in logs/URLs,
│                                              no http:// endpoints, no SharedPreferences for secrets)
├─ analysis_options.yaml                    ← stricter lints
├─ scripts/security-scan.ps1                ← one command: gitleaks + osv-scanner + flutter analyze
│                                              (+ semgrep via WSL), prints a summary
├─ android/…                                ← enable Gradle dependency locking (for OSV)
├─ docs/security/masvs-checklist.md         ← MASVS L1 controls → status / evidence / owner
└─ .github/workflows/security.yml           ← only once the repo has a GitHub remote:
                                               gitleaks, osv-scanner, semgrep, flutter analyze/test,
                                               read-only permissions, weekly schedule
```

Optional: a **git pre-commit hook** (`.git/hooks/pre-commit`) that runs `gitleaks protect --staged`. It runs on your commits, not inside Claude Code, so it's not a Claude hook. It needs your separate OK.

**What this costs to run:**
- `security-scan.ps1` takes about 1–2 minutes.
- CI adds about 3–5 minutes per push.
- Everything is free and open-source.

---

## 8. Claude Code security skills: do we need more?

| Option | Verdict |
|---|---|
| Built-in **`/security-review`** and **`/code-review`** | ✅ Already available. Use on every security-relevant change |
| Existing project skills `security-hardening`, `authentication-patterns`, `ahead-flutter-conventions` and the read-only `security-auditor` agent | ✅ Keep |
| **New `ahead-security` skill** (written by me, about 150 lines, no scripts) | ✅ **Recommended.** It's the only gap: MASVS mapping, Moodle-specific token rules, the scanner workflow and triage |
| Trail of Bits `skills` → `static-analysis` plugin (Semgrep/CodeQL workflows) | ⏸ Later, when the backend exists. It's a plugin marketplace, so audit it first (hooks/permissions) |
| Anthropic `claude-code-security-review` GitHub Action | ⏸ Later, with CI. Needs an Anthropic API key in GitHub secrets; slower maintenance |
| More generic toolkit agents (penetration-tester, compliance-auditor…) | ❌ Not needed |

---

## 9. Approval checklist (nothing happens until you approve)

1. ☐ Write the `ahead-security` project skill + `docs/security/masvs-checklist.md`
2. ☐ Install **Gitleaks** and **OSV-Scanner** (official release binaries, checksum-verified, version-pinned), then run a first scan of ahead and report
3. ☐ Install **Semgrep CE** inside **WSL** (pinned, `--metrics=off`), plus the custom rules in `.semgrep/rules/`
4. ☐ Add the config files + `scripts/security-scan.ps1` + stricter lints + Gradle dependency locking
5. ☐ Add the optional gitleaks **git pre-commit hook**
6. ☐ Later: Docker + **MobSF** (local only); the GitHub workflow + Dependabot once a GitHub remote exists

---

## Sources

- GitHub API repository and release metadata: [semgrep/semgrep](https://github.com/semgrep/semgrep), [gitleaks/gitleaks](https://github.com/gitleaks/gitleaks), [google/osv-scanner](https://github.com/google/osv-scanner), [OWASP/masvs](https://github.com/OWASP/masvs), [OWASP/mastg](https://github.com/OWASP/mastg), [MobSF](https://github.com/MobSF/Mobile-Security-Framework-MobSF), [opengrep/opengrep](https://github.com/opengrep/opengrep), [trailofbits/skills](https://github.com/trailofbits/skills), [anthropics/claude-code-security-review](https://github.com/anthropics/claude-code-security-review)
- [Semgrep supported languages](https://docs.semgrep.dev/supported-languages) · [Semgrep licensing](https://docs.semgrep.dev/licensing) · [Semgrep OSS licence update](https://semgrep.dev/blog/2024/important-updates-to-semgrep-oss) · [Opengrep fork (InfoQ)](https://www.infoq.com/news/2025/02/semgrep-forked-opengrep)
- [OSV-Scanner supported lockfiles](https://google.github.io/osv-scanner/supported-languages-and-lockfiles/)
- [gitleaks-action licence note](https://github.com/gitleaks/gitleaks-action)
- [OWASP MAS / MASVS](https://mas.owasp.org/MASVS/)
- [Moodle app security](https://docs.moodle.org/503/en/Moodle_app_security) · [Moodle REST API tokens (5.3)](https://docs.moodle.org/503/en/REST_API_tokens) · [Moodle app guide for admins](https://docs.moodle.org/502/en/Moodle_app_guide_for_admins) · [CVE-2019-14830](https://nvd.nist.gov/vuln/detail/CVE-2019-14830) · [local_oauth2 plugin](https://moodle.org/plugins/local_oauth2)
- Flutter reverse-engineering context: [Talsec guide](https://docs.talsec.app/appsec-articles/articles/how-to-hack-and-protect-flutter-apps-simple-and-actionable-guide-pt.-1-3), [SensePost on Flutter TLS interception](https://sensepost.com/blog/2025/intercepting-https-communication-in-flutter-going-full-hardcore-mode-with-frida/)
