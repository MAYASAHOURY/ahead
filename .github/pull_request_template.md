## Feature

Closes #
**Week / Friday:** Week NN - Fri YYYY-MM-DD · **Owner:** Maya / Dina · **Branch:** `feature/<maya|dina>-…`
**PRD references:** FR-… · S-… · US-… · NFR-…

## What changed and why

<!-- Short. What the user can do now; which PRD states (normal / error / edge) are covered. -->

## Shared or sensitive changes (tick and explain)

- [ ] Changes `lib/domain/` or `test/fakes/` (label `contract-change`; the other developer must review)
- [ ] Adds or upgrades dependencies in `pubspec.yaml` (why?)
- [ ] Touches security-critical files (`SECURITY.md`, scanners, `.github/`, `analysis_options.yaml`, `firestore.rules`, `functions/`, manifests/permissions)
- [ ] New permissions/scopes, or data sent to a new place (AI, Moodle, Google)

## Tests and checks (state results honestly)

- [ ] `dart format .`
- [ ] `flutter analyze`: no issues
- [ ] `flutter test`: all pass. UI: widget/golden tests in `he` + accessibility checks. Backend: rules incl. negative cross-user tests
- [ ] `scripts/security-scan.ps1` (Gitleaks, OSV-Scanner, Semgrep) or CI green
- [ ] Acceptance criteria from the Issue: each one checked

## Safety

- [ ] No secrets, `.env` files, service-account keys, real student data, real Moodle accounts or production credentials
- [ ] Only this Issue's files, in my area (`docs/OWNERSHIP.md`)

## Screenshots (UI, Hebrew/RTL)

## Status for the Friday report
`ready for review` / `in progress` / `blocked: <reason>`
