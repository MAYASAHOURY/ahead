# Contributing to ahead

Maya and Dina each work on their own computer, Claude Code session and feature branch, and push to `MAYASAHOURY/ahead` through separate Pull Requests. Claude sessions follow the same rules from [`CLAUDE.md`](CLAUDE.md).

## One-time setup (each developer)

1. Install Flutter **3.41.5** (stable), Git and the GitHub CLI, then sign in with `gh auth login`.
2. `gh repo clone MAYASAHOURY/ahead` into its own folder, then run `flutter pub get`.
3. Optional local security tools (CI always runs them): Gitleaks 8.30.1, OSV-Scanner 2.7.1, and Semgrep CE 1.185.0 in WSL/Linux. See `SECURITY.md`.
4. Firebase Emulator Suite: setup instructions arrive with Maya's Week 2 feature.

## The weekly cycle

| When | Maya | Dina |
|---|---|---|
| Start of week | Sync (see below); open this week's `owner:maya` Issue; branch `feature/maya-<feature>`; **merge any contract slice Dina needs next week by Tuesday** | Sync; open this week's `owner:dina` Issue; branch `feature/dina-<feature>`; review Maya's contract PRs |
| During the week | Build, test, push the branch; open the PR early as a **draft** if you want feedback | Same |
| Thursday–Friday | Mark the PR ready, request Dina's review, review Dina's PR | Mark the PR ready, request Maya's review, review Maya's PR |
| Friday | Merge only **approved + green** PRs; write the weekly report (`docs/weekly-reports/`) | Same |

**Sync before every task:** `git status` → `git fetch origin --prune` → `gh pr list --state merged --limit 10` → read upstream changes to `lib/domain/`, `test/fakes/`, `pubspec.yaml` and shared widgets → `git switch main && git pull --ff-only` → update your branch. Report conflicts before continuing.

## Rules

- **Branches:** `feature/maya-<feature>` / `feature/dina-<feature>` exactly as named in the Issue. Never work on `main`.
- **Commits:** `<type>(<area>): <summary>` + `Refs #N`. Only your Issue's files.
- **PRs:** template filled in, `Closes #N`, review requested from the other developer, CI green.
- **Merging:** squash-merge only, **after an approving review**, by the PR author. Never merge your own unreviewed PR. The repo is set to delete merged branches.
- **Done** = tested + reviewed + merged. Unfinished or insecure work is reported as such on Friday, never merged to hit the date.

## Changes that need both developers

- `lib/domain/` and `test/fakes/` (the contract): label `contract-change`.
- `pubspec.yaml` dependencies: say why; OSV-Scanner must stay clean.
- `docs/PRD.md`, `docs/prd/`, `docs/ROADMAP.md`, `scripts/github/backlog.json`, `docs/OWNERSHIP.md`, `CLAUDE.md`, `CONTRIBUTING.md`.

## Never

Push to `main` · force-push shared branches · merge without review · commit secrets, `.env` files, service-account keys, real student data or production credentials · connect real Moodle accounts before Maya approves · weaken lints, scanners or security rules · deploy anything before Maya approves.
