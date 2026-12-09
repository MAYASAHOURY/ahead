# ahead: architecture

**Status:** v0.2, aligned with PRD v1.0 §11–§13. The app is still the Flutter starter; features arrive weekly per [`ROADMAP.md`](ROADMAP.md).

## 1. System overview

```
┌─────────────────────────── Flutter app (Android 10+, iOS 15+) ───────────────────────────┐
│  Presentation: screens S-1…S-10, design system          ← Dina                            │
│        │ depends only on                                                                   │
│  lib/domain: models + repository interfaces              ← Maya (contract; Dina reviews)  │
│        │ implemented by                                                                    │
│  lib/data + lib/services: Firebase SDK, secure storage,  ← Maya                           │
│        offline cache, marks queue                                                          │
└───────────────┬──────────────────────────────────────────────────────────────────────────┘
                │ HTTPS (Firebase SDK)
┌───────────────▼──────────────────────────────────────────────────────────────────────────┐
│  Firebase (Maya): Authentication (email/password, Google) · Firestore (per-user rules)    │
│  Cloud Functions: Moodle/Calendar sync (hourly + on refresh), summary pipeline, marks →    │
│  explanations/practice, reminders + change detection, delete-all-data                     │
│  Cloud Messaging: notifications · Secret Manager: AI key, token-encryption key            │
└──────┬──────────────────────────┬──────────────────────────┬─────────────────────────────┘
       │ read-only, personal token│ OAuth, calendar.readonly │ course material only (NFR-7)
   Moodle Web Services       Google Calendar API          LLM provider (ADR, Open Q2)
```

**Golden rules**
- The app never holds AI keys or Moodle/Google tokens in plain form. Tokens are encrypted server-side (`CONNECTION.tokenEncrypted`) and kept in device secure storage only when the SDK requires it.
- Presentation depends only on `lib/domain` interfaces, so UI work runs on fakes in parallel with backend work.
- Firestore security rules are **default-deny** and per-user (NFR-5). SUMMARY is shared per lecture and readable only by enrolled users.

## 2. Flutter code layout

```
lib/
  main.dart
  app/                      [Dina] app shell, go_router, bottom navigation (בית · לוח · קורסים · מטלות · עוד)
  core/theme/               [Dina] Material 3 theme + tokens
  core/widgets/             [Dina] design-system widgets (cards, states, AI label)
  core/l10n/                [Dina structure] ARB files: he (default), en
  features/<feature>/       [Dina] presentation/ + application/ (UI state)
     onboarding (S-1), my_day (S-2), calendar (S-3), course (S-4), assignments (S-5),
     notifications (S-6), lecture_summary (S-7), lecture_mode (S-8), practice (S-9), settings (S-10)
  domain/                   [Maya, Dina reviews] models (PRD §11 ERD) + repository interfaces
  data/                     [Maya] Firebase implementations, DTOs, cache, providers.dart
  services/                 [Maya] secure storage, connectivity, logging (no PII)
test/
  fakes/                    [Maya, Dina reviews] fake repositories + Noa-scenario fixtures
  features/<feature>/       [Dina] widget/golden tests (he, RTL)
  data/                     [Maya] repository + rules tests
functions/                  [Maya] Cloud Functions (TypeScript or Python: decided in Maya's Week 2 feature)
integration_test/           [both] end-to-end US-1…US-7 (Week 11)
```

**State, navigation, i18n:** Riverpod (state + DI), go_router, `flutter_localizations` + gen-l10n with Hebrew default and RTL throughout. Dina confirms in her Week 1 feature.

## 3. Platforms

PRD §07 and §12: **Android and iOS only**; web and desktop are out of scope. The repo still contains the `web/` folder from `flutter create`. It is used only for quick local previews and CI convenience, never as a product target. Removing it is a team decision.

## 4. Integrations (Maya)

| System | How | Access | If unavailable |
|---|---|---|---|
| Moodle Web Services REST | Student pastes a **personal access token** (FR-2); validated and stored encrypted by a Cloud Function. **Never** username/password (`login/token.php` is forbidden; there's a Semgrep rule for it) | Read-only functions only | Cached data + "last updated"; fallback plan: Moodle iCal + manual materials (PRD §14) |
| Google Calendar API | OAuth with PKCE, `calendar.readonly` only (FR-3) | Read-only | Lecture times can be entered manually |
| LLM provider | Called only from Cloud Functions with course material only (NFR-7); strict JSON validation and retries per PRD §9 | n/a | "Summary in preparation" / "unavailable" + source materials |
| Firebase Cloud Messaging | Reminders, summary/explanation ready, Moodle changes (FR-14–16) | n/a | In-app notification list; banner if permission is off |

**Until Maya approves otherwise:** a mock Moodle Web Services server with fake courses, a test Google account with fake events, and the Firebase Emulator Suite. No real Moodle accounts, no real student data.

## 5. Environments

| Env | Data | Secrets |
|---|---|---|
| Local | Firebase Emulator Suite + fakes | git-ignored `.env` / emulator only |
| CI | Fakes, emulator | None |
| Firebase dev project | Fake/test accounts only | Secret Manager |
| Production / pilot | Not created; needs Maya's explicit approval | Secret Manager |
