---
layer: release
status: living
---
# Mods.Cyberpunk2077.ShootDodge — Release charter

> The one finish line this repo is working toward. Every open ticket in this repo sits under one of the epics
> below, and every epic is part of the milestone. Work that does not fit is out of scope until this milestone is
> reached (owner, 2026-11-27, MAT-T319).

## 1. What this is
A Cyber Engine Tweaks (Lua) mod for Cyberpunk 2077, with a little redscript, that recreates Max Payne 2's
Shootdodge and bullet-time hourglass in first person.

## 2. The milestone: ShootDodge 3.0.0 on Nexus, working {#milestone}
- **Milestone:** MS-87, "ShootDodge 3.0.0 on Nexus, working"
- **Published means:** `ShootDodge-3.0.0.zip` on a Nexus Mods page for Cyberpunk 2077, installable with Vortex
  or by hand (CET and redscript required; Phone Extension and Input Loader optional).
- **The natural stopping point:** every gameplay ticket is in and the Max Payne 2 alignment pass (C2SD-T61 to
  T68) is done; what is left is the page and the upload. Nothing new is needed for the mod to be complete.

## 3. Done when (acceptance checks)
1. build — `tools/package.ps1` builds `dist/ShootDodge-3.0.0.zip` clean on main.
2. exists — the 3.0.0 file is live on the ShootDodge Nexus Mods page.
3. signoff — the owner works through `docs/TESTING.md` in game on the published build.

## 4. Epics, in priority order
| Priority | Epic (ticket) | What it delivers | Features |
|---|---|---|---|
| 900 | C2SD-T79 Nexus release | Current page text, the publish pipeline and the uploaded file | C2SD-T80 Nexus page current (990), C2SD-T81 Nexus publish (980) |

One epic: the gameplay is finished; only shipping is left. This milestone is the finished mod; the whole product,
built and to build, is in `docs/SPEC.md`.

## 5. Out of scope (not before this milestone)
- New dive or bullet-time mechanics: none are planned.
- Permanent rejections (animation, mesh and archive edits, akimbo from scratch, third person, open-ended bughunts)
  are on the spec's "Never in the product" list.

## 6. Current verified state
- Gameplay C2SD-T4 to T16 plus later passes are implemented; 3.0.0 zip built by the pre-commit hook (C2SD-T70);
  held-key release fix (C2SD-T73); MP2 alignment C2SD-T61 to T68.
- `docs/NEXUS_PAGE.md` and `assets/` page images exist; no `nexus.json` and not published.

## 7. Decision record
- 2026-11-27 — charter drafted from README/DESIGN/NEXUS_PAGE/tickets; Legion vote: Approve, 6/7 answering, Plurality quorum; one dissent misread the NEW gap tasks as wont-do items, no change needed.
- Triage: 1 open → wont-do 1 (C2SD-T78 bughunt); 3 new tasks (C2SD-T82 finalize page text, C2SD-T83 page screenshots, C2SD-T84 publish).
- 2026-11-30 — MAT-T360 consolidation: 6 open → done 0, superseded 0, wont-do 0, kept 6; spec: built 24, active 3, next milestones 0 stories (MS-87 is the finished mod).
