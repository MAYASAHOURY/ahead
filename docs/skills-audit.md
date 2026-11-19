# Skills audit for ahead: makepad-skills + awesome-claude-code-toolkit

Date: 2026-11-11. This is a read-only review. Nothing was installed, nothing in `~/.claude` was changed, and no script from either repository was run.

---

## 1. What's in each repository

### makepad-skills-main (Makepad 2.0, Rust UI framework)
These are documentation-only skills: 14 skills with 26 reference files and no scripts.

| Skill | Covers |
|---|---|
| `makepad-2.0-design-judgment` | **Entry point.** Architecture judgment; points to the other skills |
| `makepad-2.0-app-structure` | `app_main!`, App struct, Cargo setup, hot reload, audio |
| `makepad-2.0-dsl` | `script_mod!`, Splash syntax (`:`, `:=`, `+:`), registration order |
| `makepad-2.0-layout` | Fill/Fit, Flow, align, scroll views, common page layouts |
| `makepad-2.0-widgets` | Widget catalogue (View, Label, Button, TextInput, PortalList, Modal, PageFlip, StackNavigation…) |
| `makepad-2.0-events` | `on_click`/`on_render`, MatchEvent, timers, HTTP |
| `makepad-2.0-theme` | Light/dark themes, theme tokens, fonts |
| `makepad-2.0-troubleshooting` | 45 common pitfalls (invisible views, `new_batch`, colours…) |
| `makepad-2.0-animation` / `-shaders` / `-vector` | Animator, GPU shaders, SVG/vector |
| `makepad-2.0-splash` | Splash scripting language, Canvas tool |
| `makepad-2.0-performance` / `-migration` | Optimisation; 1.x → 2.0 migration |

### awesome-claude-code-toolkit-main
| Type | Count in zip | What it really is |
|---|---|---|
| Agents | 136 (10 categories) | Markdown sub-agent prompts. **Every one** grants Read/Write/Edit/Bash and pins `model: opus` |
| Skills | 40 | Short generic guides, about 5 KB each and mostly web/backend focused |
| Commands | 42 | Slash-command prompts (git, testing, security, refactoring, devops, docs, workflow) |
| Plugins | 120 local | Each is a `plugin.json` plus 1–3 command prompts. No hooks, MCP servers or scripts. The README's "176+" includes external GitHub links that aren't in the zip |
| Hooks | 20 scripts + `hooks.json` | Node/Python scripts meant to run automatically on tool use (see §5) |
| Rules | 15 | Coding-standard markdown |
| Templates | 7 CLAUDE.md + 1 starter | Markdown |
| MCP configs | 16 JSON files | 62 servers launched with `npx -y` / `uvx`, plus 2 remote URLs |
| Installer | `setup/install.sh` | Bash script that copies files into `~/.claude` |

---

## 2. What's most useful for ahead

| Area | Recommended | Notes |
|---|---|---|
| Mobile / UI | Makepad skills (if ahead uses Makepad), toolkit `flutter-expert` agent + `flutter-mobile` plugin (if Flutter) | Toolkit UI/accessibility content is mostly HTML/React/CSS. It says almost nothing about right-to-left layout for Hebrew |
| UI/UX judgment | `makepad-2.0-design-judgment`; toolkit `ui-designer`/`ux-researcher` agents | `styleseed` is only a pointer to an external repo |
| AI integration | Built-in `claude-api` skill (already available) | Toolkit `llm-integration` uses **outdated Claude 4 model IDs**, so use only its RAG/chunking ideas; `prompt-engineering` is fine |
| Security | Toolkit `security-hardening`, `authentication-patterns` (OAuth + PKCE for Google Calendar/Gmail/Moodle tokens), `security-auditor` agent; built-in `/security-review` | Matches the privacy section of the ahead proposal |
| Testing | Toolkit `testing-strategies`, `test-architect` agent; built-in `/code-review` | Generic but sound |

---

## 3. Compatibility with your current setup

- **I didn't find any ahead code on this computer.** No project folder existed yet, so I couldn't check against a real stack.
- **Toolchains found:**
  - Node 24 and Python 3.14 are installed.
  - Flutter is installed, but `flutter` currently fails from the shell. Your PATH contains a broken entry starting with `search-ms:displayname=…&crumb=…` that breaks `flutter.bat`.
  - **Rust and the Visual Studio C++ Build Tools are not installed**, and Makepad needs both.
- **Makepad skills:**
  - They only help if ahead is built with Makepad.
  - They point to a `dev` branch that **no longer exists**. The current branches are `main`, `release` and `work`.
  - Some API details disagree between skills.
  - Current Makepad supports Hebrew shaping, but the paragraph direction is fixed left-to-right. That makes sentence-ending punctuation and English words at the edge of a line land on the wrong side.
- **Toolkit:**
  - Windows is a poor fit for the installer and hooks. `install.sh` is bash-only and reports OS "unknown" on Windows.
  - The hooks call `python3`, which on Windows usually opens the Microsoft Store alias.

---

## 4. Installed and available, or only uploaded?

| | Status |
|---|---|
| makepad-skills | **Uploaded only.** Not in `~/.claude/skills`, not a plugin. I read them into one conversation, which is temporary |
| awesome-claude-code-toolkit | **Uploaded only.** No skills, agents, commands, rules or hooks in `~/.claude`; the toolkit marketplace isn't registered |
| Actually registered in Claude Code | Only the official `claude-plugins-official` marketplace. `~/.claude/settings.json` has 4 cosmetic settings and no hooks |
| Available in sessions now | Built-in skills only, such as `claude-api`, `/code-review`, `/security-review`, `/simplify` and the anthropic document skills |

