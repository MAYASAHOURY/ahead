# Sprint 01 plan: six features by Tue 15.12.2026 23:59

> **Status: DRAFT, pending approval by both developers.** Nothing in the roadmap, Issues, ownership files or code changes until Maya and Dina both approve this split.
> Prepared 2026-12-11 from the Moodle assignment text (read 2026-12-11), PRD v1.0 (`docs/prd/Ahead_PRD_v1.0.pdf`), the repository and contract v0 (PR #2).

---

## 1. Exact assignment requirements

Source: Moodle, course "פיתוח אפליקציות מובייל חכמות עם AI", Projects → "מטלת התקדמות בפרויקט 01 – אפיון ומימוש פיצ'רים" (lecturer: Khaled Zoabi). Team submission in Moodle, **due Tuesday 15.12.2026 at 23:59**.

| # | Requirement (translated; Hebrew quoted where the wording matters) | Notes for us |
|---|---|---|
| R1 | A **separate PRD document per new feature** | 6 documents |
| R2 | PRDs follow "the structure, guidelines and principles taught and demonstrated in the tutorials" | **Not verified yet:** I haven't opened the tutorial template or the attached `מטלת-PRD.pdf` |
| R3 | Each PRD names **the student responsible** for specifying and developing the feature | Author line at the top of each PRD |
| R4 | Quality and detail of the spec, and **match between the PRD and the implementation** | PRD must describe only what is built; anything not built goes under "Out of scope" |
| R5 | "על כל סטודנט בצוות לאפיין ולממש **לפחות שלושה פיצ'רים חדשים**" (each student specifies and implements at least 3 new features) | 3 Maya + 3 Dina |
| R6 | Every feature has a PRD **and a full implementation in code** | |
| R7 | Flutter and Dart only | ✅ |
| R8 | All features **integrated into one app** | Everything merged to `main` |
| R9 | Code quality, order, organisation, readability | Lints, format, tests are already in CI |
| R10 | Each student's personal contribution is **identifiable from the GitHub commit history** | Each student commits and opens PRs from her own account |
| R11 | "אין להסתפק באפיון בלבד, **במסכי דמה** או בקוד שאינו משולב באפליקציה" (not enough: spec only, dummy screens, or code not integrated into the app) | **Main risk for mock data, see §5** |
| R12 | Submit a link to a GitHub repo with the full, up-to-date source | |
| R13 | The repo **must be Public** | ✅ Already public |
| R14 | The repo contains everything needed to run the app | |
| R15 | **README** with a system description and run instructions | Exists; needs a system description and demo instructions |
| R16 | Tidy version control and commit history | |
| R17 | No passwords, API keys or sensitive data in the repo | ✅ Gitleaks runs locally and in CI |
| R18 | A broken, blocked or inaccessible link **scores 0**; check it in Incognito | Checklist item |
| R19 | The app works: compiles, runs, you can navigate between the relevant screens, the features actually work, the spec matches the implementation, and it doesn't crash in basic use | |
| R20 | "בשלב זה אין דרישה להציג מערכת סופית ומושלמת. ניתן להגיש מערכת הכוללת יכולות בסיסיות בלבד, אך חשוב שכל היכולות המוגשות יהיו תקינות ועובדות" (a final system isn't required; basic capabilities only are fine, but everything submitted must work). "Basic and working" is better than "complex and not runnable" | Supports a simple scope |
| R21 | Moodle submission contains: project name and all members; all feature PRDs (one per feature); the public GitHub link; **a table of the feature split and each member's responsibilities** | |
| R22 | Grading: PRD quality; meeting the number of features per student; code and implementation quality; spec-to-implementation match; app runs correctly; personal contribution; professional GitHub management | |
| R23 | This is the first of a series of progress assignments; each later one adds features | Dates of the later ones are unknown |

**Mock implementations:** the assignment **does not say** whether mock or demo backends are acceptable. It bans "dummy screens" (R11) and allows "basic capabilities" (R20). That's the lecturer's call, so ask before submitting (§5, question Q1).

Not covered by the assignment: whether a real backend is required, AI usage, platform (Android/iOS/web), testing.

---

## 2. Six-feature delivery plan

**Principles:**
- Every feature is a **vertical slice**: screen + state logic + contract calls + tests, built entirely by its owner.
- Everything runs on the **existing in-memory fake repositories** (`lib/data/fake/`, contract v0), behind the `lib/domain` interfaces, so the Firebase and Moodle backends can replace them later without touching the UI.
- No new packages: state is held in `StatefulWidget` + `StreamBuilder` over the repository streams, and navigation uses Flutter's `Navigator`.

### Maya

| ID | Feature | PRD mapping | In Sprint 01 scope | Out of scope (stated in its PRD) | Contract status |
|---|---|---|---|---|---|
| **M1** | **Authentication**: sign up, sign in, sign out | FR-1 (partial), S-1 (sign-in part), NFR-11, NFR-12 | Email + password forms with validation; errors for wrong credentials, email already in use, and network failure; sign-out; auth gate (signed out → S-1, signed in → My Day); Hebrew RTL; visible **"מצב הדגמה"** (demo mode) notice | Google sign-in; Firebase Auth; password reset; real security (NFR-4/5) | ✅ `AuthRepository` + `FakeAuthRepository` in PR #2 |
| **M2** | **Course management**: connect Moodle (demo token), choose courses, view courses | FR-2, FR-19 (partial), US-1, S-1 (connect part), S-4 | Paste token → course list → choose courses → "My courses" list → course page (lectures, materials, this course's assignments). States: invalid token "הטוקן לא תקין" + help, nothing saved; no active courses → message + refresh; offline | Real Moodle (FR-2 live), hourly sync (FR-5), course announcements, calendar (FR-3) | ⚠️ `connectMoodle` / `importCourses` exist; **missing** `CoursesRepository` (my courses, course page) |
| **M3** | **Settings & privacy** | FR-15, FR-17, FR-3 (disconnect part), US-7, S-10 | Three notification toggles (assignments, summary ready, Moodle changes) saved as preferences; disconnect Moodle; delete all data with typed "מחק" confirmation → back to S-1; sign-out | Actual notifications (FR-14); server-side deletion and the 24 h guarantee (NFR-6); calendar disconnect | ❌ **missing** preferences and delete-all in the contract |

### Dina

| ID | Feature | PRD mapping | In Sprint 01 scope | Out of scope (stated in its PRD) | Contract status |
|---|---|---|---|---|---|
| **D1** | **My Day dashboard** | FR-4, US-2, S-2, NFR-1, NFR-12, NFR-13 (banner) | Next-lecture card, today's lectures, next 7 days of assignments, notifications count; states: normal, empty day "אין היום הרצאות. המטלה הבאה: …", offline banner "last updated HH:MM", failure + retry, notifications-off banner; pull-to-refresh; entry points to D2, D3, M2, M3 | Real sync; push notifications | ✅ `MyDayRepository` + fake with normal / emptyDay / offline / failure modes |
| **D2** | **Assignments management** | FR-12, FR-13, US-6 (partial), S-5 | All assignments across courses sorted by due date; mark "submitted" + undo; "deadline changed" badge (e.g. 12.12 ← 15.12); overdue / empty states | Reminders (FR-14); "open in Moodle" link (demo URLs only); detecting deadline changes (FR-16) | ⚠️ Models exist; **missing** `AssignmentsRepository` (list + set submitted) |
| **D3** | **Lecture preparation UI**: pre-lecture summary | FR-7, FR-18, US-3, S-7 | Three-part summary (previous / today / how they connect); 👍/👎 rating; all summary states (ready, preparing, no materials, unavailable, partial); materials list as source; "start lecture mode" button disabled with a "coming next sprint" label | AI generation (FR-6); lecture mode and "לא הבנתי" (S-8, FR-8/9); explanation and practice (S-9) | ✅ `LecturesRepository` (summary, materials, rating) + fake |

**Foundation, not one of the six:** the app shell (Issue #4, Dina): RTL Hebrew `MaterialApp`, theme, navigation, and the shared widgets that every feature uses.

### Explicit scope changes (need both developers' approval)

| # | Change | From | To |
|---|---|---|---|
| SC-1 | **Feature ownership** | Maya: backend only; Dina: all UI | Each developer builds her own features end to end, including the UI. Maya builds the UI for S-1, S-4 and S-10 (S-4 was Dina's). Dina keeps the design system and shell, which Maya's screens must use. Needs updates to `OWNERSHIP.md`, `CODEOWNERS`, `CLAUDE.md` §1 and `PRD.md`'s team note |
| SC-2 | **Cadence** | 1 feature per person per Friday; Week 2 gated on Week 1 | Sprint 01 = 3 features each by 15.12. The roadmap and Issues #3–#24 are re-planned **after** submission |
| SC-3 | **Backend timing** | Firebase foundation in Week 2 (#5) | All six features run on in-memory demo data; Firebase moves after Sprint 01 |
| SC-4 | **"Add courses"** | The proposal said "add and view courses" | Mapped to the PRD: courses are **imported from Moodle** with a token (FR-2). **Manually creating a course is not in the PRD**; it would need a PRD change through `PROPOSED_PRD_CHANGES.md` |
| SC-5 | **Partial FRs** | — | FR-1 without Google sign-in; FR-3 calendar deferred; FR-17 deletes demo data only; FR-19 without announcements |
| SC-6 | **Lecture preparation = S-7 only** | Lecture prep UI covers S-7, S-8, S-9 | Sprint 01 delivers S-7; S-8 and S-9 come in a later sprint |

The PRD v1.0 requirements themselves **don't change**: every feature above is a subset of existing FRs. Only the team split and the timing change.

---

## 3. File ownership (no overlapping edits)

| Path | Owner | Notes |
|---|---|---|
| `lib/domain/**`, `lib/data/**`, `test/fakes/**`, `docs/api/**` | Maya | Contract and fakes. Dina reviews contract changes |
| `lib/features/auth/**`, `lib/features/courses/**`, `lib/features/settings/**` + matching `test/features/**` | **Maya** | New per-folder lines in `CODEOWNERS` |
| `lib/features/my_day/**`, `lib/features/assignments/**`, `lib/features/lecture_prep/**` + matching `test/features/**` | **Dina** | |
| `lib/app/**` (app root, theme, router, dependency scope), `lib/core/theme/**`, `lib/core/widgets/**`, `lib/main.dart` | Dina | Maya's screens use these and don't edit them; requests go through Dina |
| `lib/app/router.dart` | Dina | **The only shared code touchpoint:** Dina adds each feature's exported `List<GoRoute>` under the right `StatefulShellBranch` (one line per feature). Feature PRs don't edit `lib/app/`. `lib/app/routes.dart` only holds path constants |
| `lib/core/l10n/app_he.arb`, `app_en.arb` + `generated/` | Both, coordinated | Each feature adds keys only with its own camelCase prefix (`auth…`, `courses…`, `settings…`, `myDay…`, `assignments…`, `lecturePrep…`) in its own block; regenerate with `flutter gen-l10n`; on a conflict in `generated/`, regenerate instead of hand-merging |
| `docs/features/M*.md` / `docs/features/D*.md` | The author of each | Feature PRDs |
| `README.md`, `docs/sprint-01/` (responsibility table, submission) | Maya drafts, Dina reviews | |
| `pubspec.yaml` | Both, coordinated | Goal: no changes in Sprint 01 |

**Interfaces (agreed by both developers, 11.12; replaces the first draft of this section):**
1. **Navigation: go_router only.** Keep Dina's `StatefulShellRoute`; no parallel `Navigator`-based routing. Each feature exports `List<GoRoute>` from `lib/features/<feature>/<feature>_routes.dart` (e.g. `authRoutes(deps)`, `coursesRoutes(deps)`, `myDayRoutes(deps)`), and **Dina** adds it to `lib/app/router.dart` under the right branch. M1 also exports `authRedirect` + `AuthStateListenable` (the auth gate) and `SignOutTile`.
2. **Strings: gen-l10n.** All user-facing text in `lib/core/l10n/app_he.arb` and `app_en.arb` with a per-feature camelCase key prefix (see the table above). No string literals in widgets, no Dart string constants in feature folders.
3. **Dependencies.** Maya owns `lib/data/app_dependencies.dart` (`AppDependencies`, `AppDependencies.demo()` with one shared in-memory store). Dina owns `AppScope` in `lib/app/` (an `InheritedWidget` holding the same `AppDependencies`, `AppScope.of(context)`), in a small follow-up PR right after #2 merges. Route functions take `AppDependencies`, so both sides use one object. The contract is documented in `docs/api/README.md`.
4. **Design system.** Maya's screens use only Dina's theme, `context.tokens`, `Ahead*` widgets and accessibility patterns. Feature-local helpers are composed from those, never a parallel design system. If a shared widget is missing, ask Dina to add it to `lib/core/widgets/`.
5. **Entry points.** My Day (D1) has buttons to Assignments (D2), Summary (D3), My courses (M2) and Settings (M3). The auth gate (M1) redirects signed-out users to S-1.
6. **Shared files** (`pubspec.yaml`, ARB): coordinate in the PR description before changing; no new dependency in Sprint 01 unless both agree.

---

## 4. Dependencies and integration order

```
PR #2 contract v0 ──► Contract v0.1 (Maya) ──► Shell #4 (Dina) ──► M1, D1 ──► M2, D2 ──► M3, D3 ──► Submission docs PR
PR #25 ownership ──► Ownership split PR (Maya) ─┘
```

| Step | PR | Owner | Depends on | Target |
|---|---|---|---|---|
| 0 | Approve this plan (comment on an Issue or the plan PR) | Both | — | Fri 11.12 |
| 1 | PR #2 contract v0: Dina reviews → Maya approves the merge | Maya | — | Fri 11.12 |
| 2 | PR #25 + ownership split (`OWNERSHIP.md`, `CODEOWNERS`, `CLAUDE.md` §1) | Maya | Step 0 | Sat 12.12 |
| 3 | **Contract v0.1:** `CoursesRepository`, `AssignmentsRepository`, preferences + delete-all, `app_dependencies.dart`, fakes and unit tests | Maya | 1 | Sat 12.12 morning (**critical path**) |
| 4 | App shell #4 (PR #27): RTL, theme, navigation, `routes.dart`. Then a small `AppScope` PR after #2 merges, and the router lines for each feature | Dina | 1 (3 for `AppScope`) | Sat 12.12 |
| 5 | M1 Authentication · D1 My Day | each | 3, 4 | Sun 13.12 |
| 6 | M2 Course management · D2 Assignments | each | 5 | Sun–Mon |
| 7 | M3 Settings & privacy · D3 Lecture preparation | each | 5 | Mon 14.12 |
| 8 | README, responsibility table, PRD PDFs | Maya + Dina review | 7 | Tue 15.12 noon |
| 9 | **Code freeze** on `main`, final verification | Both | 8 | Tue 15.12 18:00 |
| 10 | Moodle submission, **done by Maya by hand** | Maya | 9 | Tue 15.12 by 22:00 |

**Rules for every merge:** CI green (analyze, tests, security scans) + the other developer's review + Maya's explicit approval. After each merge, pull `main`, run `flutter test` and launch the app on the Android emulator (one at a time; 8 GB RAM). Each feature PR contains only its owner's folders plus its own prefixed ARB keys; Dina adds the router line.

**Commit attribution:** each developer commits and opens PRs from her own GitHub account. Squash merges keep the PR author as the commit author, so `git log --author` and the PR list show each student's work. Prefer one PR per feature, not one big PR.

---

## 5. Risks concerning mock data

| # | Risk | Mitigation |
|---|---|---|
| K1 | **"מסכי דמה" (R11).** Screens backed by fake data could be graded as dummy screens | Each feature has real behaviour: validation, state handling, sorting, undo, confirmation, error/empty/offline states, and tests. Data comes through the same repository interfaces the backend will use. **Ask the lecturer (Q1) today** |
| K2 | **Mock auth presented as security** | The UI shows "מצב הדגמה — אין אימות אמיתי"; README and M1's PRD state it. No passwords are written to disk or logs; nothing claims NFR-4/NFR-5 is met. Firebase Auth comes next sprint |
| K3 | **"Delete all data" presented as real deletion** | M3 says "deletes the demo data in this session". The PRD lists server deletion and the 24 h guarantee (NFR-6) as **not implemented** |
| K4 | **Sample summaries look like AI output** | D3 labels them "סיכום לדוגמה (הדגמה)", **not** "נוצר ב-AI". FR-6 is listed as not implemented |
| K5 | **Moodle token field** | Only demo tokens (`noa-ok`, `noa-empty`) work. Any other input → "הטוקן לא תקין", and nothing is stored, logged or sent anywhere. README tells graders which demo tokens to use and **not to paste a real token** |
| K6 | **Data resets on restart** (in-memory) | README states it; sign-up in the same session works; demo account documented |
| K7 | **Real data** | Only the fictional Noa scenario; no real names, courses or accounts |
| K8 | **Contract v0.1 late** → Dina blocked | Maya delivers it first; Dina can start D1 and D3 on the existing v0 repositories |
| K9 | **Dina's shell late** → no integrated app | Shell is step 4 with a fixed Saturday target; if it slips, agree on a minimal shell first |
| K10 | **Review and merge bottleneck** (every merge needs the other's review + Maya's OK) | Both review within hours; small PRs; Maya approves merges as PRs turn green |
| K11 | **PRD template from the tutorials unknown** (R2) | Maya checks the PRD tutorial or `מטלת-PRD.pdf`; until then use the PRD v1.0 section structure |

**Questions for the lecturer (send today):**
- **Q1:** Is an app running on local demo data (no real backend yet) acceptable for Sprint 01, as long as every feature works in the app?
- **Q2:** Does the shared foundation (app shell, data contract) count toward a student's three features, or only user-facing features?
- **Q3:** Is there a required PRD template for the per-feature PRDs (the one from the tutorials)?
- **Q4:** Which platform will you run the app on: Android emulator, a device, or something else? Do you need an APK?

---

## 6. Submission checklist (by Tue 15.12, 23:59)

**Approvals and setup**
- [ ] Maya and Dina approve this plan (SC-1…SC-6) in writing on GitHub
- [ ] Questions Q1–Q4 sent to the lecturer; answers recorded
- [ ] PR #2 and PR #25 reviewed and merged
- [ ] Ownership split merged (`OWNERSHIP.md`, `CODEOWNERS`, `CLAUDE.md` §1)
- [ ] Contract v0.1 merged; app shell merged

**Features (each one)**
- [ ] Separate branch and PR from the owner's own account, with `Refs #N`
- [ ] Feature PRD in `docs/features/`, author named, scope + out of scope, matching the code
- [ ] Hebrew RTL widget tests for normal / error / edge states; accessibility checks (48×48 targets, screen-reader labels, 200% text)
- [ ] `dart format`, `flutter analyze` (no issues), `flutter test`, security scan, CI green
- [ ] Reviewed by the other developer; merged with Maya's approval
- [ ] Reachable through navigation from My Day or the auth flow
- [ ] M1 ☐ · M2 ☐ · M3 ☐ · D1 ☐ · D2 ☐ · D3 ☐

**Integrated app on `main`**
- [ ] Fresh clone → `flutter pub get` → `flutter run` works on the Android emulator
- [ ] Full demo walk-through: sign up → connect Moodle with `noa-ok` → choose courses → My Day → assignments (mark/undo) → summary (rate) → my courses → course page → settings (toggle, disconnect, delete with "מחק") → back to sign-in; no crash
- [ ] Demo-mode labels visible where K2–K5 require them

**Repository**
- [ ] Public; link opens in an **Incognito** window
- [ ] README: what ahead is, features table, demo accounts and tokens, run instructions, "demo mode" limitations, team and responsibilities
- [ ] No secrets (Gitleaks clean); no real student data
- [ ] Commit history shows both students' work

**Moodle submission material (prepared by Claude, submitted by Maya)**
- [ ] Project name "ahead" + Maya Sahoury, Dina Nash
- [ ] Six PRD PDFs, one per feature, each naming its author
- [ ] Public GitHub link
- [ ] Responsibility table (feature → student → PRD → PR → status)
- [ ] **Maya submits in Moodle by hand**; nothing is submitted automatically
