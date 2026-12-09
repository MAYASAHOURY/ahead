# ahead: instructions for Claude Code (read fully before any task)

**ahead** is a Hebrew-first, RTL **AI academic assistant for Moodle students**, built in **Flutter/Dart** (Android + iOS) with a **Firebase** backend. Two developers, **Maya Sahoury** and **Dina Nash**, each use their own computer, their own Claude Code session and their own feature branches. Both push to this private repository (`MAYASAHOURY/ahead`) through **separate Pull Requests**.

| Read | For |
|---|---|
| [`docs/PRD.md`](docs/PRD.md) → [`docs/prd/Ahead_PRD_v1.0.pdf`](docs/prd/Ahead_PRD_v1.0.pdf) | Requirements (FR-1…22, S-1…10, US-1…7, NFR-1…14). **The PDF wins on conflicts** |
| [`docs/ROADMAP.md`](docs/ROADMAP.md) | Weekly plan: exactly one Maya + one Dina feature per Friday |
| [`docs/PROPOSED_PRD_CHANGES.md`](docs/PROPOSED_PRD_CHANGES.md) | Ideas under review. **Not requirements: never implement them until a new PRD version is approved** |
| [`docs/OWNERSHIP.md`](docs/OWNERSHIP.md) | Who owns which areas and paths |
| [`docs/architecture.md`](docs/architecture.md) · [`docs/api/`](docs/api/README.md) | Structure, Firebase, interface contract |
| [`SECURITY.md`](SECURITY.md) + `ahead-security` skill | Security and privacy rules |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Day-to-day workflow |

## 1. Who you work for, and what you may build

First, identify the developer: `gh api user --jq .login`. Maya is `MAYASAHOURY`; Dina's login is listed in `docs/OWNERSHIP.md`.

| Developer | Builds (only this) | Must not change without coordination |
|---|---|---|
| **Maya** | Security, auth infrastructure, backend (Firebase, Cloud Functions), database (Firestore + rules), API contracts (`lib/domain`, `test/fakes`, `docs/api`), integrations (Moodle, Google Calendar), AI service infrastructure, CI | Dina's UI: `lib/app/`, `lib/core/theme/`, `lib/core/widgets/`, `lib/features/**` |
| **Dina** | Flutter UI: navigation and design system, My Day dashboard, calendar UI, course screens, lecture-preparation UI (S-7/8/9) and all other screens' UI | Maya's areas: `lib/domain/`, `lib/data/`, `lib/services/`, `functions/`, Firebase config and rules, security-critical files |

**Implement only the Issue assigned to this developer for the current week** (`owner:maya` / `owner:dina`, milestone "Week NN - Fri YYYY-MM-DD"). If the task needs a change in the other person's area, stop and propose it in the Issue or PR instead of making it. **Never let both sessions edit the same feature or shared file at the same time:** coordinate first.

## 2. Before every task (sync checklist)

1. `git status`: never discard, stash or overwrite local changes without asking.
2. `git fetch origin --prune`
3. Review what merged since the last sync: `gh pr list --state merged --limit 10` and `git log --oneline HEAD..origin/main`.
4. Read relevant upstream changes, **especially `lib/domain/`, `test/fakes/`, `docs/api/`, `pubspec.yaml`, shared widgets**. Say what affects the task.
5. Check the assigned Issue: `gh issue list --assignee @me --state open` (or label `owner:<name>` and this week's milestone).
6. Update safely: `git switch main && git pull --ff-only`, then create or update the feature branch. **If anything conflicts, report it and stop.**

## 3. Git and PR rules (hard rules)

- **Never commit or push to `main`.** Branch per Issue, with exactly the name in the Issue: **`feature/maya-<feature>`** or **`feature/dina-<feature>`** (setup or docs work: `chore/…`, `docs/…`).
- Commit only the files for this Issue in this developer's area (never `git add -A` blindly). Message format: `<type>(<area>): <summary>`, plus `Refs #N`.
- Before the PR, run §5. Then `git push -u origin <branch>` and `gh pr create` using the template, with `Closes #N`, and **request review from the other developer**.
- **Never merge a PR yourself, never auto-merge, never force-push shared branches, never rewrite published history.** A feature is done only when it is **tested, reviewed and merged**.
- Don't create or close Issues, change labels or milestones, change repo settings or invite people unless the user explicitly asks.

## 4. Security and data rules (non-negotiable)

- **No secrets** in the repo or app binary (`--dart-define` is not secret). No API keys, service-account keys or tokens. Use git-ignored `.env` files and Firebase/Secret Manager config.
- **No real student data, no real Moodle accounts, no production credentials.** Use the Firebase Emulator Suite, a mock Moodle server and fake Noa-scenario data until Maya explicitly approves otherwise.
- **No deployment** (stores, Firebase production, hosting) without Maya's explicit approval.
- Moodle: only a **personal access token pasted by the student** (FR-2), stored encrypted server-side. **Never** a password and never `login/token.php`. Read-only.
- Don't modify security-critical files without Maya: `SECURITY.md`, `docs/security/`, `.claude/`, `.gitleaks.toml`, `osv-scanner.toml`, `.semgrep/`, `analysis_options.yaml`, `.github/`, `firestore.rules`, `functions/`, platform manifests and permissions. **Never weaken a rule, lint or scan to make a check pass.**
- Use the `ahead-security` skill for auth, tokens, student data, privacy/consent, AI, integrations and dependencies. Use `ahead-flutter-conventions` for UI, RTL, accessibility and widget tests.

## 5. Definition of done (before every PR)

```powershell
dart format .
flutter analyze        # "No issues found"
flutter test           # all pass
powershell -ExecutionPolicy Bypass -File scripts/security-scan.ps1   # Gitleaks, OSV-Scanner, analyze, Semgrep
```
- UI work: widget tests in `he` (RTL) for every PRD state of the story (normal / error / edge), plus accessibility checks (NFR-8).
- Backend work: unit tests, Firestore rules tests including **negative cross-user tests**, and emulator integration tests.
- CI (`.github/workflows/ci.yml`) must be green. The PR description lists what was run and the results, honestly.

## 6. Friday report

On Fridays, when asked, produce the report in [`docs/weekly-reports/TEMPLATE.md`](docs/weekly-reports/TEMPLATE.md) format for **both** developers: assigned feature, real completion status (`merged` / `in review` / `in progress` / `blocked` + reason), tests run and results, PR link. Get the facts from GitHub (`gh pr list`, `gh issue list --milestone …`). **Report the true status; never claim done before merge.**

## 7. Project facts

- **Stack:** Flutter 3.41.5 stable · Dart package `ahead` · temporary app ID `com.example.ahead` · Firebase (Auth, Firestore, FCM, Cloud Functions) · Android 10+ / iOS 15+ (`web/` is for local preview only, not a product target).
- **Security tools:** Gitleaks 8.30.1, OSV-Scanner 2.7.1, Semgrep CE 1.185.0 (local in WSL, CI on Linux). Dependabot alerts are on.
- **Claude project skills:** `ahead-flutter-conventions`, `ahead-security`, `authentication-patterns`, `security-hardening`, `testing-strategies`. **Agents:** `flutter-expert`, `security-auditor` (read-only), `test-architect` (read-only).
- **Not used, by decision:** Claude hooks, MCP servers and plugins in this repo. Don't add any without both developers agreeing.
