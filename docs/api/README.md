# ahead: interface contract

With Firebase (PRD §11), the "API" between the Flutter UI and the backend has three layers. All three are owned by **Maya** and reviewed by **Dina** whenever they change.

| Layer | Where | What it defines |
|---|---|---|
| **Domain contract** (the one the UI uses) | `lib/domain/` (import `package:ahead/domain/domain.dart`) | Immutable models (PRD §11 ERD) and repository interfaces with explicit states: loading, data, empty, error, offline + last-updated |
| **Fakes** | `lib/data/fake/` (import `package:ahead/data/fake/fake.dart`); tests may use `test/fakes/fakes.dart`, which re-exports it | Deterministic fake repositories with the Noa scenario (PRD §8) for UI development and tests. They live under `lib/` so the app can **run** on fake data before Firebase exists |
| **Backend contract** | `docs/api/firestore-model.md`, `docs/api/functions.md` (created in Maya's Week 2 feature) | Firestore collections and fields, security-rule guarantees, Cloud Function callables (inputs, outputs, errors) |

## Rules

1. **Contract first, one week ahead.** An interface slice and its fakes are merged before the screen that needs them (see `docs/ROADMAP.md`). Label `contract-change`; Dina approves.
2. **Breaking changes** (renaming or removing fields or methods, changing semantics) need both developers' agreement and an Issue. Prefer additions.
3. **User scoping:** no interface method takes another user's ID. The signed-in user is implicit, and Firestore rules enforce it (NFR-5).
4. **No secrets in models:** tokens never appear in client-visible models. Connection status is exposed as `connected`, `lastSync` and `error`, never the token.
5. **Errors** are typed domain errors with Hebrew-ready, safe messages: no stack traces, no internals.
6. **Fake data only** in fakes and fixtures: the Noa persona, no real students.

## Planned slices (from `docs/ROADMAP.md`)

| Slice | Merged in | Used by |
|---|---|---|
| Auth, Connections, MyDay, Lectures/Summaries (read) | Maya, Week 1 | Dina, Weeks 2–4 |
| Lecture mode + confusion marks | Maya, Week 3 | Dina, Week 5 |
| Calendar view | Maya, Week 4 | Dina, Week 10 |
| Explanations + practice | Maya, Week 5 | Dina, Week 6 |
| Assignments | Maya, Week 6 | Dina, Week 7 |
| Settings, connection status, privacy | Maya, Week 7 | Dina, Week 8 |
| Notifications | Maya, Week 8 | Dina, Week 9 |
| Course page | Maya, Week 10 | Dina, Week 11 |

## Contract v0 (Week 1: Maya's `feature/maya-domain-contract-v0`)

**States.** Watched data is a `Snapshot<T>`; screens must handle all four cases (exhaustive `switch`):

| State | Meaning | UI (PRD) |
|---|---|---|
| `Loading` | nothing to show yet | loading state |
| `Ready(data, sync)` | data available; `sync.isOffline == true` means cached | offline bar "אין חיבור · עודכן לאחרונה ב-HH:MM" from `sync.lastUpdated` (US-2 error, NFR-13) |
| `Empty(sync)` | loaded, nothing to show | empty state |
| `Failed(error)` | failed and nothing cached | error state; message from `error.kind` (Hebrew text lives in l10n, never in the domain) |

Commands return `Result<T>` = `Ok(value)` or `Err(DomainError)`. Expected failures never throw. `DomainErrorKind`: `network`, `invalidCredentials`, `emailAlreadyInUse`, `invalidMoodleToken`, `permissionDenied`, `notFound`, `serviceUnavailable`, `cancelled`, `unknown`.

**Models** (`lib/domain/models/`, one per PRD §11 ERD entity): `AppUser`/`UserSettings`, `Connection` (**no token field**: tokens stay server-side), `Course`/`Enrollment`, `Lecture`, `CourseMaterial` (ERD `MATERIAL`), `Assignment`/`SubmissionStatus`, `LectureSummary` (3 parts + `SummaryStatus` + the user's own `myRating`), `ConfusionMark`, `Explanation`, `PracticeQuestion`, `Answer`, `AppNotification`. Plus the S-2 view model `MyDay` (`LectureCard`, `AssignmentItem`). Additions beyond the ERD are documented in each model: `Lecture.end`/`location`, `AppNotification.createdAt`/`targetId`.

**Interfaces in v0:** `AuthRepository` (FR-1), `ConnectionsRepository` (FR-2, FR-3, US-1), `MyDayRepository` (FR-4, FR-5, US-2), `LecturesRepository` (read side of S-7 + rating: FR-6, FR-7, FR-18, US-3). Next slices per the "Planned slices" table above.

**Fakes for UI work** (`NoaScenario`, all dates relative to an injectable clock):
- `FakeMyDayRepository(mode: …)`: `normal` (10:00 lecture is "next lecture", assignment due in 3 days), `emptyDay`, `offline` (cached + last updated), `failure`. `setMode()` switches it live; `notificationsEnabled: false` shows the "notifications off" banner case.
- `FakeConnectionsRepository`: Moodle token field demo inputs `noa-ok` (2 courses), `noa-empty` (no active courses); anything else is an invalid token. **The fake never stores the token.**
- `FakeAuthRepository(accounts: …, googleUser: …)`: email/password and Google; a null `googleUser` simulates "cancelled".
- `FakeLecturesRepository`: summaries in every US-3 state (ready, preparing + materials, noMaterials + no materials).
- `latency:` parameter on every fake to see loading states.

## Contract v0.1 (Sprint 01: same branch as v0, before any feature PR)

Additive only; nothing in v0 was renamed or removed.

| Addition | For | Notes |
|---|---|---|
| `CoursesRepository`: `watchMyCourses()`, `watchCoursePage(courseId)` + `CoursePage` view model | M2 (FR-2, FR-19, S-4) | Courses come **only** from a Moodle import; a course that isn't the student's → `Failed(notFound)` (NFR-5). No announcements yet |
| `AssignmentsRepository`: `watchAssignments()`, `setSubmitted(id, submitted:)` | D2 (FR-12, FR-13, US-6) | Sorted by due date. "Submitted" is the student's own mark; ahead never writes to Moodle |
| `AssignmentItem.previousDueAt` + `deadlineChanged` | D2, D1 | US-6 edge "מועד ההגשה השתנה: 12.12 ← 15.12" |
| `SettingsRepository`: `watchSettings()`, `updateSettings()`, `deleteAllData()` | M3 (FR-15, FR-17, US-7, S-10) | The UI must require typing "מחק" before `deleteAllData()`. Offline → `Err(network)` |
| `AppDependencies` (`lib/data/app_dependencies.dart`), `AppDependencies.demo()` | App shell (Dina), all features | One object with every repository. `demo()` wires the fakes to **one shared `FakeStore`**, so an import, a "submitted" mark or "delete all" shows on every screen |

**Fakes:** `FakeCoursesRepository`, `FakeAssignmentsRepository`, `FakeSettingsRepository`. `FakeConnectionsRepository` and `FakeMyDayRepository` accept an optional shared `store:`, and My Day reads "submitted" marks through `submitted:`.

**Demo-mode limits (must stay visible in the UI and README):** everything is in memory and resets on restart. "Delete all data" removes only this session's demo data; server deletion and the 24 h guarantee (NFR-6) come with the Firebase backend. There is no real authentication and no real Moodle.

## Contract v0.3 (lecture cycle: Maya's `feature/maya-lecture-cycle-contracts`)

Additive only. **Everything below runs on mock data in memory: no Firebase, no real Moodle, no LLM, no FCM.** Shared by Maya (logic) and Dina (UI); the exact signatures are frozen for the 27.12 session.

New `DomainErrorKind`s: `invalidInput` (a slide outside the deck, an answer option that doesn't exist, retrying something that didn't fail) and `undoExpired` (undo after 10 s).

| Addition | For | Notes |
|---|---|---|
| `LectureModeRepository`: `watchLiveLecture()`, `markConfusion(lectureId:, slide:)`, `undoMark(markId)`, `watchMarks(lectureId)` + `LiveLecture`, `TrackedMark`, `MarkReceipt`, `MarkSync`, `markUndoWindow` | S-8 (FR-8, FR-9, US-4, NFR-2, NFR-9) | No lecture now → `Empty`. Marking never fails with `network`: offline marks are `pending` and sent later. Same lecture + slide within 10 s → `duplicate: true`, no new mark. Undo after 10 s → `undoExpired`. Another user's mark → `notFound` |
| `PracticeRepository`: `watchExplanations(lectureId)`, `retryExplanation(markId)`, `rateExplanation(id, rating)`, `watchPractice(explanationId)`, `answer(questionId:, option:)` + `ExplanationStatus`, `ExplanationItem`, `AnswerFeedback` | S-9 (FR-10, FR-11, FR-18, US-5) | One item per mark, by slide; no marks → `Empty`. Exactly 3 questions per ready explanation. The first answer is final; asking again returns the same feedback. `PracticeQuestion.correct` must not be shown before an answer. Demo texts are hand-written (`NoaPracticeContent`), **not AI output**; the UI still labels explanations as AI-generated, as the product will be |
| `NotificationsRepository`: `watchNotifications()`, `watchUnreadCount()`, `markRead(id)`, `markAllRead()` (existing `AppNotification`) | S-6 (FR-14, FR-15, FR-16, US-5) | Newest first; none → `Empty`. `targetId`: a lecture id for `explanationReady`/`summaryReady`, an assignment id for `assignmentDue`/`moodleChange`. The UI builds the title from `type` (l10n); `text` is a detail line. Types turned off in settings are not listed. **In-app only in the demo: no FCM, no system notifications** |
| `AppDependencies`: `lectureMode`, `practice`, `notifications` | Dina's S-8, S-9, S-6 screens | Optional constructor parameters (hand-built dependencies in tests keep working). `demo()` wires them to the shared `FakeStore`, so a mark shows up in practice and in notifications; "delete all data" clears them |

**Widget keys** agreed for the shared flow test (`ValueKey<String>`): `my-day.open-lecture-mode`, `lecture-mode.mark-button`, `lecture-mode.slide-picker`, `lecture-mode.undo`, `lecture-mode.open-practice`, `practice.explanation.<markId>`, `practice.option.<questionId>.<index>`, `practice.retry`, `notifications.open`, `notifications.item.<id>`, `notifications.mark-all-read`, `notifications.badge`.

Added in the review of #49 (29.12): `practice.rate.up`, `practice.rate.down`, `practice.next`, `lecture-mode.slide-prev`, `lecture-mode.slide-next`, `notifications.permission-banner`. "End lecture" on S-8 is navigation only and uses `lecture-mode.open-practice`; the contract has no "end" action.

**Demo-mode limits:** lecture 6 of Data Structures counts as live at any hour in `demo()`; marks, explanations, answers and read state are in memory per demo account and reset on restart.
