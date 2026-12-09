# ahead: PRD index (English)

**Source of truth:** [`docs/prd/Ahead_PRD_v1.0.pdf`](prd/Ahead_PRD_v1.0.pdf), *Ahead PRD v1.0, 18.11.2026, Maya Sahoury · Dina Nash* (Hebrew, 19 pages; Kinneret College, Smart Mobile App Development with AI). This file is an English index so Claude sessions can reference IDs quickly. **If anything here disagrees with the PDF, the PDF wins.** Changes to requirements need a new PRD version agreed by both developers.

> **Proposed, not approved, changes** are tracked separately in [`PROPOSED_PRD_CHANGES.md`](PROPOSED_PRD_CHANGES.md). They are **not** requirements; don't implement them until both developers approve a new PRD version.

> **Team division (supersedes PRD §01's initial table; requirements unchanged):** Maya owns security, authentication infrastructure, backend, database, API contracts, integrations and AI service infrastructure. Dina owns Flutter UI, navigation and design system, the dashboard (My Day), calendar UI, course screens and lecture-preparation UI. See [`OWNERSHIP.md`](OWNERSHIP.md).

## Product in one paragraph (PRD §02–§03)
A mobile app that brings together everything a Moodle student needs: lectures, assignments, announcements and materials from Moodle and the calendar. With AI it prepares a short summary before each lecture that links the new material to the previous lecture, lets the student mark "**לא הבנתי**" (I didn't understand) during the lecture and get a focused explanation afterwards, and reminds them of deadlines. **MVP = the lecture cycle: before (summary), during ("I didn't understand"), after (explanation + practice).** There is a single user type, the student, with read-only access to Moodle and the calendar (§04).

## Scope and MoSCoW (PRD §07)
| Capability | Priority |
|---|---|
| Sign-up/sign-in, connect Moodle and calendar | Must |
| "My Day" screen | Must |
| AI pre-lecture summary linked to the previous lecture | Must |
| Lecture mode + "לא הבנתי" button | Must |
| AI explanation after the lecture + 3 practice questions | Must |
| Assignments list, "submitted" marking, reminders | Must |
| Settings, permissions, delete data | Must |
| Course page (materials, announcements) | Should |
| Alerts on silent Moodle changes | Should |
| Offline mode (read cached data) | Should |
| Smart calendar + load radar · audio summary · lecture-based alarm | Could (later) |
| Knowledge debt, exam map, smart planning, "Explain it to me", grade calculator, bureaucracy helper, email | Won't (after the course) |

**Explicitly out of scope:** writing or submitting assignments for the student; writing to Moodle (read only); recording or transcribing lectures; lecturer or institution interfaces and sharing between students; **web or desktop versions**; LMSs other than Moodle.

## Functional requirements (PRD §08)
| ID | Requirement | Priority |
|---|---|---|
| FR-1 | Sign up / sign in with email + password, or a Google account | Must |
| FR-2 | Connect Moodle with an **access token**; choose which courses to import | Must |
| FR-3 | Connect the calendar **read-only**; disconnect at any time | Must |
| FR-4 | "My Day": next lecture, today's lectures, assignments for the next 7 days, new notifications | Must |
| FR-5 | Sync Moodle + calendar **hourly** and on pull-to-refresh | Must |
| FR-6 | AI summary for every lecture from course materials, **≥12 h before** it starts | Must |
| FR-7 | Summary has 3 parts: previous lecture · this lecture · how they connect | Must |
| FR-8 | Enter "lecture mode" for the lecture happening now (per calendar) | Must |
| FR-9 | In lecture mode, "לא הבנתי" saves time + chosen slide number; undo within 10 s | Must |
| FR-10 | After the lecture, an AI explanation for each mark, about the marked slide | Must |
| FR-11 | 3 multiple-choice practice questions per explanation, immediate feedback | Must |
| FR-12 | Assignments from all courses, sorted by due date | Must |
| FR-13 | Mark an assignment "submitted" and undo | Must |
| FR-14 | Notifications 48 h and 3 h before a due date not marked submitted | Must |
| FR-15 | Turn each notification type on/off (assignments, summary ready, Moodle changes) | Must |
| FR-16 | Alert when a due date changes, a file updates or an announcement is posted in Moodle, and show what changed | Should |
| FR-17 | Disconnect any system and delete all data from the app and the server | Must |
| FR-18 | Rate each summary and explanation 👍 / 👎 | Should |
| FR-19 | Course page: materials, announcements, lectures with their summaries | Should |
| FR-20 | Calendar of lectures, assignments, exams; mark a week with ≥3 deadlines/exams as busy | Could |
| FR-21 | Listen to the summary as audio | Could |
| FR-22 | Alarm X minutes before the first lecture of the day, updating when it moves or is cancelled | Could |

## User stories (PRD §09; acceptance in Given · When · Then, normal / error / edge)
- **US-1 Connect Moodle** (FR-2, FR-5): course list within 30 s for a valid token. Invalid token → "הטוקן לא תקין" + help link, nothing saved. No active courses → message + refresh.
- **US-2 Today at a glance** (FR-4, FR-12): next lecture card + upcoming assignments. Offline → cached data + "last updated HH:MM". Empty day → "אין היום הרצאות. המטלה הבאה: …".
- **US-3 Pre-lecture summary** (FR-6, FR-7, FR-18): 3 parts + 👍/👎. AI down → retry every 30 min, "summary in preparation" + original materials. No materials → "no materials yet", never an invented summary.
- **US-4 "לא הבנתי"** (FR-8, FR-9): mark saved with slide + time, listed. Offline → stored on device, sent later. Double tap within 10 s → one mark; undo within 10 s.
- **US-5 Explanation + practice** (FR-10, FR-11): notification within 15 min, explanation + 3 questions with feedback. Empty or invalid AI output → "לא הצלחנו להכין הסבר" + retry + slide link. No marks → no notification; general practice offered on the course page.
- **US-6 Don't miss a deadline** (FR-12, FR-13, FR-14, FR-16): reminder at 48 h. Notifications disabled → "notifications off" banner on My Day. Deadline moved → "מועד ההגשה השתנה: 12.12 ← 15.12" and reminders rescheduled.
- **US-7 Control my data** (FR-3, FR-15, FR-17): delete all → removed from server and device, back to sign-in. Offline → "deletion will complete when connection returns". Mistaken tap → must type "מחק" to confirm.

## Screens (PRD §10)
| ID | Screen | Purpose |
|---|---|---|
| S-1 | Sign-in & connect | Register; connect Moodle (paste token, choose courses) and the calendar; approve permissions |
| S-2 | My Day (home) | One picture of today; hub to S-3…S-7, S-9 |
| S-3 | Calendar | Lectures, assignments, exams by day/week |
| S-4 | Course page | Everything for one course |
| S-5 | Assignments | All deadlines; mark submitted; open in Moodle |
| S-6 | Notifications | What's new and what changed |
| S-7 | Pre-lecture summary | Read 3 parts, rate, go to source, start lecture mode |
| S-8 | Lecture mode | Choose slide, "לא הבנתי", undo, end lecture |
| S-9 | Explanation & practice | Explanation, 3 questions, feedback, rating, retry |
| S-10 | Settings & privacy | Disconnect, notification toggles, delete all data (→ S-1) |

## Data and external services (PRD §11)
- **Entities (ERD):**
  - USER (id, email, name, settings) · CONNECTION (userId, type moodle/calendar, **tokenEncrypted**, lastSync)
  - COURSE · ENROLLMENT · LECTURE (courseId, start, number, topic) · MATERIAL (lectureId, title, url, updatedAt)
  - ASSIGNMENT (courseId, title, dueAt) · SUBMISSION_STATUS (userId, assignmentId, submitted)
  - SUMMARY (lectureId, previous, today, link, status, rating; **shared per course**)
  - CONFUSION_MARK (userId, lectureId, slide, markedAt) · EXPLANATION (markId, body, rating)
  - PRACTICE_QUESTION (explanationId, question, options, correct) · ANSWER (questionId, chosen, isCorrect)
  - NOTIFICATION (userId, type, text, read)
- **Services:**
  - **Moodle Web Services REST** (personal token, read-only).
  - **Google Calendar API** (OAuth, read-only; lecture times can be added manually as a fallback).
  - **LLM API.**
  - **Firebase:** Authentication, Firestore, Cloud Messaging, Cloud Functions.
- **AI component:**
  - **Summary:** JSON `previous`/`today`/`link`, ≤200 words each. Invalid output is retried; after 6 failures it shows "unavailable" + materials.
  - **Explanation:** ≤250 words, from the marked slide + the 2 slides before it.
  - **Practice:** 3 questions × 4 options + correct index + short explanation. Invalid questions are dropped; with fewer than 2 left, show the explanation only.
  - **All AI output** is based only on the course materials, never gives assignment solutions, and is labelled "נוצר ב-AI, ייתכנו טעויות" with a link to the source.

## Platforms and device (PRD §12)
Android (10+) and iOS (15+) from one Flutter codebase; development mainly on Android. Permissions: notifications (yes), local storage (yes), camera, location and microphone (**no** in the MVP). Phones 4.7–6.9″, portrait, respecting system font size.

## Non-functional requirements (PRD §13)
| ID | Requirement |
|---|---|
| NFR-1 | My Day loads ≤2 s from cache in 90% of opens |
| NFR-2 | "לא הבנתי" confirmation ≤0.5 s, even offline |
| NFR-3 | Explanation + questions ready ≤15 min after the lecture in 95% of cases |
| NFR-4 | HTTPS everywhere; tokens encrypted on the server and in device secure storage; **the Moodle password is never stored** |
| NFR-5 | Each user accesses only their own data (per-user database rules) |
| NFR-6 | Read-only access; delete-all completes ≤24 h; no sharing with students or the institution |
| NFR-7 | Only course materials go to the AI service: no name, email or identifying details |
| NFR-8 | System font up to 200% without clipping; contrast ≥4.5:1; buttons ≥48×48 with screen-reader labels |
| NFR-9 | No "לא הבנתי" mark is lost (queued offline) |
| NFR-10 | External failures (Moodle, AI) never crash the app; clear message + cached data |
| NFR-11 | New student completes S-1 and reaches My Day in ≤3 min without help |
| NFR-12 | Hebrew RTL UI; every main action ≤2 taps from My Day |
| NFR-13 | Offline: open My Day, downloaded summaries and assignments; mark "לא הבנתי" and "submitted"; bar "no connection · last updated HH:MM" |
| NFR-14 | Today's and tomorrow's summaries prefetched on Wi-Fi |

## Constraints, risks and open questions (PRD §14–§15)
- **Constraints:** one semester; two developers; new to Flutter; **no budget** (Firebase and AI free tiers).
- **Key risks and mitigations:**

| Risk | Mitigation |
|---|---|
| College blocks Moodle tokens | Check early; fallback: Moodle calendar iCal + manual materials |
| Wrong AI output | Course materials only, AI label, source link, 👎 review |
| AI quota | One summary per lecture, shared, cached; daily limits |
| Late materials | Partial summary from the syllabus topic |
| Flutter learning curve | Must features first |
| Privacy fears | Read-only, clear explanation, one-tap delete |

- **Open questions:**
  1. Does the college allow personal Moodle WS tokens, and which functions?
  2. Which AI provider (Hebrew quality, price, free quota)?
  3. Hebrew summaries for English materials?
  4. Current slide: manual choice (MVP) or automatic sync later?
  5. Keep summaries of past semesters, and for how long?
  6. Is college or lecturer approval needed to send course materials to AI?

**Development constraint for now:** **no real Moodle accounts, no real student data**. Use a mock Moodle server and fake data until Maya explicitly approves otherwise.
