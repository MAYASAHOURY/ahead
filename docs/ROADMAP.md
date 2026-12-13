# ahead: MVP weekly roadmap

> Generated from `scripts/github/backlog.json` by `scripts/github/render_roadmap.py`. **Edit the JSON, not this file.**

**Rule:** every Friday delivers exactly **two** features: **one by Maya, one by Dina**, each on its own branch and PR. A feature counts as delivered only when it is **tested, reviewed by the other developer, and merged into `main`**. Blocked or unfinished work is reported as such and never merged to meet the deadline.

**Parallel work:** Maya owns `lib/domain` (interfaces) and delivers each interface slice, with fakes in `test/fakes`, **at least one week before** Dina's screen needs it. Dina builds against the fakes; when Maya's real implementation is merged, Maya wires it into the providers and Dina verifies the screen with real (emulator) data.

**People:** Maya Sahoury (`@MAYASAHOURY`): Security, authentication infrastructure, backend, database, API contracts, integrations, AI service infrastructure. Dina Nash (`@DeenaNash93`): Flutter UI, navigation and design system, dashboard (My Day), calendar UI, course screens, lecture-preparation UI.

## Overview

| Week | Friday | Maya (backend / security / integrations) | Dina (Flutter UI) |
|---|---|---|---|
| 1 | 2026-12-11 | Domain contract v0: models, repository interfaces and Noa-scenario fakes<br>`feature/maya-domain-contract-v0` | App shell: Hebrew RTL, Material 3 theme, navigation and core design-system widgets<br>`feature/dina-app-shell-design-system` |
| 2 | 2026-12-18 | Firebase foundation: Firestore data model, per-user security rules, emulators<br>`feature/maya-firebase-foundation` | S-2 My Day dashboard on fake data<br>`feature/dina-my-day-dashboard` |
| 3 | 2026-12-25 | Authentication: email/password and Google sign-in (Firebase Auth)<br>`feature/maya-auth-firebase` | S-1 Sign-in and connect-systems UI (email, Google, Moodle token, course selection, calendar)<br>`feature/dina-signin-connect-ui` |
| 4 | 2027-01-01 | Moodle connection: token validation, encrypted storage, course import (mock Moodle only)<br>`feature/maya-moodle-connection` | S-7 Pre-lecture summary UI with rating<br>`feature/dina-pre-lecture-summary-ui` |
| 5 | 2027-01-08 | Google Calendar read-only connection and hourly/pull-to-refresh sync with device cache<br>`feature/maya-calendar-sync` | S-8 Lecture mode UI: 'לא הבנתי' button, slide picker, undo<br>`feature/dina-lecture-mode-ui` |
| 6 | 2027-01-15 | AI service infrastructure: pre-lecture summary pipeline<br>`feature/maya-ai-summary-service` | S-9 Explanation and practice UI: 3 questions with instant feedback<br>`feature/dina-explanation-practice-ui` |
| 7 | 2027-01-22 | Confusion marks sync (offline queue) and explanation + practice generation<br>`feature/maya-marks-explanations` | S-5 Assignments list: sort by due date, mark submitted<br>`feature/dina-assignments-ui` |
| 8 | 2027-01-29 | Assignment status, deadline reminders, per-type notification settings and Moodle change detection (FCM)<br>`feature/maya-reminders-notifications` | S-10 Settings and privacy UI: connections, notification toggles, delete all data<br>`feature/dina-settings-privacy-ui` |
| 9 | 2027-02-05 | Disconnect and delete-all-data backend (≤24 h), ratings storage, MVP security review<br>`feature/maya-delete-data-privacy` | S-6 Notifications center UI<br>`feature/dina-notifications-center-ui` |
| 10 | 2027-02-12 | Course page data and Wi-Fi prefetch of today's and tomorrow's summaries<br>`feature/maya-course-data-prefetch` | S-3 Calendar UI: day and week views of lectures, assignments and exams<br>`feature/dina-calendar-ui` |
| 11 | 2027-02-19 | MVP hardening: end-to-end acceptance tests, pilot readiness and test report<br>`feature/maya-mvp-hardening-test-report` | S-4 Course page UI: materials, announcements, lectures with summaries<br>`feature/dina-course-page-ui` |

## PRD coverage

MVP = FR-1…FR-19 + NFR-1…NFR-14 (PRD §7–§8, §13). FR-20 (busy-week marker) is optional inside Dina's Week 10 calendar feature. FR-21 (audio summary) and FR-22 (lecture alarm) are **Could**: not scheduled; candidates if time remains after Week 11.

## Details per Friday

### Week 1: Friday 2026-12-11

