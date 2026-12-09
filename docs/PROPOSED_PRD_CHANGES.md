# ahead: proposed PRD changes (NOT approved)

| | |
|---|---|
| **Status** | **Proposed: for future decision. Not part of the requirements.** |
| **Baseline** | [`docs/prd/Ahead_PRD_v1.0.pdf`](prd/Ahead_PRD_v1.0.pdf) (18.11.2026) stays the source of truth and is **not modified**. |
| **Raised by** | Maya Sahoury, 2026-12-09 |
| **Decision needed from** | Maya **and** Dina (both authors). Proposal 1 may also need the college's academic-integrity policy. |
| **Effect on current work** | **None until approved.** The 11-week roadmap and the Week 1 assignments are unchanged. If a proposal is approved, it becomes PRD v1.1 (new PDF + updated `docs/PRD.md`) and new or changed Issues. |

Each proposal lists what the PRD says today, what would change, the security, privacy and integrity analysis, open questions, and the impact on the roadmap.

---

## Proposal 1: AI-assisted assignment solutions, with explicit student approval

**PRD v1.0 today**
- §04: the student must not "get a ready-made solution to an assignment (explanation and guidance only)".
- §07: explicitly out of scope: "writing solutions or submitting assignments on the student's behalf (academic integrity)".
- §11 AI component: "the AI … does not return solutions to assignments".
- Also mirrored in `SECURITY.md` rule 6, the `ahead-security` skill and S-9 copy.

**Proposed change**
Later (after the MVP), allow AI help that goes beyond explanation, up to worked solutions, **only after explicit student approval and only where academic-integrity rules permit it**.

**Analysis**

| Area | Concern | Possible safeguards |
|---|---|---|
| Academic integrity | The core risk. Many courses forbid AI-generated solutions for graded work. The college or lecturer policy may forbid it regardless of student consent. Student consent alone isn't enough | Check the Kinneret policy and per-course rules **before** any design; default **off**; allow only for clearly **ungraded** practice (e.g. past exams, self-practice), never for open graded assignments; "hints first" progression (hint → partial → full); clear notice on every output; option for lecturers or the institution to disable it per course |
| Product positioning | PRD §02 frames ahead as a tutor that "closes comprehension gaps". Solution-giving changes the product's promise and the pilot metrics (§06) | Keep it a separate, opt-in mode; measure its effect separately |
| Liability and trust | Wrong solutions submitted as the student's own work; reputational risk with lecturers | AI-generated label, link to sources, "may contain errors", no auto-submission (writing to Moodle stays forbidden) |
| Security and abuse | Prompt injection through course materials; students pasting other students' work; quota abuse | Inputs limited to the student's own course materials; rate limits; content-safety checks |
| Privacy | Assignment text may contain personal data | Same NFR-7 rule: no identifiers to the AI; per-user storage; included in delete-all (FR-17) |
| Consent | The original project proposal (11.11.2026) already required explicit user approval before any assignment help | Separate, revocable consent per course, recorded with a timestamp; re-asked if the policy text changes |

**Open questions**
1. What is Kinneret's official AI policy for coursework, and does it differ by course or lecturer?
2. Which assignment types, if any, are allowed: ungraded practice only?
3. Should lecturers be able to block the mode for their course?
4. Is this still in scope for the course project, or a post-course feature?

**Roadmap impact if approved:** none for the MVP (Weeks 1–11). It would be a post-MVP feature (Maya: policy gate, consent records, AI guardrails; Dina: opt-in UI) and needs updates to `SECURITY.md` and the `ahead-security` skill, which currently forbid solutions. **Recommendation:** keep v1.0 behaviour (explanation only) for the MVP, and get the institution's written policy first.

---

## Proposal 2: students choose when lecture preparation is delivered

**PRD v1.0 today**
- FR-6: a summary is prepared "at the latest 12 hours before" each lecture.
- PRD §9 process: preparation is triggered 12 h before.
- FR-15: the "summary ready" notification can be toggled, but not timed.
- NFR-14: today's and tomorrow's summaries are prefetched on Wi-Fi.

**Proposed change**
Let each student choose **when** the preparation reaches them, for example "the evening before at 20:00", "X hours before the lecture" or "in the morning at 07:30", with a sensible default. Generation would still happen early enough that the summary is ready by the chosen time.

**Analysis**

