# Code ledger: Mods.Cyberpunk2077.ShootDodge

Every tracked source file and the ticket in this repo's tree that accounts for it (MAT-T484; method:
`mindattic-agent-standard/docs/build-up.md`). Regenerate with
`powershell -File MindAttic.Agency/shared/buildup/code-ledger.ps1 -Repo Mods.Cyberpunk2077.ShootDodge`. Rows marked `assigned`
are written by agents and kept on regeneration; a folder row (ending in `/`) covers every file under it.

**Accounted: 33 of 33 files (100%).** Unseated: 0. Unaccounted: 0.

## Assigned

| Path | Ticket | How | Note |
|---|---|---|---|
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/init.lua` | C2SD-T95 | assigned | the mod runs as one: wires every driver of E1, E2, E3 to one state machine and frame order (cross-epic membrane, R17); overlay sections moved out by C2SD-T97 |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/AimFireExemption.lua` | C2SD-T55 | assigned | which entities run at full speed in slow-mo (S2.1.2); counting both hands is that rule applied to Double Trouble |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/BulletTime.lua` | C2SD-T92 | assigned | world dilation rules for the dive and Bullet Time mode, its depth (S2.1.1, S2.1.5) |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/BulletTimeDriver.lua` | C2SD-T92 | assigned | applies the dilation and the exemption (S2.1.1, S2.1.2, S2.1.5) |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/BulletTimeKey.lua` | C2SD-T37 | assigned | debounce of the two key routes |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/BulletTimeKeyDriver.lua` | C2SD-T37 | assigned | the / route and the CET binding |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/BulletTimeMeter.lua` | C2SD-T15 | assigned | the hourglass economy |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/BulletTimeMeterDriver.lua` | C2SD-T15 | assigned | kills, save fact, HUD, mode toggle |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/ComboDetector.lua` | C2SD-T89 | assigned | combo rules: detection (S1.1.1) as Shift + Space (S1.1.4) |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/Dive.lua` | C2SD-T89 | assigned | the leap and its landing rule (S1.1.3, S1.1.5, S1.1.6, S1.1.7) |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/DiveDriver.lua` | C2SD-T89 | assigned | launch push, airborne and landing (S1.1.3 to S1.1.7) |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/DivePolish.lua` | C2SD-T92 | assigned | FOV, whoosh, muffle rules (S2.1.7, S2.1.6) |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/DivePolishDriver.lua` | C2SD-T92 | assigned | applies the polish (S2.1.7, S2.1.6) |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/GetUp.lua` | C2SD-T89 | assigned | get-up from the optional prone landing (S1.1.8) and its timing with the landing (S1.1.7) |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/GetUpDriver.lua` | C2SD-T89 | assigned | drives the get-up (S1.1.8) |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/HeadshotDriver.lua` | C2SD-T56 | assigned | lethal headshots mid-dive |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/Input.lua` | C2SD-T89 | assigned | combo input glue (S1.1.1, S1.1.4); the weapon gate and game reads it only asks |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/IntroMessage.lua` | C2SD-T27 | assigned | the texts and the once-per-save rule |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/IntroMessageDriver.lua` | C2SD-T27 | assigned | sends the thread to the phone |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/Loadout.lua` | C2SD-T4 | assigned | the outfit and pistols |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/LoadoutDriver.lua` | C2SD-T4 | assigned | grants them once per save |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/PlayerGlue.lua` | C2SD-T96 | assigned | the drivers' one set of game reads about V |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/Prone.lua` | C2SD-T89 | assigned | landing on feet (S1.1.7) or lying prone (S1.1.8) |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/ProneDriver.lua` | C2SD-T89 | assigned | drives either landing (S1.1.7, S1.1.8) |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/Session.lua` | C2SD-T95 | assigned | the one real-save gate every driver asks (C2SD-T45); shared tissue of every epic |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/StateMachine.lua` | C2SD-T6 | assigned | the one Shootdodge state |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/WeaponGate.lua` | C2SD-T90 | assigned | which weapons arm the dive, one or a Double Trouble pair (S1.2.1, S1.2.2) |
| `r6/scripts/ShootDodge/ShootDodgeBulletTimeKey.reds` | C2SD-T101 | assigned | debt: the / key (S2.1.4) and the Shootdodge Shift read (S1.1.4) in one system |
| `r6/scripts/ShootDodge/ShootDodgePhone.reds` | C2SD-T94 | assigned | the phone contact (S3.1.2) and its Phone Extension guard (S3.1.3) |
| `tools/install-hooks.ps1` | C2SD-T70 | assigned | installs the pre-commit hook |
| `tools/package.ps1` | C2SD-T27 | assigned | the Vortex-ready zip (S3.1.2) |
| `tools/post-commit` | C2SD-T70 | assigned | re-stages the zip after a path commit (C2SD-T102) |
| `tools/pre-commit` | C2SD-T70 | assigned | rebuilds the zip on every mod commit |

## Every file

| Path | Status | Ticket | From | Other tickets in its history |
|---|---|---|---|---|
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/init.lua` | accounted | C2SD-T95 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/AimFireExemption.lua` | accounted | C2SD-T55 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/BulletTime.lua` | accounted | C2SD-T92 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/BulletTimeDriver.lua` | accounted | C2SD-T92 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/BulletTimeKey.lua` | accounted | C2SD-T37 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/BulletTimeKeyDriver.lua` | accounted | C2SD-T37 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/BulletTimeMeter.lua` | accounted | C2SD-T15 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/BulletTimeMeterDriver.lua` | accounted | C2SD-T15 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/ComboDetector.lua` | accounted | C2SD-T89 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/Dive.lua` | accounted | C2SD-T89 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/DiveDriver.lua` | accounted | C2SD-T89 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/DivePolish.lua` | accounted | C2SD-T92 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/DivePolishDriver.lua` | accounted | C2SD-T92 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/GetUp.lua` | accounted | C2SD-T89 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/GetUpDriver.lua` | accounted | C2SD-T89 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/HeadshotDriver.lua` | accounted | C2SD-T56 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/Input.lua` | accounted | C2SD-T89 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/IntroMessage.lua` | accounted | C2SD-T27 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/IntroMessageDriver.lua` | accounted | C2SD-T27 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/Loadout.lua` | accounted | C2SD-T4 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/LoadoutDriver.lua` | accounted | C2SD-T4 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/PlayerGlue.lua` | accounted | C2SD-T96 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/Prone.lua` | accounted | C2SD-T89 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/ProneDriver.lua` | accounted | C2SD-T89 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/Session.lua` | accounted | C2SD-T95 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/StateMachine.lua` | accounted | C2SD-T6 | assigned |  |
| `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/modules/WeaponGate.lua` | accounted | C2SD-T90 | assigned |  |
| `r6/scripts/ShootDodge/ShootDodgeBulletTimeKey.reds` | accounted | C2SD-T101 | assigned |  |
| `r6/scripts/ShootDodge/ShootDodgePhone.reds` | accounted | C2SD-T94 | assigned |  |
| `tools/install-hooks.ps1` | accounted | C2SD-T70 | assigned |  |
| `tools/package.ps1` | accounted | C2SD-T27 | assigned |  |
| `tools/post-commit` | accounted | C2SD-T70 | assigned |  |
| `tools/pre-commit` | accounted | C2SD-T70 | assigned |  |