#### Maya: Domain contract v0: models, repository interfaces and Noa-scenario fakes
- **Branch:** `feature/maya-domain-contract-v0` · **Priority:** Must · **Area:** contract · **contract-change**
- **PRD:** §11 ERD (USER, CONNECTION, COURSE/ENROLLMENT, LECTURE, MATERIAL, ASSIGNMENT/SUBMISSION_STATUS, SUMMARY, CONFUSION_MARK, EXPLANATION, PRACTICE_QUESTION/ANSWER, NOTIFICATION); FR-1–FR-5; §9 US-1, US-2
- **Goal:** Give Dina a stable, typed contract plus fake data so every UI feature can be built in parallel before the backend exists.
- **Scope:** In: lib/domain/models (immutable, ERD fields), repository interfaces for Auth, Connections, MyDay (FR-4), Lectures/Summaries (read side); test/fakes with deterministic Noa-scenario fixtures (PRD §8 / US-2); docs/api/README.md updated with the Firebase contract approach. Out: Firebase, real data.
- **Acceptance:**
  - Models match PRD §11 ERD fields
  - Interfaces return results with explicit loading/empty/error/offline states (US-2 error/edge cases)
  - Fakes reproduce US-2: lecture at 10:00 as 'next lecture', assignment in 3 days in 'upcoming', empty day, offline 'last updated HH:MM'
  - Dina reviewed and approved the interfaces (label contract-change)
