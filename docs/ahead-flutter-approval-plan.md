# ahead: Flutter setup approval plan

Date: 2026-11-11. **Nothing in this plan has been done yet.** Each step waits for your approval.

**Cancelled:**
- The Makepad plan in full: no Rust, no C++ Build Tools, no Makepad.
- No hooks, no MCP servers and no plugins.
- Your Claude Code permissions stay exactly as they are. I won't touch `~/.claude/settings.json` or `~/.claude/settings.local.json`.

---

## What I found (read-only checks)

| Item | State |
|---|---|
| Flutter | **One working copy:** `C:\src\flutter` (Flutter 3.41.5, stable, Dart 3.11.3) |
| PATH | **5 Flutter entries in your user PATH.** Only 1 works; the other 4 point to folders that no longer exist or are malformed (see Step 2) |
| Android | Android Studio, Android SDK (platforms 34, 35, 36; build-tools 35 and 36), Java 21 |
| Web | Chrome installed |
| iOS | Can't be built on Windows. The project will include iOS files for a Mac later |

---

## Step 1: Fix the Flutter PATH problem

Your **user** PATH, not the system PATH, currently contains:

| # | Entry | Status | Action |
|---|---|---|---|
| 8 | `C:\flutter\bin` | Folder doesn't exist | **Remove** |
| 9 | `C:\Users\2026\Downloads\for Zioscan\flutter\bin` | Folder doesn't exist | **Remove** |
| 10 | `C:\Users\2026\Downloads\for Zioscan\flutter\bin` | Duplicate of #9 | **Remove** |
| 14 | `search-ms:displayname=Search%20Results%20in%20flutter&crumb=…` | Not a folder: it's a pasted File Explorer search address. Its `&` character breaks `flutter.bat` with the error *'crumb' is not recognized* | **Remove** |
| 16 | `C:\src\flutter\bin` | The working Flutter 3.41.5 | **Keep** |

How I'd do it:
1. Save your current user PATH to a backup file, `ahead\setup-backup\user-path-before.txt`, so it can be restored exactly.
2. Remove only entries 8, 9, 10 and 14 through Windows' user environment-variable API. No admin rights are needed, and the system PATH isn't touched.
3. Open a new terminal (or restart the Claude app) and check that `where flutter` lists only `C:\src\flutter\bin\flutter.bat`.

## Step 2: Create the ahead Flutter project

- **Folder:** `C:\Users\2026\ahead`. Tell me if you want somewhere else.
- **Command:** `flutter create --org com.example --project-name ahead --platforms android,ios,web .`
  - **Org/package ID:** `com.example` becomes the Android package `com.example.ahead`, a temporary development ID (Google Play rejects `com.example`, so it can't be released by accident). If you own a domain, use it reversed. This is hard to change after a store release.
  - **Platforms:** Android, iOS and web. I'd skip Windows desktop because it needs the Visual Studio C++ tools, which you've ruled out.
- `git init` with Flutter's generated `.gitignore`. Local only; nothing is pushed.
- **Check:** `flutter doctor -v`, `flutter analyze` and `flutter test` on the starter app.
  - `flutter doctor` may ask you to accept Android SDK licences. **You** run `flutter doctor --android-licenses` and accept them yourself.

## Step 3: Install skills and agents in the ahead project only

Everything goes under `C:\Users\2026\ahead\.claude\`. These are copies of markdown files: no scripts, and nothing in your home `~/.claude` folder.

**Skills** (`ahead\.claude\skills\<name>\SKILL.md`):

| Skill | Source | Why |
|---|---|---|
| `security-hardening` | toolkit | Input validation, secrets handling, rate limits for the ahead backend |
| `authentication-patterns` | toolkit | OAuth2 + PKCE for Moodle, Google Calendar and Gmail; token lifetimes |
| `testing-strategies` | toolkit | Test structure, test doubles, anti-patterns |
| `ahead-flutter-conventions` | **new, written by me** (optional, see below) | Fills gaps the repositories don't cover for Flutter |

**Agents** (`ahead\.claude\agents\<name>.md`), each with its header adjusted:

| Agent | Source | Change to the copy |
|---|---|---|
| `flutter-expert` | toolkit | `model: opus` → `inherit` (uses your session's model instead of always the most expensive one) |
| `security-auditor` | toolkit | Tools limited to **Read, Grep, Glob** (review only, can't edit or run commands); model `inherit` |
| `test-architect` | toolkit | Tools limited to **Read, Grep, Glob**; model `inherit` |

**The optional `ahead-flutter-conventions` skill.** I'd write it from the proposal, because neither repository covers these for Flutter:
- **Hebrew and right-to-left:** `flutter_localizations` with `Locale('he')`, `Directionality`, start/end padding rather than left/right, mixed Hebrew/English text, and icons that should flip.
- **UI/UX:** Material 3 theme tokens, the "היום שלי" home layout and 5-minute-summary patterns, plus Flutter accessibility (`Semantics`, text scaling, touch-target sizes).
- **Security:** tokens only in `flutter_secure_storage`, **no AI or API keys inside the app** (calls go through a backend), read-only Moodle token scope, and "explain, don't solve" for help with assignments.
- **Testing:** widget tests and golden tests in right-to-left mode, and `integration_test` for the Noa scenario from the proposal.

**AI integration:** I'd use the built-in `claude-api` skill, which is already available and current, instead of the toolkit's outdated `llm-integration`.

**Deliberately not installed:**
- Toolkit hooks, `smart-approve.py`, `install.sh` and `mcp-configs/`.
- All plugins, including `flutter-mobile`. Its two commands are about 700 bytes each and add nothing beyond the `flutter-expert` agent.
- The toolkit's UI and accessibility agents and skills (`ui-designer`, `accessibility-wcag`, `mobile-development`). They're built for web/React/CSS and React Native, not Flutter.
- All Makepad skills.

## Step 4: Check that everything works

1. **Flutter:** in a new terminal, `flutter --version` reports 3.41.5 with no `crumb` error, and `flutter doctor` shows Android and Chrome as ready.
2. **Project:** `flutter analyze` reports no issues, `flutter test` passes, and `flutter run -d chrome` opens the starter app.
3. **Skills listed:** start a new Claude session **in the ahead folder**, ask "what skills and agents do you have?", and check that the 3–4 skills and 3 agents appear.
4. **Skills trigger:** ask "how should ahead store the Moodle token?" The transcript should show `authentication-patterns` or `ahead-flutter-conventions` loading, and the answer should say `flutter_secure_storage` with a read-only scope.
5. **Agents limited:** ask the `security-auditor` agent to review the project, and confirm it reads files but doesn't edit them or run commands.
6. **No unwanted changes:** `~/.claude/settings.json` and `settings.local.json` are byte-for-byte unchanged (I'll compare checksums before and after). There's no `hooks` key anywhere, and no MCP servers have been added.

---

## Approval checklist

Reply with the numbers you approve, for example "approve 1, 2, 3a, 4":

1. ☐ Fix the PATH: remove entries 8, 9, 10 and 14 after a backup
2. ☐ Create the Flutter project at `C:\Users\2026\ahead` with org `com.example`, platforms android/ios/web, plus `git init`
3. ☐ Install skills and agents in the ahead project:
   - 3a ☐ the 3 toolkit skills + 3 agents (with the header changes above)
   - 3b ☐ write the new `ahead-flutter-conventions` skill
4. ☐ Run the checks in Step 4 and report the results
