# Nexus Mods page: ShootDodge

Not published yet (live link goes here once uploaded). Copy each field into the Nexus Mods upload form.
The description is BBCode, which is what Nexus's editor accepts in source mode.

## Before uploading

The mod hasn't been played in game yet. Work through [TESTING.md](TESTING.md), the full in-game
checklist with expected results. At minimum these must pass:

- [ ] A1-A3: the ShootDodge window appears in the CET overlay, no `[ShootDodge]` errors after loading a save.
- [ ] B1-B2: a minute of ordinary play gives zero false combo triggers; the real combo gives exactly one.
- [ ] C1-C4: State reads `NONE` in normal play, walks `NONE -> DIVING -> AIRBORNE -> PRONE (brief, or held in the optional lie-down landing) -> GETUP -> NONE`,
      and never gets stuck.
- [ ] D1-D10 (male and female V): the leap goes left, right, back, forward and diagonally, follows one launch push
      and the game's own arc, keeps the camera free and first person, and can't be re-triggered mid-air.
- [ ] E1-E6, F1-F6: slow-mo starts and clears the frame V lands (also after a pause and on death), and
      V, aim and fire stay at normal speed while the world is slow.
- [ ] G1-G5, H1-H9 (male and female V): one landing per dive with the right held flag, V landing on their feet with the momentum kept,
      and the optional lie-down landing (held until a fresh direction press).
- [ ] I1-I18: the hourglass HUD, Bullet Time mode (the / key by default with Input Loader, CET binding as fallback, never V), drain, passive and kill refill, and
      save persistence.
- [ ] J1-J4: every ranged weapon arms the combo, melee and fists don't, and swaps apply at once.
- [ ] R1-R6: V and the weapon at normal speed (ADS, reload), lethal headshots only mid-dive, any ranged weapon.
- [ ] T61-T68 checks (TESTING.md sections for the low flat arc, landing, Bullet Time depth, muffle and lie-down option).
- [ ] K1-K9: FOV, whoosh and music duck start and revert on both exit paths, each toggleable.
- [ ] L1-L7 (male and female V): the loadout is granted once, equips and renders, never duplicates.
- [ ] M1-M2: a combat run and save/load in each state leave nothing stuck.
- [ ] N1-N5: the release zip installs through Vortex's "Install From File" with no manual-install
      prompt, deploys to both folders, and uninstalls cleanly.
- [ ] O1-O8: the text from Max Payne arrives in the phone's Messages app once per save and never again.
- [ ] Take the in-game screenshots listed under Images and put their links in the description.

## Mod name

ShootDodge (Max Payne 2 Shootdodge)

## Version