- **Depends on:** None. Unblocks Dina W2 (My Day) and W3 (Sign-in UI).
- **Security:** Models contain no secrets; token fields are never part of client-visible models; fake data only (no real names/emails beyond the Noa persona).
- **Tests:** Unit tests for model equality/serialization and for each fake repository; flutter analyze clean.
- **Deliverables:** lib/domain/**, test/fakes/**, unit tests, docs/api/README.md update, PR.

#### Dina: App shell: Hebrew RTL, Material 3 theme, navigation and core design-system widgets
- **Branch:** `feature/dina-app-shell-design-system` · **Priority:** Must · **Area:** frontend
- **PRD:** NFR-8 (accessibility), NFR-12 (Hebrew RTL, ≤2 taps from My Day); §10 navigation (S-1…S-10), Wireframe bottom bar (בית · לוח · קורסים · מטלות · עוד)
- **Goal:** A runnable app skeleton in Hebrew RTL with navigation to every screen, so later screens just plug in.
- **Scope:** In: flutter_localizations + gen-l10n (he default), RTL; Material 3 theme from a seed in lib/core/theme; go_router with bottom navigation (Home, Calendar, Courses, Assignments, More) + routes for S-1…S-10 as placeholders; core widgets in lib/core/widgets (card, primary/secondary button, list tile, section header, empty/loading/error/offline states, 'AI-generated' label). Out: real screen content, data.
- **Acceptance:**
  - App launches in Hebrew, RTL, on an Android emulator
  - All 10 screen routes reachable; each main action ≤2 taps from Home (NFR-12)
  - Widgets use theme tokens only; tap targets ≥48dp; Hebrew Semantics labels (NFR-8)
  - Text scale 200% without clipping on core widgets (NFR-8)
- **Depends on:** None.
- **Security:** No network calls, no secrets; follows ahead-flutter-conventions.
- **Tests:** Widget tests pumping the shell in `he` (direction, tabs, navigation); golden tests for core widgets in `he`; accessibility guideline checks (tap target, labeled tap target, text contrast).
- **Deliverables:** lib/app/**, lib/core/theme/**, lib/core/widgets/**, lib/core/l10n/**, tests, screenshots in PR.

### Week 2: Friday 2026-12-18

#### Maya: Firebase foundation: Firestore data model, per-user security rules, emulators
- **Branch:** `feature/maya-firebase-foundation` · **Priority:** Must · **Area:** database
- **PRD:** §11 (Firebase Auth/Firestore/FCM/Functions, ERD); NFR-4, NFR-5; §14 budget (free tiers)
- **Goal:** A secure backend skeleton where each user can only ever reach their own data.
- **Scope:** In: Firebase project (created by Maya in the console, dev only), FlutterFire wiring, Firestore collections per ERD, security rules default-deny + per-user access (NFR-5), shared-per-course SUMMARY read rules, Firebase Emulator Suite for local dev/tests, rules tests in CI. Out: production project, real users.
- **Acceptance:**
  - Rules deny all by default; user A cannot read/write user B's documents (tested)
  - Course-shared SUMMARY readable only by enrolled users
  - App starts against the emulator
  - No secrets committed (Firebase config handled per SECURITY.md)
- **Depends on:** W1 domain contract.
- **Security:** Default-deny rules; no service-account keys in git; Gitleaks clean; App Check considered (decision recorded).
- **Tests:** Firestore rules unit tests (allow/deny matrix incl. negative cross-user cases) running against the emulator in CI.
- **Deliverables:** firebase.json, firestore.rules, firestore.indexes.json, rules tests, docs/architecture.md update, PR.

#### Dina: S-2 My Day dashboard on fake data
- **Branch:** `feature/dina-my-day-dashboard` · **Priority:** Must · **Area:** frontend
- **PRD:** FR-4, FR-12 (upcoming list), FR-16 (change banner); US-2 (normal / offline / empty day); NFR-1, NFR-12, NFR-13 (offline bar); Wireframe S-2
- **Goal:** One screen showing next lecture, today's lectures, assignments for the next 7 days and new notifications.
- **Scope:** In: lib/features/my_day presentation + state using the MyDay repository interface with fakes; 'next lecture' card with 'read summary'; upcoming assignments; today list; change/notification banner; notifications-off banner (US-6 error case); offline bar 'no connection · last updated HH:MM'; pull-to-refresh hook. Out: real sync.
- **Acceptance:**
  - US-2 normal: 10:00 lecture shown as 'next lecture', 3-day assignment in 'upcoming'
  - US-2 error: offline shows cached data + 'last updated HH:MM'
  - US-2 edge: empty day shows 'אין היום הרצאות. המטלה הבאה: …'
  - Navigates to S-3/S-4/S-5/S-6/S-7/S-9 routes
- **Depends on:** W1 shell (Dina), W1 domain contract + fakes (Maya).
- **Security:** Displays only the signed-in user's data via the interface; no logging of personal data.
- **Tests:** Widget tests for the three US-2 cases in `he`; golden test; accessibility checks; text scale 200%.
- **Deliverables:** lib/features/my_day/**, tests, screenshots in PR.

### Week 3: Friday 2026-12-25

#### Maya: Authentication: email/password and Google sign-in (Firebase Auth)
- **Branch:** `feature/maya-auth-firebase` · **Priority:** Must · **Area:** security
- **PRD:** FR-1; NFR-4, NFR-5, NFR-11; §4 single user type
- **Goal:** Real sign-up, sign-in and sign-out behind the AuthRepository interface.
- **Scope:** In: Firebase Auth email/password + Google sign-in (system browser / native flow, no WebView), AuthRepository implementation in lib/data, user profile document creation, sign-out clears local secure storage; lecture-mode/marks interfaces added to the contract for W5. Out: Moodle/calendar connection.
- **Acceptance:**
  - Sign up, sign in, sign out work against the emulator
  - Wrong password / existing account / network errors mapped to clear domain errors
  - New USER document created only for the signed-in uid (rules enforce)
  - Contract slice for lecture mode + confusion marks merged (contract-change, Dina approved)
- **Depends on:** W2 Firebase foundation.
- **Security:** No credentials logged; tokens only in Firebase SDK / flutter_secure_storage; password rules per Firebase; negative tests for cross-user access; /security-review run.
- **Tests:** Unit tests for AuthRepository error mapping; integration test against Auth emulator; rules tests for USER creation.
- **Deliverables:** lib/data/auth/**, lib/services/**, contract additions, tests, PR.

#### Dina: S-1 Sign-in and connect-systems UI (email, Google, Moodle token, course selection, calendar)
- **Branch:** `feature/dina-signin-connect-ui` · **Priority:** Must · **Area:** frontend
- **PRD:** FR-1, FR-2, FR-3; US-1 (valid / invalid token / no courses); NFR-11 (≤3 min to My Day); Wireframe S-1; §14 risk 'students fear giving access'
- **Goal:** A clear onboarding flow from sign-in to My Day, explaining read-only access before asking for it.
- **Scope:** In: sign-in/up form, 'continue with Google', Moodle token field with 'how do I get a token?' help, course multi-select, calendar connect (read-only), permission explanations; all US-1 states, using Auth/Connections interfaces with fakes. Out: real auth/Moodle calls.
- **Acceptance:**
  - US-1 normal: valid token shows course list within the flow; selection leads to My Day
  - US-1 error: invalid/expired token shows 'הטוקן לא תקין' + help link, nothing saved
  - US-1 edge: no active courses shows message + refresh
  - No Moodle password field anywhere; token field obscured and never logged
- **Depends on:** W1 shell + contract; integrates with Maya W3 (auth) and W4 (Moodle) by provider switch later.
- **Security:** Token input obscured, not persisted by UI, not in analytics/logs; read-only explanation shown before connect.
- **Tests:** Widget tests for every US-1 case in `he`; form validation tests; accessibility checks.
- **Deliverables:** lib/features/onboarding/**, tests, screenshots in PR.

### Week 4: Friday 2027-01-01

#### Maya: Moodle connection: token validation, encrypted storage, course import (mock Moodle only)
- **Branch:** `feature/maya-moodle-connection` · **Priority:** Must · **Area:** integrations · **contract-change**
- **PRD:** FR-2; US-1 (all cases, ≤30 s); NFR-4 (token encrypted, never the password); §11 Moodle Web Services; §14 risk (college blocks tokens → iCal fallback); Open question 1
- **Goal:** Connect a Moodle account with a personal token and import the chosen courses, without ever touching a password.
- **Scope:** In: Cloud Function that validates a pasted token against a **mock Moodle Web Services server** (fixtures), stores tokenEncrypted server-side only, lists current-semester courses, saves ENROLLMENT for selected courses; ConnectionsRepository implementation. Out: real Moodle accounts (not allowed yet), writing to Moodle. Also: contract slice for Dina's Week 10 — Calendar view interface (lectures, assignments, exams by day/week) in lib/domain + fakes in test/fakes (label contract-change, Dina reviews).
- **Acceptance:**
  - Valid token → course list in ≤30 s (mock); invalid/expired → error, nothing stored
  - Token never returned to the client after saving; stored encrypted
  - Only read-only WS functions are called
  - Fallback plan (iCal) documented for Open question 1
  - Contract slice for Dina's Week 10 merged early in the week (by Tuesday) with fakes
- **Depends on:** W3 auth.
- **Security:** Token encrypted at rest (key not in repo), never logged, never in URLs; Semgrep rule ahead-moodle-password-login stays green; threat note added to docs/security.
- **Tests:** Function unit tests with mock Moodle (valid, invalid, expired, no courses); rules tests for CONNECTION; negative cross-user tests.
- **Deliverables:** functions/**, lib/data/connections/**, mock Moodle fixtures, tests, PR.

#### Dina: S-7 Pre-lecture summary UI with rating
- **Branch:** `feature/dina-pre-lecture-summary-ui` · **Priority:** Must · **Area:** frontend
- **PRD:** FR-6, FR-7, FR-18; US-3 (normal / AI unavailable / no materials); §11 AI component ('AI-generated, may contain errors' + link to source); Wireframe S-7
- **Goal:** Students read the 3-part summary (previous · today · link) before the lecture.
- **Scope:** In: lib/features/lecture_summary presentation: three sections, 'AI-generated' label, original-materials link, 👍/👎 rating, 'start lecture mode' button; states 'summary in preparation' (with materials list), 'summary unavailable' (+ link), 'no materials yet', partial summary. Uses Summaries interface with fakes. Out: generation.
- **Acceptance:**
  - US-3 normal: three parts + rating buttons
  - US-3 error: 'הסיכום בהכנה' + original materials list
  - US-3 edge: 'אין עדיין חומרים להרצאה הזו', no invented content
  - Rating calls the repository once per summary
- **Depends on:** W1 shell + contract (Summaries read side).
- **Security:** AI text rendered as plain text (no HTML/markdown injection); external links open in the system browser.
- **Tests:** Widget tests for each US-3 state in `he`; golden test; accessibility checks.
- **Deliverables:** lib/features/lecture_summary/**, tests, screenshots in PR.

### Week 5: Friday 2027-01-08

#### Maya: Google Calendar read-only connection and hourly/pull-to-refresh sync with device cache
- **Branch:** `feature/maya-calendar-sync` · **Priority:** Must · **Area:** integrations · **contract-change**
- **PRD:** FR-3, FR-5, FR-4 (data); NFR-1, NFR-10, NFR-13; §11 Google Calendar API (OAuth, read-only), fallback 'add lecture times manually'
- **Goal:** Lecture times and course data stay fresh automatically and are available offline.
- **Scope:** In: Google OAuth with calendar.readonly (no other scopes), disconnect revokes; scheduled sync every hour + on pull-to-refresh (mock Moodle + test calendar); MyDay data assembly; on-device cache with 'last updated' timestamp; real MyDayRepository implementation. Out: email, writing to calendars. Also: contract slice for Dina's Week 6 — Explanations + practice interfaces (explanation, 3 questions, answers, rating) in lib/domain + fakes in test/fakes (label contract-change, Dina reviews).
- **Acceptance:**
  - Only calendar.readonly requested
  - Sync runs hourly and on refresh; failures keep cached data and show last-updated time (NFR-10)
  - My Day loads from cache in ≤2 s (NFR-1) on a mid-range emulator
  - Disconnect revokes the token and deletes calendar data
  - Contract slice for Dina's Week 6 merged early in the week (by Tuesday) with fakes
- **Depends on:** W4 Moodle connection; W2 My Day UI switches from fakes to the real repository.
- **Security:** OAuth with PKCE; tokens encrypted server-side; cache contains no tokens; negative cross-user tests.
- **Tests:** Unit tests for sync/merge logic; emulator integration tests; offline cache tests; rules tests.
- **Deliverables:** functions/sync/**, lib/data/my_day/**, lib/data/cache/**, tests, PR.

#### Dina: S-8 Lecture mode UI: 'לא הבנתי' button, slide picker, undo
- **Branch:** `feature/dina-lecture-mode-ui` · **Priority:** Must · **Area:** frontend
- **PRD:** FR-8, FR-9; US-4 (normal / no connection / double tap); NFR-2 (≤0.5 s confirmation), NFR-9; Wireframe S-8; Open question 4 (manual slide selection)
- **Goal:** One tap marks the confusing moment without disturbing the lecture.
- **Scope:** In: lib/features/lecture_mode presentation: lecture header, slide picker (◀ n ▶), large 'לא הבנתי' button, 10-second 'בטל' undo, list 'סימנת N רגעים', offline 'saved, will sync' indicator, 'end lecture'. Uses ConfusionMarks interface (W3 contract) with fakes. Out: persistence/sync (Maya W7).
- **Acceptance:**
  - US-4 normal: mark saved with slide + time, appears in the list
  - US-4 edge: two taps on the same slide within 10 s → one mark; undo within 10 s works
  - Confirmation shown ≤0.5 s even offline (NFR-2)
  - Button ≥48dp, one-handed, screen-reader label
- **Depends on:** W3 contract slice (lecture mode/marks).
- **Security:** No personal data in marks beyond slide/time; nothing logged.
- **Tests:** Widget tests for normal, double-tap, undo, offline; timing test for confirmation; accessibility checks.
- **Deliverables:** lib/features/lecture_mode/**, tests, screenshots in PR.

### Week 6: Friday 2027-01-15

#### Maya: AI service infrastructure: pre-lecture summary pipeline
- **Branch:** `feature/maya-ai-summary-service` · **Priority:** Must · **Area:** integrations · **contract-change**
- **PRD:** FR-6, FR-7; US-3; §9 process diagram (12 h before, retry every 30 min up to 6, 3-field JSON ≤200 words each); §11 AI component; NFR-7; §14 risks (quota → one shared summary per lecture, cache); Open questions 2, 3, 6
- **Goal:** Each lecture gets a validated 3-part AI summary at least 12 hours before it starts, or a clear 'unavailable' state.
- **Scope:** In: AI provider decision (Open question 2) recorded as an ADR; Cloud Function scheduled per lecture; text extraction from materials; prompt with course materials only; strict JSON validation (previous/today/link); retry ×6 every 30 min; shared SUMMARY per lecture; 'summary ready' notification hook; real SummariesRepository. Out: audio summary (FR-21 Could). Also: contract slice for Dina's Week 7 — Assignments interface (list, submitted toggle, changed deadline) in lib/domain + fakes in test/fakes (label contract-change, Dina reviews).
- **Acceptance:**
  - Invalid/missing-field responses rejected and retried; after 6 failures status = unavailable
  - No lecture materials → no summary generated ('no materials' state)
  - Requests contain course material only, no student identifiers (NFR-7)
  - API key only in Functions secrets; app never calls the AI provider
  - Contract slice for Dina's Week 7 merged early in the week (by Tuesday) with fakes
- **Depends on:** W4 Moodle materials (mock), W2 Firestore model; W4 Dina S-7 UI switches to the real repository.
- **Security:** AI key in Secret Manager; output treated as untrusted text; quota limits; consent rules per SECURITY.md; use the claude-api skill if Claude is chosen.
- **Tests:** Unit tests for validation/retry state machine with a fake AI client; prompt PII test (no uid/email/name in payload); emulator integration test.
- **Deliverables:** functions/ai/**, docs/adr/0002-ai-provider.md, lib/data/summaries/**, tests, PR.

#### Dina: S-9 Explanation and practice UI: 3 questions with instant feedback
- **Branch:** `feature/dina-explanation-practice-ui` · **Priority:** Must · **Area:** frontend
- **PRD:** FR-10, FR-11, FR-18; US-5 (normal / AI failed / nothing marked); §11 AI component (<2 valid questions → explanation only); Wireframe S-9
- **Goal:** Close the comprehension gap the same day: read the explanation, answer 3 questions, get immediate feedback.
- **Scope:** In: lib/features/practice presentation: explanation per marked slide, question 1/3 flow with 4 options, immediate correct/incorrect feedback with short explanation, 'next question', rating 👍/👎, 'נסי שוב' error state with link to the original slide, explanation-only state when <2 questions. Uses Explanations/Practice interfaces with fakes. Out: generation.
- **Acceptance:**
  - US-5 normal: explanation + 3 questions with instant feedback
  - US-5 error: 'לא הצלחנו להכין הסבר' + retry + slide link
  - Fewer than 2 valid questions → explanation only
  - AI-generated label on explanation and questions
- **Depends on:** Contract slice for explanations/practice (Maya's Week 5 feature).
- **Security:** Plain-text rendering of AI output; no answers sent anywhere except via the repository.
- **Tests:** Widget tests for each US-5 state and feedback logic in `he`; accessibility checks.
- **Deliverables:** lib/features/practice/**, tests, screenshots in PR.

### Week 7: Friday 2027-01-22

#### Maya: Confusion marks sync (offline queue) and explanation + practice generation
- **Branch:** `feature/maya-marks-explanations` · **Priority:** Must · **Area:** backend · **contract-change**
- **PRD:** FR-9 (data), FR-10, FR-11; US-4 error case, US-5; NFR-3 (≤15 min), NFR-9 (no mark lost); §11 AI component (≤250 words, 3×4-option questions)
- **Goal:** No 'לא הבנתי' mark is ever lost, and explanations + practice arrive within 15 minutes after the lecture.
- **Scope:** In: local persistent queue for marks with retry on reconnect; dedupe (same slide within 10 s); Cloud Function after lecture end generating explanation (≤250 words from slide + two previous slides) and 3 validated questions; 'explanation ready' notification hook; real repositories. Out: notification delivery (W8). Also: contract slice for Dina's Week 8 — Settings, connections-status and privacy (delete-all-data) interfaces in lib/domain + fakes in test/fakes (label contract-change, Dina reviews).
- **Acceptance:**
  - Marks made offline are delivered after reconnect (tested), no duplicates
  - Explanation + questions ready ≤15 min after lecture end in 95% of emulator runs
  - Invalid questions dropped; <2 valid → explanation only
  - No student identifiers sent to AI
  - Contract slice for Dina's Week 8 merged early in the week (by Tuesday) with fakes
- **Depends on:** W6 AI service; W5 Dina S-8 and W6 S-9 switch to real repositories.
- **Security:** Per-user rules on CONFUSION_MARK/EXPLANATION/ANSWER; negative cross-user tests; no answer-key leakage before answering is acceptable (practice), but no assignment solutions.
- **Tests:** Offline-queue tests; dedupe tests; generation validation tests with fake AI; rules tests.
- **Deliverables:** lib/data/marks/**, functions/explanations/**, tests, PR.

#### Dina: S-5 Assignments list: sort by due date, mark submitted
- **Branch:** `feature/dina-assignments-ui` · **Priority:** Must · **Area:** frontend
- **PRD:** FR-12, FR-13, FR-16 (changed deadline display); US-6 (normal / notifications off / deadline moved); NFR-13 (mark submitted offline)
- **Goal:** All assignments from all courses in one list, sorted by due date, with 'submitted' toggling.
- **Scope:** In: lib/features/assignments presentation: grouped/sorted list, due-in labels, 'submitted' toggle with undo, 'open in Moodle' (system browser), changed-deadline indicator '12.12 ← 15.12', notifications-off banner. Uses Assignments interface with fakes. Out: reminders (Maya W8).
- **Acceptance:**
  - Sorted by due date across courses (FR-12)
  - Mark/unmark submitted works, also offline with sync indicator (FR-13, NFR-13)
  - Moved deadline shows old → new date (US-6 edge)
  - Reachable from My Day in ≤2 taps
- **Depends on:** Contract slice for assignments (Maya's Week 6 feature).
- **Security:** Opens Moodle links only in the system browser; no write-back to Moodle (read-only product rule).
- **Tests:** Widget tests for sorting, toggling, offline toggle, moved deadline in `he`; accessibility checks.
- **Deliverables:** lib/features/assignments/**, tests, screenshots in PR.

### Week 8: Friday 2027-01-29

#### Maya: Assignment status, deadline reminders, per-type notification settings and Moodle change detection (FCM)
- **Branch:** `feature/maya-reminders-notifications` · **Priority:** Must · **Area:** backend · **contract-change**
- **PRD:** FR-12, FR-13 (data), FR-14 (48 h + 3 h), FR-15, FR-16 (Should); US-6; §12 notifications permission
- **Goal:** Students never miss a deadline and learn about silent Moodle changes.
- **Scope:** In: SUBMISSION_STATUS persistence; scheduled reminders 48 h and 3 h before due for not-submitted assignments; per-type toggles (assignments, summary ready, Moodle changes); diff-based change detection on sync (deadline moved, file updated, new announcement) with 'what changed'; FCM delivery; NOTIFICATION records. Out: email. Also: contract slice for Dina's Week 9 — Notifications interface (list, read state, deep-link target, what-changed) in lib/domain + fakes in test/fakes (label contract-change, Dina reviews).
- **Acceptance:**
  - Reminders fire at 48 h and 3 h only when not submitted; rescheduled when the deadline moves
  - Disabled types are never sent
  - Change notification text shows old → new
  - Works with notification permission denied (banner path)
  - Contract slice for Dina's Week 9 merged early in the week (by Tuesday) with fakes
- **Depends on:** W5 sync; W7 Dina S-5 switches to the real repository.
- **Security:** Notification payloads contain no tokens and minimal personal data; per-user rules on NOTIFICATION; negative tests.
- **Tests:** Scheduler tests with fake clock; diff tests (before/after fixtures); FCM payload tests; rules tests.
- **Deliverables:** functions/notifications/**, lib/data/assignments/**, tests, PR.

#### Dina: S-10 Settings and privacy UI: connections, notification toggles, delete all data
- **Branch:** `feature/dina-settings-privacy-ui` · **Priority:** Must · **Area:** frontend
- **PRD:** FR-3 (disconnect), FR-15, FR-17; US-7 (normal / offline / mistaken tap → type 'מחק'); NFR-6; Wireframe S-10
- **Goal:** Students control their connections, notifications and data.
- **Scope:** In: lib/features/settings presentation: connection status + disconnect per system, per-type notification toggles, 'access: read-only' privacy section, 'delete all my data' with confirmation by typing 'מחק', offline pending-deletion state, return to S-1 after deletion. Uses Settings/Connections/Privacy interfaces with fakes. Out: backend deletion (Maya W9).
- **Acceptance:**
  - US-7 normal: confirm → user returned to sign-in
  - US-7 error: offline shows 'המחיקה תושלם כשהחיבור יחזור'
  - US-7 edge: deletion requires typing 'מחק'
  - Toggles reflect and update FR-15 settings
- **Depends on:** Contract slice for settings/privacy (Maya's Week 7 feature).
- **Security:** Destructive action needs explicit confirmation; privacy copy reviewed by Maya.
- **Tests:** Widget tests for every US-7 case and toggles in `he`; accessibility checks.
- **Deliverables:** lib/features/settings/**, tests, screenshots in PR.

### Week 9: Friday 2027-02-05

#### Maya: Disconnect and delete-all-data backend (≤24 h), ratings storage, MVP security review
- **Branch:** `feature/maya-delete-data-privacy` · **Priority:** Must · **Area:** security
- **PRD:** FR-17, FR-18 (data), FR-3 (disconnect); US-7; NFR-6 (deletion within 24 h, no sharing); NFR-4/5; docs/security/masvs-checklist.md
- **Goal:** Deleting really deletes everything, and the MVP passes a security review.
- **Scope:** In: callable function that revokes Moodle/Google tokens, deletes all user documents, Auth account and device data within 24 h, queued when offline; ratings (👍/👎) storage with 👎 flagging for review; full MASVS L1 pass + /security-review over the MVP; scan-log update. Out: data export (not in PRD).
- **Acceptance:**
  - After deletion no document with the uid remains (tested on emulator)
  - Tokens revoked at the provider (mock) before deletion
  - Ratings stored per user; 👎 flags the item
  - MASVS checklist rows updated with evidence; no open high findings
- **Depends on:** W8 Dina S-10 switches to the real repository.
- **Security:** Re-authentication before deletion; audit log without personal data; negative tests.
- **Tests:** Deletion integration test over all collections; offline-queued deletion test; ratings rules tests.
- **Deliverables:** functions/privacy/**, lib/data/privacy/**, docs/security updates, tests, PR.

#### Dina: S-6 Notifications center UI
- **Branch:** `feature/dina-notifications-center-ui` · **Priority:** Must · **Area:** frontend
- **PRD:** FR-14, FR-16 (display), FR-15; US-6; §10 S-6 (open → relevant screen, mark read)
- **Goal:** See what's new and what changed, and jump to the relevant screen.
- **Scope:** In: lib/features/notifications presentation: list by recency, type icons, unread state, mark read, deep link to S-5/S-7/S-9/S-4, 'what changed' detail (old → new); notification-permission banner and prompt flow. Uses Notifications interface with fakes until W8 backend is merged. Out: delivery.
- **Acceptance:**
  - Each type opens the correct screen
  - Mark read updates the badge on My Day
  - Changed-deadline item shows old → new
  - Permission-denied path shows the banner (US-6 error)
- **Depends on:** Contract slice for notifications (Maya's Week 8 feature).
- **Security:** No sensitive data shown beyond the target screen; no logging.
- **Tests:** Widget tests for list, navigation per type, read state, permission banner in `he`; accessibility checks.
- **Deliverables:** lib/features/notifications/**, tests, screenshots in PR.

### Week 10: Friday 2027-02-12

#### Maya: Course page data and Wi-Fi prefetch of today's and tomorrow's summaries
- **Branch:** `feature/maya-course-data-prefetch` · **Priority:** Should · **Area:** backend
- **PRD:** FR-19 (Should), NFR-14, NFR-13; US-5 edge (general practice on the course page)
- **Goal:** Course pages have their data, and summaries are on the device before class even without reception.
- **Scope:** In: CourseRepository (materials, announcements, lectures with summaries), general practice for a lecture with no marks (US-5 edge), Wi-Fi-only prefetch of today/tomorrow summaries into the cache. Out: grades (not stored, PRD §11).
- **Acceptance:**
  - Course page data served per contract
  - Prefetch only on Wi-Fi; summaries readable offline in the lecture hall
  - No grades or full files stored beyond what offline needs
- **Depends on:** W5 cache, W6 summaries.
- **Security:** Per-user enrollment checks on course data; cache contains no tokens.
- **Tests:** Repository tests; prefetch policy tests (Wi-Fi vs mobile vs offline).
- **Deliverables:** lib/data/course/**, lib/data/cache/** updates, tests, PR.

#### Dina: S-3 Calendar UI: day and week views of lectures, assignments and exams
- **Branch:** `feature/dina-calendar-ui` · **Priority:** Should · **Area:** calendar-ui
- **PRD:** §10 S-3 (switch days/weeks, tap event → S-5/S-7); FR-20 busy-week marker (Could, optional in this feature); NFR-8, NFR-12
- **Goal:** See lectures, assignments and exams by day and week, and jump to the summary or assignment.
- **Scope:** In: lib/features/calendar presentation: day and week views, Sunday-first weeks, 24 h time, event types visually distinct (not colour-only), tap lecture → S-7, tap assignment → S-5; optional busy-week marker for ≥3 deadlines/exams (FR-20). Uses Calendar interface with fakes/real data. Out: smart planning (Won't).
- **Acceptance:**
  - Correct RTL day order, Sunday start
  - Overlapping events and long Hebrew/English titles render without clipping at 200% text
  - Tapping events navigates correctly
  - If FR-20 included: week with ≥3 deadlines/exams marked busy
- **Depends on:** Calendar interface (Maya's Week 4 feature) with fakes; real data from Maya's Week 5 sync.
- **Security:** Read-only display; no new permissions.
- **Tests:** Widget + golden tests in `he` for day/week, overlaps, navigation; accessibility checks.
- **Deliverables:** lib/features/calendar/**, tests, screenshots in PR.

### Week 11: Friday 2027-02-19

#### Maya: MVP hardening: end-to-end acceptance tests, pilot readiness and test report
- **Branch:** `feature/maya-mvp-hardening-test-report` · **Priority:** Must · **Area:** security
- **PRD:** §15 stage 6 (tests by acceptance criteria, small pilot, fixes); §6 metrics instrumentation (privacy-preserving); NFR-1…NFR-14
- **Goal:** Prove the MVP meets the PRD acceptance criteria and is safe for a small pilot.
- **Scope:** In: integration tests for US-1…US-7 on the emulator (fake data), NFR checks (performance, offline, accessibility spot checks), privacy-preserving metrics events for §6, security scan + MASVS final pass, test report in docs/. Out: production deployment (needs separate approval).
- **Acceptance:**
  - Every US-1…US-7 scenario has a passing automated test or a documented manual test
  - All scanners green; no open high findings
  - docs/test-report.md lists results and known gaps honestly
- **Depends on:** All previous weeks merged.
- **Security:** Metrics contain no personal data; pilot uses consenting users only (after Maya's approval).
- **Tests:** integration_test suite US-1…US-7; NFR measurements recorded.
- **Deliverables:** integration_test/**, docs/test-report.md, PR.

#### Dina: S-4 Course page UI: materials, announcements, lectures with summaries
- **Branch:** `feature/dina-course-page-ui` · **Priority:** Should · **Area:** frontend
- **PRD:** FR-19 (Should); §10 S-4 (view materials, announcements, lectures, open summary → S-7/S-9); US-5 edge (general practice offered)
- **Goal:** Everything about one course in one place.
- **Scope:** In: lib/features/course presentation: materials list (open in system browser), announcements, lectures list with summary status, 'general practice' entry when nothing was marked; offline states. Uses CourseRepository (Maya W10). Out: exam map, knowledge debt (Won't).
- **Acceptance:**
  - Sections render from data in RTL
  - Opening a lecture shows its summary (S-7) or practice (S-9)
  - Moodle HTML is never rendered raw (sanitised text only)
  - Offline shows cached content with last-updated time
- **Depends on:** W10 course data (Maya).
- **Security:** Untrusted Moodle content shown as sanitised text; links open externally.
- **Tests:** Widget tests in `he` for each section and offline state; accessibility checks.
- **Deliverables:** lib/features/course/**, tests, screenshots in PR.