---

## 5. Security risks, most serious first

### A. Your own global permissions (not from the zips, but the biggest risk)
`~/.claude/settings.local.json` holds **759 auto-allow rules** and no deny rules. They include broad ones:
`Bash(node *)`, `Bash(python *)`, `Bash(npx *)`, `Bash(curl *)` and `PowerShell(npm *)`.
These apply in **every project**. A session can run any Node or Python code, download and run any npm package, or send data out with curl, all without asking you. I found no real API keys stored inside the rules.

### B. `hooks/scripts/smart-approve.py`: a permission bypass
- It returns `permissionDecision: "allow"`, which skips your approval prompt whenever every part of a compound command matches an allow rule.
- From reading the code, it matches by the command's first words. It doesn't look inside wrappers such as `find … -exec`, `xargs`, `env` or `bash -c`, and it removes heredoc bodies before checking.
- Combined with the broad rules in A, it would silently approve much more than you intended.
- It is borrowed from another repository (liberzon/claude-hooks).

### C. The other hooks are broken, which is misleading rather than harmful
- 15 of the 20 scripts read their input from command-line arguments, but Claude Code sends hook input as JSON on stdin. They also look for `file_path` at the wrong level of that JSON. As shipped, they **do nothing**. In particular, `secret-scanner.js` never scans, which gives a false sense of safety.
- `hooks.json` isn't in Claude Code's hook format, and `install.sh` copies it to `~/.claude/hooks.json`, a file Claude Code doesn't read.
- If someone fixes them, the post-edit hooks run `npx eslint/prettier/vitest/jest`, `cargo test` and similar commands on **every edit**. `npx` can download and run packages, and tests run project code automatically.

### D. `setup/install.sh` and the README one-liner
- Every prompt defaults to **Yes**, so pressing Enter installs everything.
- It writes globally into `~/.claude` (commands, rules, templates, hooks, MCP references).
- The README suggests `curl … | bash` straight from GitHub's `main` branch, which runs whatever is there at that moment, unreviewed.

### E. MCP configs
- 62 servers are launched with **`npx -y`, unpinned**, so each launch runs the newest published code with whatever tokens you give it.
- Several package names don't match official packages I know of. `@anthropic/mcp-ghidra` is one example: Anthropic publishes under `@anthropic-ai`. `@modelcontextprotocol/server-fetch` is another: the official fetch server is a Python package. Unclaimed or look-alike names are a typosquatting risk.
- Some official reference servers in the list (postgres, puppeteer, slack, brave-search) have been archived.
- Two remote endpoints point to unknown third parties: `heliumtrades.com` and `mcp.bgpt.pro`.

### F. Agents
- All 136 agents get Write/Edit/Bash and are pinned to Opus, which is expensive and gives them broad access.
- `agent-installer` is designed to install tools and edit environment and PATH settings.

### G. Outdated or inaccurate content
- `llm-integration` uses old Claude 4 model IDs.
- The Makepad skills use the `dev` branch, which no longer exists.
- The toolkit README's counts don't match what's in the zip.

### Checked and found clean
- No prompt-injection phrases and no hidden Unicode characters in either repository.
- The local plugins contain only prompts.
- The Makepad skills contain only documentation; their only shell examples are `curl` calls to localhost.

---

## 6. Minimal set to activate first

Install these **in the ahead project folder** (`<ahead>/.claude/skills/…`), not globally, so they only load for ahead.

**For any stack (3 skills):**
1. `security-hardening` (toolkit)
2. `authentication-patterns` (toolkit)
3. `testing-strategies` (toolkit)

Use the built-in `claude-api`, `/security-review` and `/code-review` alongside them instead of the toolkit's versions.

**Only if ahead uses Makepad (6 skills):**
`makepad-2.0-design-judgment`, `-dsl`, `-layout`, `-widgets`, `-events`, `-troubleshooting`. Add theme, animation and the rest later. Then fix the Cargo branch (`dev` → `main`) in your copy.

**Only if ahead uses Flutter:**
The `flutter-expert` agent. Edit its frontmatter to `model: sonnet` and drop `Bash` until you need it. The `flutter-mobile` plugin commands are optional.

**Don't activate:**
- `hooks/` (all of them, especially `smart-approve.py`)
- `setup/install.sh`
- `mcp-configs/`
- `agent-installer`
- the bulk 136-agent set
- `llm-integration` (replaced by the built-in `claude-api`)

---

## 7. How to verify the skills work

1. **Listed:** after copying a skill folder (it must contain `SKILL.md` with `name:` and `description:` frontmatter) into `<ahead>/.claude/skills/`, start a **new** session in the ahead folder. Ask "what skills do you have?" or type `/` and look for the names.
2. **Triggered:** ask a question only that skill answers, for example "In Makepad 2.0, why is my View invisible?" The transcript should show a Skill call for `makepad-2.0-troubleshooting`, and the answer should mention `height: Fit`.
3. **Not over-triggered:** ask something unrelated, such as a Python question. The Makepad skills should **not** load.
4. **Correct content:** build the skill's own counter example. If it compiles and runs, the API guidance matches real Makepad. This needs Rust and the Build Tools.
5. **Agents:** put agent files in `<ahead>/.claude/agents/`, start a new session and ask Claude to delegate a review to `security-auditor`. Check that it appears as an available agent type.
6. **No side effects:** confirm that `~/.claude/settings.json`, `settings.local.json` and any hooks are unchanged with `git diff`, or by comparing against the backup in `~/.claude/backups`.
