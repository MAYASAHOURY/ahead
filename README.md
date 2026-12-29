# ahead

**ahead** is a study assistant for Moodle students: a Hebrew-first, right-to-left Flutter app. It puts today's lectures, course materials and deadlines in one place and prepares the student for a lecture *before* it starts.

Course project, Kinneret College (Smart Mobile App Development with AI). **Team:** Maya Sahoury ([@MAYASAHOURY](https://github.com/MAYASAHOURY)) and Dina Nash ([@DeenaNash93](https://github.com/DeenaNash93)).

**Try it in the browser:** [mayasahoury.github.io/ahead](https://mayasahoury.github.io/ahead/), a web build of `main` with demo data only. Nothing you enter leaves your browser, and reloading the page starts over. The steps are in [Try the full flow](#try-the-full-flow).

## Sprint 01: six features

| # | Feature | Responsible | Feature PRD (Hebrew) | Pull requests |
|---|---|---|---|---|
| M1 | Sign-up, sign-in, sign-out and auth gate | **Maya Sahoury** | [M1](docs/features/M1-authentication.md) | [#34](https://github.com/MAYASAHOURY/ahead/pull/34), [#42](https://github.com/MAYASAHOURY/ahead/pull/42) |
| M2 | Moodle connection (demo), my courses, course page | **Maya Sahoury** | [M2](docs/features/M2-moodle-courses.md) | [#36](https://github.com/MAYASAHOURY/ahead/pull/36), [#42](https://github.com/MAYASAHOURY/ahead/pull/42), [#44](https://github.com/MAYASAHOURY/ahead/pull/44) |
| M3 | Settings and privacy: notification switches, disconnect, delete all data | **Maya Sahoury** | [M3](docs/features/M3-settings-privacy.md) | [#37](https://github.com/MAYASAHOURY/ahead/pull/37), [#42](https://github.com/MAYASAHOURY/ahead/pull/42) |
| D1 | "My Day" dashboard | **Dina Nash** | [D1](docs/features/D1-my-day.md) | [#39](https://github.com/MAYASAHOURY/ahead/pull/39) |
| D2 | Assignments: list, mark as submitted, undo | **Dina Nash** | [D2](docs/features/D2-assignments.md) | [#40](https://github.com/MAYASAHOURY/ahead/pull/40) |
| D3 | Lecture preparation: summary before the lecture, rating | **Dina Nash** | [D3](docs/features/D3-lecture-prep.md) | [#41](https://github.com/MAYASAHOURY/ahead/pull/41) |

Shared foundation: data contract and demo data (Maya, [#2](https://github.com/MAYASAHOURY/ahead/pull/2), [#35](https://github.com/MAYASAHOURY/ahead/pull/35)); app shell, theme, navigation and wiring (Dina, [#27](https://github.com/MAYASAHOURY/ahead/pull/27), [#38](https://github.com/MAYASAHOURY/ahead/pull/38), [#45](https://github.com/MAYASAHOURY/ahead/pull/45)). The whole-product PRD is [`docs/prd/Ahead_PRD_v1.0.pdf`](docs/prd/Ahead_PRD_v1.0.pdf).

## Run it

Requires [Flutter](https://docs.flutter.dev/get-started/install) 3.41.5 (stable). No keys, accounts or configuration files are needed.

```bash
git clone https://github.com/MAYASAHOURY/ahead.git
cd ahead
flutter pub get
flutter run              # connected Android device or emulator
flutter run -d chrome    # quick preview in the browser
```

Android and iOS are the product targets. The browser build is only for previewing. Android builds need Android SDK Platform 36; Gradle downloads the NDK on the first build.

### Try the full flow

Works the same in the [live demo](https://mayasahoury.github.io/ahead/) and in a local run.

1. **Sign up** with any made-up name, an address such as `noa@example.com` and a made-up password (8+ characters, a letter and a digit).
2. **My Day** opens with today's lectures and this week's assignments.
3. **קורסים → חיבור למודל**: enter the demo token `noa-ok`, choose courses, import, open a course and tap a lecture to see its summary. (`noa-empty` shows "no active courses"; anything else is rejected.)
4. **בית**: under **הרצאות היום**, open **מבני נתונים · הרצאה 6** to read its summary and rate it.
5. **מטלות**: mark an assignment as submitted, then undo.
6. **עוד → הגדרות ופרטיות**: switch a notification type off, disconnect Moodle, then delete all data by typing `מחק`. You are back at sign-in.

## Demo mode: what is real and what is not

Sprint 01 runs on fictional data in memory. There is no server yet.

- **Never enter a real Moodle token or a real password.** Nothing is sent or saved, but the demo does not need them.
- Accounts are not Firebase accounts, and sign-in is not secure authentication. Everything resets when the app closes or the page reloads.
- There is no connection to a real Moodle site. The courses, lectures and assignments belong to a fictional student, Noa.
- "Delete all data" clears this session's demo data only. Nothing is deleted from a server, because there isn't one.
- Lecture summaries are hand-written samples and are labelled that way. They are not AI output.
- My Day, Assignments and the lecture summaries show Noa's demo data even when Moodle is not connected. The summary's header names the course only after the courses are imported.
- Notification switches are saved, but no notifications are sent. The calendar tab is planned for a later sprint.

## Tests and checks

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
powershell -ExecutionPolicy Bypass -File scripts/security-scan.ps1   # Gitleaks, OSV-Scanner, analyze, Semgrep
```

GitHub Actions runs the same checks on every pull request and on `main`.

## Project structure

| Path | Contents |
|---|---|
| `lib/app/` | Router, navigation shell, dependency scope |
| `lib/core/` | Theme, shared widgets, Hebrew and English texts |
| `lib/domain/` | Models and repository interfaces (the data contract) |
| `lib/data/` | In-memory demo repositories behind those interfaces |
| `lib/features/` | One folder per feature |
| `docs/` | PRDs, [architecture](docs/architecture.md), [ownership](docs/OWNERSHIP.md), [roadmap](docs/ROADMAP.md) |

Working on the project: [`CONTRIBUTING.md`](CONTRIBUTING.md) · security rules: [`SECURITY.md`](SECURITY.md).
