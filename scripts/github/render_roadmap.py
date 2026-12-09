"""Render docs/ROADMAP.md from scripts/github/backlog.json (single source of truth).

Usage (from the repo root):  python -I scripts/github/render_roadmap.py
"""
import json
import pathlib

root = pathlib.Path(__file__).resolve().parents[2]
data = json.loads((root / "scripts/github/backlog.json").read_text(encoding="utf-8"))
weeks = {w["week"]: w["friday"] for w in data["weeks"]}
by_week = {}
for issue in data["issues"]:
    by_week.setdefault(issue["week"], {})[issue["owner"]] = issue

out = []
w = out.append
w("# ahead: MVP weekly roadmap")
w("")
w("> Generated from `scripts/github/backlog.json` by `scripts/github/render_roadmap.py`. **Edit the JSON, not this file.**")
w("")
w("**Rule:** every Friday delivers exactly **two** features: **one by Maya, one by Dina**, each on its own branch and PR. A feature counts as delivered only when it is **tested, reviewed by the other developer, and merged into `main`**. Blocked or unfinished work is reported as such and never merged to meet the deadline.")
w("")
w("**Parallel work:** Maya owns `lib/domain` (interfaces) and delivers each interface slice, with fakes in `test/fakes`, **at least one week before** Dina's screen needs it. Dina builds against the fakes; when Maya's real implementation is merged, Maya wires it into the providers and Dina verifies the screen with real (emulator) data.")
w("")
w(f"**People:** Maya Sahoury (`@{data['people']['maya']['login']}`): {data['people']['maya']['areas']}. Dina Nash (`@{data['people']['dina']['login'] or 'TBD'}`): {data['people']['dina']['areas']}.")
w("")
w("## Overview")
w("")
w("| Week | Friday | Maya (backend / security / integrations) | Dina (Flutter UI) |")
w("|---|---|---|---|")
for wk in sorted(by_week):
    m, d = by_week[wk]["maya"], by_week[wk]["dina"]
    w(f"| {wk} | {weeks[wk]} | {m['title']}<br>`{m['branch']}` | {d['title']}<br>`{d['branch']}` |")
w("")
w("## PRD coverage")
w("")
w("MVP = FR-1…FR-19 + NFR-1…NFR-14 (PRD §7–§8, §13). FR-20 (busy-week marker) is optional inside Dina's Week 10 calendar feature. FR-21 (audio summary) and FR-22 (lecture alarm) are **Could**: not scheduled; candidates if time remains after Week 11.")
w("")
w("## Details per Friday")
for wk in sorted(by_week):
    w("")
    w(f"### Week {wk}: Friday {weeks[wk]}")
    for owner in ("maya", "dina"):
        i = by_week[wk][owner]
        who = "Maya" if owner == "maya" else "Dina"
        w("")
        w(f"#### {who}: {i['title']}")
        w(f"- **Branch:** `{i['branch']}` · **Priority:** {i['priority'].capitalize()} · **Area:** {i['area']}" + (" · **contract-change**" if i.get("contract") else ""))
        w(f"- **PRD:** {i['prd']}")
        w(f"- **Goal:** {i['goal']}")
        w(f"- **Scope:** {i['scope']}")
        w("- **Acceptance:**")
        for line in i["acceptance"].split("\n"):
            w(f"  {line}")
        w(f"- **Depends on:** {i['deps']}")
        w(f"- **Security:** {i['security']}")
        w(f"- **Tests:** {i['tests']}")
        w(f"- **Deliverables:** {i['deliverables']}")
w("")
(root / "docs/ROADMAP.md").write_text("\n".join(out) + "\n", encoding="utf-8", newline="\n")
print(f"Wrote docs/ROADMAP.md ({len(data['issues'])} features over {len(by_week)} Fridays)")
