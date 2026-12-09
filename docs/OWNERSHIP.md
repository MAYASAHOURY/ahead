# ahead: feature and code ownership

Two developers, each with her own computer, Claude Code session and feature branches, working in the private repository `MAYASAHOURY/ahead`. **This division supersedes the initial table in PRD §01**; the product requirements are unchanged.

| Person | GitHub | Owns |
|---|---|---|
| **Maya Sahoury** (repository owner) | `@MAYASAHOURY` | Security · authentication infrastructure · backend (Firebase, Cloud Functions) · database (Firestore, rules) · API contracts (`lib/domain`, `docs/api`) · integrations (Moodle, Google Calendar) · AI service infrastructure · CI and repo settings |
| **Dina Nash** (collaborator) | `@DINA_GITHUB` *(to fill in)* | Flutter UI · navigation and design system · dashboard (S-2 My Day) · calendar UI (S-3) · course screens (S-4) · lecture-preparation UI (S-7, S-8, S-9) · the other screens' UI (S-1, S-5, S-6, S-10) |

"Owns" means: builds it, reviews changes to it, and must be asked before anyone else changes it. **The weekly plan is in [`ROADMAP.md`](ROADMAP.md)**: every Friday has exactly one Maya feature and one Dina feature.

## Branches

- Maya: `feature/maya-<feature>` · Dina: `feature/dina-<feature>` (names are fixed per Issue in the roadmap).
- Non-feature work (docs, CI, setup): `chore/<topic>` or `docs/<topic>`, owned by whoever opened it.
- **Nobody pushes to `main`.** Everything goes through a PR reviewed by the other developer.

## Path ownership

| Path | Owner | Notes |
|---|---|---|
| `lib/app/` (router, shell), `lib/core/theme/`, `lib/core/widgets/` | Dina | Design system: others use it, don't restyle locally |
| `lib/features/*/presentation/`, `lib/features/*/application/` | Dina | All screens S-1…S-10 |
| `lib/core/l10n/` | Dina (structure) · both add strings | Hebrew first |
| `lib/domain/` (models + repository interfaces) | **Maya**, Dina must review | The contract. Label PRs `contract-change` |
| `test/fakes/` (fake repositories, Noa fixtures) | **Maya**, Dina must review | Fake data only |
| `lib/data/`, `lib/services/` (Firebase, repositories, secure storage, cache, provider wiring) | Maya | |
| `functions/`, `firestore.rules`, `firebase.json`, `firestore.indexes.json` | Maya | **Security-critical** |
| `docs/api/`, `docs/adr/`, `docs/architecture.md` | Maya | Dina reviews contract-related changes |
| `SECURITY.md`, `docs/security/`, `.claude/skills/ahead-security/`, scanner configs, `analysis_options.yaml`, `.github/` | Maya | **Security-critical** |
| `android/`, `ios/` (manifests, permissions, signing) | Maya | Dina may change icons, splash and app labels |
| `pubspec.yaml` dependencies | **Both** | Say why in the PR; OSV-Scanner must stay clean |
| `docs/PRD.md`, `docs/prd/`, `docs/ROADMAP.md`, `scripts/github/backlog.json`, `docs/OWNERSHIP.md`, `CLAUDE.md`, `CONTRIBUTING.md` | **Both** | Process and requirements changes need both |

## How we work in parallel

1. **Contract first.** For every Dina screen that needs data, Maya merges the interface slice in `lib/domain` plus fakes in `test/fakes` **at least a week earlier** (see each Issue's dependencies). Dina reviews it, because it is her UI's contract.
2. **Dina builds on fakes.** Screens depend only on `lib/domain` interfaces, never on `lib/data`.
3. **Integration is a provider switch.** When Maya's real implementation is merged, Maya registers it in the providers (`lib/data/providers.dart`), and Dina verifies her screen against the Firebase emulator.
4. **Same-file edits need coordination.** If a task needs a file the other person owns, ask in the Issue or PR first; don't edit it in parallel.

## Enforcement note

GitHub Free cannot protect `main` or enforce CODEOWNERS on a private repository ("Upgrade to GitHub Pro"). Until the repo moves to GitHub Pro (e.g. via GitHub Education), these rules are enforced by convention, CI and `CLAUDE.md`. `.github/CODEOWNERS` is ready for that moment.