3.0.0. Upload `dist/ShootDodge-3.0.0.zip`, built by `tools/package.ps1` (see the README's "Building
and packaging"; the version comes from `version` in `init.lua`). It is rooted at the game folder and
holds `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/` (`init.lua` and `modules/`),
`r6/scripts/ShootDodge/` (the phone contact and the Bullet Time key listener) and
`r6/input/ShootDodge.xml`, nothing else.

On the Files tab: category **Main files**, name "ShootDodge", version 3.0.0, and leave Vortex
installation on (the default). Vortex's Cyberpunk 2077 extension installs this layout on its own.

## Changelog

- **3.0.0:**
  - **Every headshot is lethal mid-dive:** while V is in the air, V's headshot damage gets a +1000
    bonus that is removed the frame the dive ends. Scripted-invulnerable bosses can still survive.
  - **Every ranged weapon works:** pistols, revolvers, SMGs, assault rifles, rifles, precision and
    sniper rifles, shotguns, LMGs and HMGs, hip fire or ADS. Melee, fists, cyberware arms and no
    weapon still block it.
  - **V really stays at normal speed:** the game ignored the time-system exemption in testing (V stayed
    at 5%), so V now also gets a per-entity exemption like the weapon's. Draw, raise, ADS, fire and
    reload are all at normal speed; failures are logged to `scripting.log`.
  - The Shootdodge is now **Shift + Space** (either Shift; sprint + jump together). No aim needed: V
    dives the way you hold, or straight forward with none held. Plain Space is always a normal jump.
    Sprinting into a dive is the intended feel; there is no vanilla-dodge conflict.
  - The dive's slow-mo is now **5%** world speed (was 20%), because enemies have RPG health and need
    several hits. The overlay's Time scale slider goes down to 0.01.
  - **A low flat dive, like Max Payne 2's:** one launch impulse folds in a -1.5 m/s lift cut with 8.5 m/s
    forward (about 0.7 s in the air, about 6 m, a peak near 0.6 m on flat ground), and then the game's own jump
    arc takes over. Per-frame pushes made V's movement jolt in game, so the mid-air glide, the slam and
    the direction lock are switched off. Each dive prints its measured arc to `scripting.log`.
  - **V lands on their feet and keeps the momentum.** The fake slide (camera drop, pushes, get-up speed cap)
    is gone. A landing counts only after V has come down and stopped, or after 0.1 s of stillness (ledges),
    so the arc's apex no longer ends the dive and its slow-mo mid-air.
  - **Optional Max Payne 2 landing:** a CET overlay tick, "Max Payne 2 landing: lie down and fire until you
    move", lands V prone until a fresh direction press. Off by default.
  - **Bullet Time mode has its own depth, like Max Payne 2:** it starts at 0.35x world speed and deepens to
    0.10x as kills turn the sand yellow. The dive stays at 0.05x. V and the weapon stay at full speed in both.
  - **The music and ambience muffle also plays in Bullet Time mode,** not only in the dive.
  - All of V now runs at full speed during the slow-mo (weapon draw, raise, aim and fire are ready at
    once; before, only the weapon was exempt and V's own raise and aim animations crawled). V's dive
    arc also plays at full speed (about 0.7 s) while enemies and the world stay at 5%. The overlay
    toggle turns it off.
  - Fixed the start-up crash: the main menu is a game world with its own V, and the mod was
    already acting there. It now makes no game calls (time, inventory, phone, key listener, kill
    hook) until a real save is loaded and has settled for 1.5 seconds.
  - Fixed a stuck Shift or Space: getting into a vehicle, opening a menu or a scene taking the controls
    while holding either key no longer leaves it "held" (the game never sends that release), so the next
    Space is not a surprise Shootdodge. Both the Lua side and the redscript Shift read let go.
- **2.0.1:**
  - Fixed a crash on game start: the mod no longer touches the game's time system before a
    save is loaded (at boot or exit), only while V is in the world.
- **2.0.0:**
  - In Bullet Time mode, Space alone is the Shootdodge: no aim needed, dives the way you're moving
    (forward with no direction held). Outside Bullet Time, Space is a normal jump.
  - Bullet Time mode has a default key, `/` (main keyboard or numpad), through Input Loader. No
    vanilla context binds it. The CET binding stays for rebinding and as the fallback.
  - Max Payne's texts now also walk you through CET: the overlay key, the Enabled tick, and
    binding or rebinding Bullet Time (never V, which summons your vehicle).
- **1.0.0:** first release.
  - The Shootdodge: V leaps in the held movement direction, locked in the air.
  - Slow-mo with full-speed aim and fire; lands prone and keeps shooting; a move key stands V back up.
  - Pistols, revolvers and SMGs only (3.0.0 opens it to every ranged weapon).
  - Dual pistols with the game's Double Trouble perk (Update 2.5): both guns arm the combo and fire
    at full speed in the slow-mo.
  - Max Payne 2's bullet-time hourglass with a bindable Bullet Time mode, kill refill and a HUD.
  - Camera FOV pull-back, whoosh and music duck.
  - The Max Payne 2 outfit and twin Lexington pistols, once per save.
  - A once-per-save text thread from Max Payne himself in V's phone, explaining the mod in his
    noir voice with genuine Max Payne quotes.
  - A Vortex-ready zip.
  - A debug overlay with every setting.

## Category

Gameplay (alternative: Combat)

## Summary (max 350 characters)

Max Payne 2's Shootdodge in first person, with any ranged weapon. Press Shift + Space: V dives, time slows while V, your aim and fire stay fast, and every headshot is lethal in the air. Low flat dive, Bullet Time mode, hourglass, Max's outfit, twin pistols, texts from Max. Needs CET and redscript.

## Tags

Gameplay, Combat, Slow Motion, Bullet Time, Animation, Weapons, Cyber Engine Tweaks, Max Payne

## Requirements

Add each of these on the upload form's Requirements tab ("Nexus requirements"), so Vortex offers to
install them and the page lists them:

| Requirement | Link | Note for the requirement |
|---|---|---|
| Cyber Engine Tweaks | https://www.nexusmods.com/cyberpunk2077/mods/107 | Runs the whole mod. |
| redscript | https://www.nexusmods.com/cyberpunk2077/mods/1511 | Compiles the Max Payne phone contact. |
| Phone Extension | https://www.nexusmods.com/cyberpunk2077/mods/24949 | Optional. Lets Max Payne text V in the Messages app. Needs Codeware + redscript. |
| Codeware | https://www.nexusmods.com/cyberpunk2077/mods/7780 | Only if you install Phone Extension (needs RED4ext). ShootDodge itself does not need it. |
| Input Loader | https://www.nexusmods.com/cyberpunk2077/mods/4575 | Optional. Makes the / key the default Bullet Time key (needs RED4ext). Without it, bind the key in CET. |

Plus Cyberpunk 2077 (PC). ShootDodge itself needs no TweakXL, ArchiveXL, Codeware or RED4ext. Codeware (which
needs RED4ext) is required only if you install Phone Extension, which needs Codeware + redscript.

Troubleshooting: A "REDScript compilation has failed" popup that names `PhoneExtension` means Codeware is missing: install [Codeware](https://www.nexusmods.com/cyberpunk2077/mods/7780) or disable Phone Extension. Any redscript failure stops every redscript mod loading, ShootDodge's included.

## Install

**Vortex:** click **Mod Manager Download** (or drag the zip into Vortex). It installs and deploys with
no prompts. **By hand:** extract the zip into the game folder so that
`bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/init.lua` and
`r6/scripts/ShootDodge/ShootDodgePhone.reds` exist. Either way, install the three requirements first.
In game, open the CET overlay and tick **Enabled** in the ShootDodge window (it starts off every
session).

## AI disclosure

The code was written with an AI model (Claude). No art is included. Tick Nexus's "contains AI-generated
content" option when uploading.

## Images

Upload these in the Images tab, in this order. Make the first one the primary image.

| File | Use | Caption |
|---|---|---|
| `PLACEHOLDER: assets/Logo.png` (not made yet) | Primary image | ShootDodge |
| `PLACEHOLDER: screenshot 1` | The leap, mid-air, world slowed | Shootdodge |
| `PLACEHOLDER: screenshot 2` | The low flat dive, or the optional lie-down landing | Keep shooting |
| `PLACEHOLDER: screenshot 3` | The hourglass HUD and the CET overlay | The hourglass |

Once uploaded, right-click each one on the mod page, copy its image address, and paste it over
`IMAGE_1_URL`, `IMAGE_2_URL` and `IMAGE_3_URL` in the description below.

## Full description (BBCode)

```
[size=5][b]ShootDodge[/b][/size]
Max Payne 2's signature move, in first person. Press Shift + Space, and V dives: time slows, V, your aim and fire stay at full speed, and you land on your feet still shooting.

[img]IMAGE_1_URL[/img]

[size=5][b]How it works[/b][/size]
[list=1]
[*]Equip any ranged weapon (pistol to sniper, shotgun, LMG), or two pistols with the Double Trouble perk.
[*]Press [b]Shift + Space[/b] (either Shift: sprint and jump together), optionally holding a movement direction. No aim needed.
[*]V dives that way, or straight forward with none held, in one low flat leap. The camera and aim stay free.
[*]The world drops to 0.05x speed (5%) while V (mouse look, weapon draw and aim, fire rate) stays at normal speed.
[*]V lands on their feet with the dive's momentum, and slow-mo ends the moment V is down.
[*]Keep looking and shooting. Prefer Max Payne's way? Tick the lie-down landing in the CET overlay: V lands prone and stays down firing until you release and press a movement key.
[*]In Bullet Time mode it's simpler: Space alone sends V flying, no aim needed, in the direction you hold or straight forward.
[/list]
[img]IMAGE_2_URL[/img]

[size=5][b]Features[/b][/size]
[list]
[*][b]The dive:[/b] a low flat leap forward, back, left, right or diagonal, about 0.7 seconds in the air and 6 metres long, like Max Payne 2's. Can't start mid-air, in a vehicle or with no direction held.
[*][b]V stays fast:[/b] slow world, but V runs at full speed: instant weapon draw, raise and aim, normal fire rate and mouse look. Bullets and enemies stay slowed for contrast, and V's own dive arc plays at full speed.
[*][b]A clean landing:[/b] V lands on their feet keeping the dive's momentum, control back at once, free-aim and fire throughout. Optional [b]Max Payne 2 landing[/b] (CET overlay tick, off by default): lie down and fire until a fresh movement press.
[*][b]Every ranged weapon:[/b] pistols, revolvers, SMGs, assault rifles, rifles, snipers, shotguns, LMGs and HMGs, hip fire or ADS. Melee, fists, cyberware arms and no weapon don't arm it. Checked live on every swap.
[*][b]Lethal headshots mid-dive:[/b] while V is in the air every headshot kills an ordinary enemy (+1000 headshot damage, removed the instant the dive ends). Bosses with scripted invulnerability can still survive.
[*][b]Dual pistols, the Max Payne way:[/b] take [b]Double Trouble[/b] in the Cool tree (Cool 9, base game since Update 2.5, no Phantom Liberty needed) and equip the two granted Lexingtons, one per weapon slot. Both guns arm the combo and both fire at full cadence in the slow-mo; an off-hand gun that isn't allowed refuses the combo with a clear reason. Recommended for the full twin-pistol look. [url=https://www.nexusmods.com/cyberpunk2077/mods/35649]Independent Pistol Controls[/url] is optional and untested with ShootDodge.
[*][b]Bullet-time hourglass:[/b] like Max Payne 2, a separate [b]Bullet Time mode[/b] (the / key by default with Input Loader, or bind any key in the CET Bindings tab, never V, which summons your vehicle) drains it for about 10 seconds. The mode starts at 0.35x world speed and deepens to 0.10x as kills turn the sand yellow, while the dive stays at 0.05x. A Shootdodge costs nothing. It refills over time and by 15% per kill, the sand turns yellow with kills, and the level is saved with your game. An hourglass HUD sits in the lower left.
[*][b]Space dives in Bullet Time:[/b] while Bullet Time mode is on, Space is the Shootdodge instead of a jump: no aim needed, it dives the way you hold or straight forward (Shift + Space works there too). The dive's own slow-mo takes over from the mode, as in Max Payne 2. Outside the mode, and with a weapon that doesn't arm the dive, Space is a normal jump.
[*][b]Cinematic polish:[/b] FOV pull-back, a whoosh on entry and a music duck (in the dive and in Bullet Time mode), each switchable.
[*][b]The Max Payne 2 loadout:[/b] twin Militech Lexington power pistols (they qualify for Double Trouble), a long coat, a formal shirt, trousers and shoes, from vanilla items, granted once per save to male or female V. You equip them yourself.
[*][b]A text from Max Payne:[/b] once per save, Max Payne himself texts V. A real SMS thread in the phone's Messages app, in his over-the-top noir narration, explaining how to Shootdodge between genuine lines from Max Payne 1 and 2. It never re-sends on reload.
[*][b]Debug overlay:[/b] every number is a slider or tick in the CET overlay: slow-mo factor, FOV, music, V's speed in slow-mo and more.
[*][b]Safe:[/b] slow-mo, FOV and music always return to normal on landing, death, pause or disabling the mod.
[/list]
[img]IMAGE_3_URL[/img]

[size=5][b]Known limitations[/b][/size]
[list]
[*]The optional lie-down landing is camera-only: V's body and hitbox stay standing, because Cyberpunk has no prone stance. There is no yellow screen tint in Bullet Time mode (no known CET lever).
[*]There is no dive animation (first person shows no body), and no tie, which the game lacks.
[*]Dual wielding comes from the game's Double Trouble perk and has not yet been checked in game with ShootDodge.
[*]Ambience low-pass audio events are blank by default, so only the music volume is ducked.
[*]A gamepad's turn speed follows slow-mo only if you untick "All of V at normal speed" in the overlay (it is on by default).
[/list]

[size=5][b]Requirements[/b][/size]
[list]
[*]Cyberpunk 2077 (PC)
[*][url=https://www.nexusmods.com/cyberpunk2077/mods/107]Cyber Engine Tweaks[/url]
[*][url=https://www.nexusmods.com/cyberpunk2077/mods/1511]redscript[/url]
[*][url=https://www.nexusmods.com/cyberpunk2077/mods/24949]Phone Extension[/url] (optional, for Max Payne's text; needs Codeware + redscript)
[*][url=https://www.nexusmods.com/cyberpunk2077/mods/7780]Codeware[/url] (only if you install Phone Extension; needs RED4ext)
[*][url=https://www.nexusmods.com/cyberpunk2077/mods/4575]Input Loader[/url] (optional, needs RED4ext: makes the / key the default Bullet Time key)
[/list]
ShootDodge itself needs no TweakXL, ArchiveXL or Codeware. Phone Extension is optional and install order does not matter: without it the phone script compiles to nothing, only Max Payne's text is missing, and no other redscript mod is affected. Input Loader is optional too: without it the / key does nothing and you bind Bullet Time in CET instead.

[b]Troubleshooting:[/b] A "REDScript compilation has failed" popup that names PhoneExtension means Codeware is missing: install Codeware or disable Phone Extension. Any redscript failure stops every redscript mod loading, ShootDodge's included.

[size=5][b]Install[/b][/size]
[list=1]
[*][b]Vortex:[/b] Mod Manager Download. It installs and deploys on its own, no prompts. [b]Manual:[/b] extract the zip into your Cyberpunk 2077 folder (it contains [i]bin[/i] and [i]r6[/i]).
[*]Start the game, open the CET overlay, and tick [b]Enabled[/b] in the ShootDodge window. It starts off each session.
[*]Bullet Time mode is on [b]/[/b] (slash, main keyboard or numpad) by default with Input Loader installed. Without Input Loader, or for another key, bind it in the CET overlay's Bindings tab. Do not use V, it summons your vehicle.
[*]Check your phone a few seconds in. Max has something to say.
[/list]
Uninstall in Vortex, or delete [i]bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge[/i], [i]r6/scripts/ShootDodge[/i] and [i]r6/input/ShootDodge.xml[/i].

[size=5][b]Shout outs[/b][/size]
[list]
[*][b]Remedy Entertainment[/b] and [b]Max Payne 2: The Fall of Max Payne[/b] for the move this recreates.
[*][b]CD PROJEKT RED[/b] for Cyberpunk 2077, and the Cyber Engine Tweaks team for making this possible.
[*][b]r457 and gh057[/b] for the Phone Extension framework.
[*]Max Payne's lines are quoted from Remedy's games (written by Sam Lake); every quote is listed with its source in the mod's design notes.
[*]Code written with an AI model (Claude).
[/list]

Made by MindAttic. This is an unofficial fan mod.
```
