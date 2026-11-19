# ahead: security scan log

Record notable scan results here: first runs, new findings, and every suppression added.

## 2026-11-11: first full scan

**Tools:** Gitleaks 8.30.1 · OSV-Scanner 2.7.1 · Semgrep CE 1.185.0 (WSL, metrics off) · Flutter 3.41.5 `flutter analyze`.
**Command:** `powershell -ExecutionPolicy Bypass -File scripts/security-scan.ps1`

| Check | Result |
|---|---|
| Gitleaks (working tree) | ✅ No secrets |
| Gitleaks (git history) | Skipped: no commits yet |
| OSV-Scanner: `pubspec.lock` (27 Dart packages) | ✅ 0 known vulnerabilities |
| OSV-Scanner: `android/app/gradle.lockfile` (58 packages in the app's compile/runtime classpaths) | ✅ 0 known vulnerabilities |
| `flutter analyze` (strict lints) | ✅ No issues |
| Semgrep: 8 custom rule tests | ✅ All pass |
| Semgrep: scan | ✅ No findings |

**Suppressions added:** none.

### Build-tool findings (not shipped in the app)

The first lockfile locked **every** Gradle configuration. OSV-Scanner then reported **89 known vulnerabilities in 20 packages** (3 critical, 39 high). All were confirmed to sit **only in Gradle build-tool configurations**, never in any `*RuntimeClasspath` that ships in the app:

| Package (versions) | Pulled in by | Fixed in |
|---|---|---|
| `io.netty:*` (4.1.93, 4.1.110) | Android Gradle Plugin's *Unified Test Platform* (`_internal-unified-test-platform-*`, used to run instrumented tests on devices/emulators) | 4.1.137.Final |
| `com.google.guava:guava` (32.0.1, 33.3.1) | Same test platform | 33.7.2 |
| `com.google.protobuf:protobuf-java/-kotlin` (3.24.4) | Same test platform | 3.25.5 |
| `org.bouncycastle:bcprov/bcpg/bcpkix-jdk18on` (1.80) | Kotlin Gradle Plugin (`kotlinBouncyCastleConfiguration`) | 1.84 / 1.85 |
| `io.opentelemetry:opentelemetry-api` (1.41.0) | Kotlin Gradle Plugin (`swiftExportClasspathResolvable`) | 1.67.0 |

These run on the **developer machine during builds/tests**, not on students' devices. Locking was therefore scoped to the app's compile/runtime classpaths (see `android/app/build.gradle.kts`). **Action:** keep Flutter, the Android Gradle Plugin and Kotlin updated. Flutter 3.41.5 is from March 2026, so check for a newer stable release, and re-run this comparison after upgrading.
