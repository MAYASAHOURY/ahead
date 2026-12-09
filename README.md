# ahead

ahead - AI academic assistant for Moodle students: a Hebrew-first (RTL) Flutter app for Android and iOS, with a Firebase backend. It prepares students for lectures in advance instead of leaving them chasing information.

**Status:** foundation and planning. Features arrive weekly per [`docs/ROADMAP.md`](docs/ROADMAP.md) (one Maya + one Dina feature every Friday). No deployment.

| Read this | For |
|---|---|
| [`docs/PRD.md`](docs/PRD.md) → [`docs/prd/Ahead_PRD_v1.0.pdf`](docs/prd/Ahead_PRD_v1.0.pdf) | What we're building: FR-1…22, screens S-1…10, user stories, NFRs |
| [`docs/ROADMAP.md`](docs/ROADMAP.md) | Weekly plan: who builds what, by which Friday |
| [`CLAUDE.md`](CLAUDE.md) | Rules every Claude Code session follows in this repo |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Branch → PR workflow, sync checklist |
| [`docs/OWNERSHIP.md`](docs/OWNERSHIP.md) | Who owns which features and paths |
| [`docs/architecture.md`](docs/architecture.md) · [`docs/api/`](docs/api/README.md) | Structure, boundaries, API contract |
| [`SECURITY.md`](SECURITY.md) · [`docs/security/`](docs/security/masvs-checklist.md) | Security and privacy rules, MASVS checklist |

## Quick start

```bash
flutter pub get
flutter run            # Android emulator (Android/iOS are the product targets)
flutter analyze && flutter test
```

Full local checks (secrets, dependencies, lints, Semgrep): `powershell -ExecutionPolicy Bypass -File scripts/security-scan.ps1`. CI runs the same on every PR.