| Area | Notes |
|---|---|
| Data model | Add a delivery preference to `USER.settings` (mode + time, in the user's time zone). No new personal data beyond a preference |
| Backend | Keep generation **decoupled from delivery**: generate per lecture as early as materials allow (still ≥12 h where possible), then schedule a per-user "summary ready" notification at the chosen time. Shared summaries (Proposal 3) make this cheap: one generation, many deliveries |
| Edge cases | Delivery time earlier than materials upload (PRD §14 risk); lectures moved or cancelled (re-schedule); time zones and DST; quiet hours; notifications disabled (US-6 banner path) |
| Privacy and security | Low risk. Preferences are per-user (NFR-5) and deleted with the account (FR-17). Notification payload stays minimal (lecture name only, no content) |
| Accessibility and UX | Simple picker in S-10, with a default; explain that a summary may arrive later if materials are late |

**Open questions:** default value? Per course or global? Should delivery be text notification only, or also prefetch timing (NFR-14)?

**Roadmap impact if approved:** small, and fits existing weeks without breaking the two-features-per-Friday rule:
- **Maya Week 8** (reminders and notifications): scheduling by user preference.
- **Dina Week 8** (S-10 settings): the delivery-time picker.
- **Maya Week 6** (AI summary pipeline): keep generation and delivery decoupled, which is good design either way.
- The Week 1 contract can include an optional `summaryDelivery` preference field so no breaking change is needed later. *(Only if approved before Week 1 merges; otherwise it's an additive change later.)*

---

## Proposal 3: review the security and privacy of sharing generated summaries between students

**PRD v1.0 today**
- §11 ERD: "the summary is **shared by all students in the course**, but marks, explanations and answers are personal".
- §14: shared summaries are a mitigation for AI quota and cost.
- NFR-6: "no data is shared with other students … without consent".
- Open questions 5 (retention) and 6 (college or lecturer approval for sending materials to AI) are related.

**Proposed change**
No product change yet. **Formally review** whether and how summaries may be shared, and record the decision (an ADR) before Maya's Week 2 (Firestore rules) and Week 6 (AI pipeline) features lock it in.

**Analysis**

| Risk | Why it matters | Mitigation options |
|---|---|---|
| **Enrollment spoofing** | If a student can claim enrollment in any course, they can read that course's summaries (and indirectly its materials) | ENROLLMENT written **only by the server** after verifying the course via the student's own Moodle token; rules allow SUMMARY reads only with a server-verified enrollment; negative tests |
| **Cross-student data leakage** | A shared summary must never contain anything personal (no marks, questions, names, ratings) | Generation input = course materials + previous shared summary **only**; never per-user data. Enforced in the pipeline and tested (PII test) |
| **Poisoning / prompt injection** | One malicious or wrong material or upload affects every student in the course | Inputs only from Moodle (no student uploads); output validation (3 fields, length); 👎 ratings flag for review; regeneration path; AI-generated label + source link |
| **Lecturer IP / copyright** | A derived summary of course materials is redistributed to a group via a third-party app | Open question 6: get college/lecturer approval; summaries only for enrolled students; no export or sharing features |
| **NFR-6 interpretation** | "No data shared with other students": a shared summary isn't student data, but this must be explicit | Document that summaries are course content, not personal data; say so in the S-1 privacy explanation |
| **Ratings privacy** | FR-18 ratings on a shared summary could reveal who rated what | Store ratings per user (private); expose only aggregates, if anything |
| **Deletion (FR-17, NFR-6)** | If a student deletes their account, the shared summary they "triggered" must not break, and must not keep their data | Summaries keep no creator id; user deletion removes only personal documents |
| **Retention (Open Q5)** | Shared summaries across semesters | Define a retention period per course or semester |
| **Cost vs. privacy trade-off** | Per-user summaries remove most of these risks but multiply AI cost (PRD §14 free-tier constraint) | Prefer shared + safeguards above; per-user only if the review finds blocking issues |

**Decision options**
- **A.** Shared per lecture (PRD v1.0) **with** the safeguards above: server-verified enrollment, no personal inputs, ratings private, retention defined. *(Recommended, pending review.)*
- **B.** Shared per lecture, but only after lecturer or college approval per course.
- **C.** Per-user summaries (no sharing): highest privacy, highest cost.

**Roadmap impact:** none to the schedule. The review is part of **Maya Week 2** (Firestore rules: verified enrollment) and **Maya Week 6** (pipeline inputs and PII test). The result is recorded as `docs/adr/000X-summary-sharing.md`, and the Week 2 and Week 6 Issues will reference it.

---

## Decision log

| # | Proposal | Status | Decided by / date | PRD version |
|---|---|---|---|---|
| 1 | AI-assisted assignment solutions | Proposed | n/a | n/a |
| 2 | Student-chosen delivery time | Proposed | n/a | n/a |
| 3 | Summary-sharing security and privacy review | Proposed (review in Maya Weeks 2 and 6) | n/a | n/a |
