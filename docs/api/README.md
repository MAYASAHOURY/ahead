# ahead: interface contract

With Firebase (PRD §11), the "API" between the Flutter UI and the backend has three layers. All three are owned by **Maya** and reviewed by **Dina** whenever they change.

| Layer | Where | What it defines |
|---|---|---|
| **Domain contract** (the one the UI uses) | `lib/domain/` | Immutable models (PRD §11 ERD) and repository interfaces with explicit states: loading, data, empty, error, offline + last-updated |
| **Fakes** | `test/fakes/` | Deterministic fake repositories with the Noa scenario (PRD §8) for UI development and tests |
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
