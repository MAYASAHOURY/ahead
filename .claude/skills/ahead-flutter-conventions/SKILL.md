---
name: ahead-flutter-conventions
description: Conventions for the ahead Flutter app (this repository). Use for any ahead UI, screen, widget, layout, Hebrew/RTL text, localization, accessibility, theming, navigation, token or credential storage, Moodle/Google Calendar integration, AI feature, privacy/consent, or Flutter test work in this repository.
---

# ahead Flutter conventions

ahead is an AI academic assistant for Moodle students, mainly in Israel. The app is **Hebrew-first and right-to-left (RTL)**, built with Flutter (Dart package `ahead`; application/bundle ID `com.example.ahead` is a **temporary development ID** that must be replaced with a real reverse-domain ID before any store release; targets Android 10+ and iOS 15+; web and desktop are out of scope per PRD §07; backend is Firebase). The product spec is `docs/PRD.md` (index of `docs/prd/Ahead_PRD_v1.0.pdf`). It describes 10 screens (S-1…S-10) centred on **"היום שלי" (My Day)** and the lecture cycle: summary before → "לא הבנתי" marking during → practice after.

These rules come first. Generic advice from other skills (often written for web/React) applies only where it doesn't conflict.

## 1. Hebrew and RTL

- **App locale:** add `flutter_localizations` (sdk) and `intl` to `pubspec.yaml`. In `MaterialApp`, set:
  ```dart
  locale: const Locale('he'),
  supportedLocales: const [Locale('he'), Locale('en')],
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  ```
  With the `he` locale, Flutter sets `Directionality` to RTL for the whole app. Don't hard-code `TextDirection.ltr` on screens.
- **Directional layout only:**
  - Use `EdgeInsetsDirectional`, `AlignmentDirectional`, `BorderRadiusDirectional`, `PositionedDirectional` and `start`/`end`.
  - Avoid `EdgeInsets.only(left:/right:)`, `Alignment.centerLeft` and `Positioned(left:)` unless the item is truly physical (for example a progress bar that always fills one way by design).
- **Icons:** the standard directional Material icons (`arrow_back`, `arrow_forward`, `chevron_left/right`…) flip automatically in RTL. Custom directional icons need `matchTextDirection: true`. Don't flip logos, media-play icons or checkmarks.
- **Mixed Hebrew + Latin/numbers** (course codes, "Moodle", emails, URLs, times):
  - Wrap embedded left-to-right snippets in Unicode isolates, `'⁦$snippet⁩'` (LRI…PDI), so punctuation and order stay correct inside Hebrew sentences.
  - For user or Moodle text of unknown direction, detect it with `Bidi.detectRtlDirectionality(text)` (`package:intl`) and set `Text(textDirection: …)` / `TextField(textDirection: …)`.
- **Dates and numbers:**
  - Use `intl` with the `he` locale: call `initializeDateFormatting('he')` once, then `DateFormat.yMMMMEEEEd('he')`.
  - Israeli weeks start on **Sunday**, so calendars and week views must too.
  - Use 24-hour time.
- **Fonts:** bundle a Hebrew-capable font (for example Heebo, Assistant or Rubik, all OFL) as an asset. Don't fetch fonts at runtime: it's more private and works offline.
- **Strings:** keep UI text in ARB files (`lib/l10n/app_he.arb`, `app_en.arb`) through Flutter's `gen-l10n`. Don't put string literals in widgets.

## 2. UI and UX

- **Theme:** Material 3 (default) with a `ColorScheme.fromSeed` theme defined once in `lib/theme/`. No colours or text styles hard-coded in widgets; read from `Theme.of(context)`.
- **Navigation:**
  - `go_router` with a `StatefulShellRoute` + `NavigationBar` for the main tabs.
  - **"היום שלי" is the home route**, and everything is reachable from it.
  - The lecture cycle (summary → lecture mode → practice) is a nested flow.
- **"Glanceable" principle:** "My Day" answers in seconds what to study, what to submit and how to prepare for the next lecture. Put the next actionable item first, and use progressive disclosure for detail.
- **The "לא הבנתי" button** must be operable with one thumb, with no confirmation dialog: it marks the moment and the explanation comes later.
- **Loading and empty states:** every async screen has loading, empty, error and offline states. AI-generated content is always labelled as AI-generated.

## 3. Accessibility

- Every tappable item is at least **48×48 dp**.
- Text contrast is at least 4.5:1.
- Give icon-only buttons a Hebrew `tooltip` or `Semantics(label: …)`.
- Respect the system text size (`MediaQuery.textScalerOf`). Never give text a fixed-height box. Test at 200% scale.
- Check in widget tests:
  ```dart
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  ```

## 4. Security and privacy (PRD §09–§13; not negotiable; full rules in the `ahead-security` skill)

- **No secrets in the app.** APK and IPA files can be unpacked. AI keys and the token-encryption key live only in Cloud Functions (Secret Manager). The app talks to Firebase, never to the AI provider directly.
- **Tokens:**
  - Store access and refresh tokens only in `flutter_secure_storage` (Keychain/Keystore). Never in `SharedPreferences`, files or logs.
  - The `web/` folder is only a local preview, not a product target (PRD §07). Don't design security around it.
- **Sign-in (FR-1):** Firebase Auth with email/password or Google (native or system-browser flow), never an embedded WebView. **Moodle (FR-2):** the student pastes a personal Web Services token (obscured field + "how do I get a token?" help). **Never** a Moodle password field.
- **Least privilege, read-only:**
  - Google Calendar: `calendar.readonly` only (FR-3). No email scopes, since email is out of the MVP.
  - Request each scope only when the user turns that feature on.
- **Explicit consent:** sending course material to AI needs a clear explanation in S-1 that can be withdrawn. Lecture recording is out of scope (PRD §07).
- **Academic integrity:** assignment help gives explanation and guidance, never a ready-made solution. Enforce this in backend prompts and in the UI copy.
- **User control:**
  - "Disconnect" for each system revokes the token on the provider's side, then deletes the local data for it.
  - "Delete my data" wipes everything.
  - Nothing is shared with other students or the institution without consent.
- **Logging:** no personal data, course content or tokens in logs or crash reports. Build release versions with `--obfuscate --split-debug-info=<dir>`.

## 5. Testing

- Put widget tests under `test/`. **Test key screens in RTL** by pumping them inside a `MaterialApp` with `locale: Locale('he')` and the delegates above. Also check that nothing overflows at large text scale.
- Use golden tests for "My Day" and the summary screen in `he` (and `en` if supported).
- Fake every network and AI client behind an interface. Tests never hit real Moodle, Google or AI services.
- Use `integration_test` to cover the proposal's **Noa scenario** end to end (evening My Day → knowledge-debt refresher → morning alarm + audio summary → "לא הבנתי" on slide 12 → explanation + 3 practice questions → assignment auto-scheduled between work shifts), using fake data.

## 6. Before calling work done

1. `dart format .`
2. `flutter analyze` (no issues)
3. `flutter test` (all pass)
4. For security-relevant changes, run `/security-review` or ask the `security-auditor` agent. For broader changes, run `/code-review`.
5. For AI features, use the built-in `claude-api` skill for current model IDs and SDK usage. Don't copy model IDs from older docs.
