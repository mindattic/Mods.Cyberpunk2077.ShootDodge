# Testing in game

A checklist for confirming the mod works, one case at a time. Every expected result below matches what
the code does today; if the game shows something else, that's a bug worth a ticket. Note each result in
the table at the end. Cases marked **(M)** and **(F)** are run once on a male V and once on a female V.

## Setup

1. Install Cyber Engine Tweaks and redscript (Phone Extension plus Codeware and RED4ext too, for the text cases; Phone Extension needs Codeware; it may go in before or after ShootDodge;
   RED4ext + Input Loader too, for the `/` default key, cases I3-I3d), then ShootDodge: the release zip
   through Vortex (section N) or extracted into the game folder, or from the repo copy
   `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/`, `r6/scripts/ShootDodge/` and `r6/input/` into the game's
   matching folders (see the README).
2. Start the game with Cyber Engine Tweaks installed. Load a save in an area with room to move and a few
   enemies (or a training dummy).
3. Open the CET overlay and find the **ShootDodge** window. Tick **Enabled** (it starts off every session).
   Keep the overlay open for the cases that read it; close it for a few play-feel cases.
4. Logs: the CET console and `cyber_engine_tweaks.log`. Search for `[ShootDodge]`. Healthy lines are
   `[ShootDodge] loaded`, `state X -> Y`, `combo detected`, `landing #N`, `get-up ...`. Lines ending in
   `error` or the overlay's "... problem:" lines are failures.
5. Have on hand: a pistol (the loadout's Lexington is fine), a revolver or SMG if you have one, a rifle or
   shotgun, a sniper rifle, and melee or fists. For section P (dual wielding), a V with Cool 9 and the
   **Double Trouble** perk (game 2.5 or later) and the loadout's two Lexingtons.

Abbreviations: **combo** = Shift + Space (either Shift), with or without a movement direction. **Overlay** = the ShootDodge window.

## A. Install and loading

**A1. The mod loads.** Start the game and open the CET overlay.
Expected: a **ShootDodge** window exists with an "Enabled" tick (off) and State reads `NONE`. The console
shows `[ShootDodge] loaded`.

**A2. No errors.** Load a save and play for a minute.
Expected: no `[ShootDodge] ... error` lines in the console and no "... problem:" lines in the overlay.

**A3. Overlay only while open.** Close the CET overlay.
Expected: the ShootDodge window disappears, but the hourglass (case I1) stays on screen.

## B. Input detection (C2SD-T5)

**B1. No false triggers.** Enabled. For about 1 minute with the overlay open, jump (Space) alone, Shift
alone, aim alone, move alone, aim and move without jumping, and jump while moving and aiming.
Expected: the Combo line's detected count stays 0, and "Last jump not a combo" gives a sensible reason
(for example "Shift not held").

**B2. The real combo.** Equip a pistol. Stand still on the ground, hold forward, press Shift + Space together (no aim).
Expected: exactly one trigger: the detected count goes from 0 to 1, the console prints one `combo detected`
line with the move direction, and V leaps.

**B3. Shift alone and Space alone.** Press Shift alone, then Space alone, on the ground.
Expected: no dive; Space is a normal jump and "Last jump not a combo" says "Shift not held".

**B4. Cooldown.** Complete a dive and get up, then repeat the combo within a second of the previous
trigger.
Expected: refused with "cooldown" if inside the second; works after it.

**B5. Shift while moving.** Run forward (sprinting), then press Shift + Space, and also tap Shift then Space.
Expected: a Shootdodge each time. There is no vanilla dodge dash and no input caveat; sprinting into the dive
is the intended feel.

**B6. Either Shift.** Stand still, press Left Shift + Space (Toggle Sprint), then Right Shift + Space (Sprint,
hold). Repeat with Input Loader installed and removed.
Expected: a Shootdodge each time; Shift is read from Sprint, Toggle Sprint or the mod's `ShootDodgeModifier`
action (IK_LShift / IK_RShift).

## C. State machine (C2SD-T6)

**C1. NONE through normal play.** Enabled, play normally for several minutes without using the combo
(walk, sprint, jump, aim, shoot, driving).
Expected: State reads `NONE` the whole time and the combo's detected count doesn't rise.

**C2. Order of states.** Do one full dive and get up.
Expected: the state goes `NONE -> DIVING -> AIRBORNE -> PRONE -> GETUP -> NONE`, each line printed in the
console, and "Last change" in the overlay shows the latest.

**C3. Never stuck.** Do a dive, then at several points (in the air, prone, mid get-up) untick Enabled;
separately, reload CET (CET's reload) mid-dive.
Expected: State returns to `NONE`, world speed returns to normal, the camera returns to standing height.

**C4. Refused events.** Press the combo while a dive is in progress (in the air or prone).
Expected: nothing happens; no second dive starts.

## D. The dive (C2SD-T7) (M) (F)

**D1. Strafe left.** Strafe left, press Shift + Space.
Expected: V leaves the ground moving left of where the camera faced; the overlay reads `DIVING`, then
`AIRBORNE`, with a dive direction line.

**D2. Strafe right.** As D1 to the right.
Expected: V leaps right.

**D3. Backpedal.** Hold back, press Shift + Space.
Expected: V leaps backward.

**D4. Forward and diagonal.** Forward, then forward-left.
Expected: V leaps forward, then diagonally.

**D5. Direction set at launch.** In the air, press other directions and the opposite direction.
Expected: the line is set by the one launch push (C2SD-T63 turned the per-frame direction lock off; C2SD-T100 removed it), so
pressing keys adds no push from the mod. Whatever small steering the game's own air control gives is not a failure.

**D6. Free aim.** In the air, turn the camera and aim at something.
Expected: the camera turns freely and the shot goes where you aim.

**D7. First person.** Throughout D1-D6.
Expected: the camera never leaves first person.

**D8. No re-trigger.** Repeat the combo mid-air.
Expected: nothing happens; State is unchanged.

**D9. Blocked.** Try the combo in the air (after a normal jump), in a vehicle, and with no direction held.
Expected: no dive in each case; "Last jump not a combo" gives "airborne", "blocked" or "no movement
direction".

**D10. Blocked leap.** Aim and dive straight at a wall from close range.
Expected: no crash; the dive ends cleanly within about 0.6 s ("Last dive ended" in the overlay) and State
returns to `NONE`.

## E. Bullet-time (C2SD-T8)

**E1. World slows.** Dive.
Expected: enemies, NPCs, projectiles and the environment visibly slow; the overlay shows World time
`0.05x (slowed)`.

**E2. Clears on landing.** Dive and land.
Expected: World time returns to `1.00x` the frame V touches down; no lingering slow-mo.

**E3. Pause mid-dive.** Dive, open the pause menu while airborne, wait, then resume.
Expected: the world isn't stuck slowed after resume. While paused the overlay says "game paused". If V
is still in the air on resume the slow-mo returns and ends on landing; if V landed while paused it stays
normal.

**E4. Death.** Dive while taking damage until V dies (or use a safe way to die).
Expected: slow-mo does not persist after death.

**E5. Time scale slider.** Set Time scale to 0.5, dive, then to 0.01, dive, then 1.00, dive. The slider minimum is 0.01 and the default is 0.05.
Expected: the world speed follows the slider each time. At 1.00 the dive still happens at normal speed,
with no slow-mo.

**E6. Bullet-time tick.** Untick Bullet-time, dive.
Expected: the dive happens with no slow-mo; re-tick it and slow-mo returns.

## F. Aim and fire stay fast (C2SD-T9)

**F1. Fire rate.** Dive and fire a pistol continuously, with the world slowed.
Expected: shots fire at the same cadence as when not diving (count the shots per second against normal
fire) while everything else is visibly slow.

**F1b. V at full speed (C2SD-T53).** Dive with the weapon holstered or lowered, then draw/raise and aim down
sights in the air.
Expected: V's own draw, raise and aim animations run at normal speed and the weapon is ready at once
(not at 5%). The overlay says "V yes" and the tick "All of V at normal speed" is on by default.

**F2. Aim speed with the mouse.** In the dive, flick the mouse.
Expected: the camera turns at normal speed.

**F3. Things that stay slow.** Watch bullets and enemies.
Expected: all slowed to 5%. V's own dive arc is NOT slowed (about 0.7 s, full speed) while V is exempt.
Untick "All of V at normal speed" and dive again: V's arc and raise/aim animations now crawl with the world,
only the weapon's fire stays fast.

**F4. Weapon swap.** Swap between two allowed weapons during the dive.
Expected: the new weapon fires at full cadence too (the overlay "Exempt now: weapons 1").

**F5. Gamepad.** On a pad, dive and turn.
Expected: turning is at normal speed (V is exempt by default). Untick "All of V at normal speed" and turning
is slow (known limitation), but V's fall arc is slowed too.

**F6. Exemption clears.** Land.
Expected: the overlay says "Exempt now: weapons 0 | V no" (it read "V yes" during the dive); the weapon fires normally.

## G. Landing (C2SD-T10)

**G1. One landing per dive.** Dive and land, movement released.
Expected: the Landings count rises by exactly 1; the console prints one `landing #N` line saying
"movement not held".

**G2. Held flag.** Dive and keep holding a direction through the touchdown.
Expected: one landing line saying "movement held". V lands on their feet with the momentum kept (see H1s).

**G6. Low flat leap (C2SD-T65).** Dive on flat ground, watch from a mirror or the overlay's height readout.
Expected: a low, flat arc like Max Payne 2's, from one launch impulse with a -1.5 m/s lift cut (`launchLift`) and 8.5 m/s
forward (`launchSpeed`): about 0.73 s in the air, about 6 m of travel, a peak of about 0.6 m. There is no mid-air slam
(`slamSpeed` 0) and no glide (`glideSec` 0); the arc after the launch is the game's own. V is not jolted at any point.

**G7. Airborne detection.** Dive repeatedly (10 times) on flat ground.
Expected: no dive aborts with "never left the ground"; airborne is detected from V's height above the launch
point (more than 0.08 m) or a fall speed above 0.5 m/s, since the PSM locomotion check never reports it.

**G3. Always PRONE first.** Each landing in G1-G2.
Expected: State goes to `PRONE` either way (internally; with the default feet landing it lasts about 0.15 s with no camera drop),
then `GETUP` and `NONE`, never directly to `NONE`.

**G4. Graze.** Dive past a low obstacle or ledge so V clips it mid-air.
Expected: no early landing: the dive carries on (the landing line shows grazes counted) and slow-mo lasts
until the real touchdown.

**G5. Cap.** (Optional) Dive off a very high ledge.
Expected: it lands whenever V touches down, or aborts to `NONE` at the 4 second cap; slow-mo still clears.

## H. Landing, prone option and get-up (C2SD-T11, C2SD-T12, C2SD-T53, C2SD-T62, C2SD-T68) (M) (F)

The default landing (Prone `slide = true`, the overlay's lie-down tick OFF) is on V's feet. C2SD-T62 removed the fake slide
(the camera drop to crouch height, the pushes along the dive line and the get-up speed cap): `slideEyeDrop` 0, `slideDrive` false,
`maxScrambleSpeed` 100. H1-H9 below describe the prone option, the overlay's **Max Payne 2 landing: lie down and fire until
you move** tick (C2SD-T68, `slide = false`), except where H1s-H4s say otherwise. Internally a landing is still the `PRONE` state.

**H1s. Feet landing.** Dive forward (or any direction) and land, with the tick off.
Expected: V lands on their feet and keeps the dive's momentum through the game's own physics: no camera drop, no pushes, no
braking, control back at once. State passes through `PRONE` for about 0.15 s, then `GETUP`, `NONE`. Slow-mo ended on impact,
V looks and shoots freely the whole way.

**H2s. Landing detection (C2SD-T63).** Dive repeatedly; also dive onto a low ledge (V lands higher than the launch point).
Expected: slow-mo and the dive never end at the arc's apex, mid-air. A landing counts only after V has come down (fallen) and
stopped vertically, or after 0.1 s of stillness (the ledge case).

**H3s. Dive arc log (C2SD-T65).** Check `scripting.log` after a dive.
Expected: one line per dive, `[ShootDodge] dive arc: vz after launch ...; peak ... m; air ...s`.

**H4s. Option on (C2SD-T68).** Tick **Max Payne 2 landing: lie down and fire until you move** in the overlay and dive.
Expected: V lies prone as in H1-H9 below (the tick sets Prone `slide = false`; it is off by default and not saved between sessions).

**H1. Prone shooting.** (Lie-down tick on.) Dive, release movement before landing.
Expected: V ends prone: the first-person view drops close to the floor (eye about 0.4 m high) within a
fraction of a second. The overlay says Prone: down, with the eye height. Aim 360 degrees and fire.
V shoots in every direction without standing up.

**H2. No timer.** Stay prone for 30 seconds or more.
Expected: V stays prone and State stays `PRONE`.

**H3. Get up with a move key.** From prone, press forward.
Expected: State goes `PRONE -> GETUP -> NONE`; the camera rises over about 0.7 s while V scrambles a
short way in that direction at a capped speed; full control returns when it ends. First person throughout.

**H4. Any direction.** Repeat with left, right and back.
Expected: the get-up works with each.

**H5. Held through the landing.** (Lie-down tick on.) Dive and keep holding forward through touchdown.
Expected: V hits the ground and stays pinned prone; it does not get up on its own, however long the key is
held. Look and shoot freely. Releasing and then pressing forward stands V up.

**H6. Jump does not stand.** From prone, press jump only.
Expected: V stays prone.

**H7. Fresh press needed.** Dive while holding a direction. After landing keep holding it, then release it
and press it again.
Expected: V stays prone while the key is held; a press shorter than the first 0.25 s after impact does not
stand V up; a fresh press (release, then press) after that does.

**H8. Knocked off a ledge.** Go prone at a ledge edge and push V off (or roll over it).
Expected: after about 0.4 s of being off the ground, State aborts to `NONE` and the camera rises.

**H9. Eye drop slider.** Change Prone eye drop to 0.5 and 1.6, dive.
Expected: the camera's prone height changes to match.

**H10. Standing hitbox.** (Known limitation.) Lie prone in cover and let an enemy shoot.
Expected: V's collision is still standing, so shots hit as if standing. Note it only.

## I. Hourglass and Bullet Time mode (C2SD-T15)

**I1. HUD.** Close the CET overlay.
Expected: an hourglass shows in the lower left, full at the start, with white sand. It hides in menus and
while paused.

**I2. HUD toggle.** In the overlay, untick Hourglass HUD.
Expected: the hourglass hides; tick it and it returns.

**I3. The hotkey.** With Input Loader installed (and RED4ext), leave the CET binding
"Bullet-time mode (Max Payne 2, toggle)" **unbound**. The I4/I5 "hotkey" is **`/`**. Do not
use V for the CET binding: it summons the vehicle. Confirm `/` does nothing else on foot.
Expected: the binding is listed under ShootDodge and can be bound; the overlay line "Bullet Time key"
says "game key route: listening".

**I3a. `/` with no binding (C2SD-T37, C2SD-T39).** Input Loader installed, CET binding unbound, Enabled
ticked, on foot. Press `/`.
Expected: Bullet Time mode starts; press again, it stops. `red4ext/logs/input_loader.log` lists
`ShootDodge.xml` with no error; the overlay's "Bullet Time key" line counts the presses and says
"game press ... toggled". Main and Numpad Enter do nothing now. In a
vehicle and in menus, `/` does not toggle.

**I3b. Once per press (C2SD-T37).** Also bind `/` in the CET Bindings tab. Press it once,
then several times at a normal pace.
Expected: each press toggles exactly once (the overlay shows "... ignored (same press as ...)" for the
second route); the mode never flips on and straight back off.

**I3c. No Input Loader (C2SD-T37).** Remove Input Loader (or its `r6/input/ShootDodge.xml` effect:
disable the plugin), start the game, bind the CET binding to `/`.
Expected: no error at startup; the overlay says "0 presses (none = Input Loader missing?)" and
`/` toggles the mode through the CET binding alone, once per press. Unbind it again: `/` does nothing.

**I3d. Dialogue Enter (C2SD-T39).** On foot with Input Loader, pick a dialogue choice with
Enter, then press main and `/` in normal play.
Expected: Bullet Time does not toggle (the default is `/`, which no vanilla context uses).

**I4. Mode on.** Press the hotkey in normal play with Enabled ticked.
Expected: the world slows to the time scale; aim and fire stay fast; the hourglass sand drains from the
top bulb; the overlay says mode ON and the button reads "Stop bullet-time mode".

**I5. Mode off.** Press the hotkey again.
Expected: the world returns to normal at once and the sand stops draining and starts refilling.

**I6. Drain rate.** From full, leave the mode on.
Expected: it runs about 10 seconds, then ends on its own with the world back at normal speed, and the
overlay says "Bullet-time mode last ended" with the reason.

**I7. Won't start empty.** Press "Empty meter", then press the hotkey.
Expected: the mode doesn't start (under 2% sand).

**I8. Passive refill.** From empty, wait with the mode off.
Expected: the level climbs steadily to full in about 80 seconds.

**I9. Kills refill.** From a low level, kill an enemy.
Expected: the level jumps by about 15% (overlay "last +0.150"), Kills counted rises by 1, and the sand
turns yellow, fading back to white over a few seconds. Killing several in quick succession is yellower.
Level never exceeds full.

**I10. Not for non-V kills.** Watch an enemy killed by another NPC or by a car not driven by V.
Expected: no refill and the kills count doesn't rise.

**I11. A dive costs nothing.** Note the level, dive and land.
Expected: the level didn't go down (it only rises by regen); a dive with an empty hourglass still slows
time.

**I12. Dive ends the mode.** Turn the mode on, then do the combo.
Expected: the mode ends ("Bullet-time mode last ended" gives the dive as reason) and the dive slow-mo
carries on.

**I13. Mode can't start mid-dive.** Press the hotkey while airborne from a dive.
Expected: it does nothing.

**I14. Mode with slow-mo off.** Untick Bullet-time (or set Time scale to 1.00) and press the hotkey.
Expected: the mode refuses to start and the hourglass doesn't drain.

**I15. Pause.** Turn the mode on and open the pause menu.
Expected: the sand doesn't drain while paused and the world isn't stuck slowed after resume.

**I16. Persistence.** Note the level, save, reload the save.
Expected: the hourglass returns to about the saved level. A save made before the mod was installed starts full.

**I17. Disable ends the mode.** Turn the mode on and untick Enabled.
Expected: the mode ends and the world returns to normal.

**I18. Chain dives to empty.** Chain several dives, then try to enter the mode.
Expected: dives always slow time; only Bullet Time mode is refused with an empty hourglass.

## J. Weapon restriction (C2SD-T13)

**J1. Melee blocked.** Equip a katana and try the combo.
Expected: no trigger; "Last jump not a combo: weapon not allowed".

**J2. Pistol allowed.** Switch to a pistol and try it again without any restart.
Expected: it triggers normally.

**J3. Each type.** Try pistol, revolver, SMG, assault rifle, shotgun, LMG (all allowed), then melee weapon
and bare fists (blocked), and holstered or unarmed.
Expected: every ranged weapon triggers (see R5); melee and fists do not.

**J4. Swap on the fly.** Alternate allowed and blocked weapons within one session.
Expected: each jump follows the weapon equipped at that moment.

## K. Camera and audio polish (C2SD-T14)

**K1. FOV.** Dive and watch the camera.
Expected: the FOV widens by about 12 degrees over about 0.15 s while airborne, then returns smoothly
(about 0.25 s) after landing, to the exact FOV it had before. The overlay shows the FOV applied.

**K2. Whoosh.** Dive.
Expected: one whoosh plays on dive entry, exactly once per dive. The overlay's Play button plays it too.

**K3. Music duck.** Play with music audible (driving with the radio is good), then dive.
Expected: the music drops to about 35% of its volume during the dive and returns on landing.

**K4. Independent toggles.** Untick FOV pull-back, then Whoosh on dive, then Muffle music/ambience, one at a
time, dive each time.
Expected: only the unticked effect is missing; the other two still work.

**K5. Sliders.** Set Pull-back to 0 and 30; Music kept to 0 and 1.
Expected: each takes effect on the next dive (0 = no FOV change; 1 = no duck).

**K6. Both exit paths.** Dive then stay prone (lie-down tick on) or land on your feet; dive then get up.
Expected: all three effects start at dive entry and revert on landing in both cases. (The muffle also plays in Bullet Time mode, see T2.)

**K7. Abort and pause.** Untick Enabled mid-dive; pause mid-dive.
Expected: FOV and music return to normal.

**K8. Crash safety.** Mid-dive, reload CET or kill the game, restart and load.
Expected: your music volume is back to your own setting.

**K9. Low-pass events.** With the two event fields empty (default), dive.
Expected: no error; only the volume duck acts. (Optionally type event names in and confirm they play.)

## L. Max Payne 2 loadout (C2SD-T4) (M) (F)

**L1. First grant.** Load a save that never had the mod. Wait a couple of seconds, open the inventory.
Expected: two Lexington pistols, a coat, a formal shirt, formal trousers and formal shoes appear. The
overlay shows a granted result.

**L2. Equip.** Equip every piece.
Expected: they equip and render correctly on this V's body. Note the coat colour (a darker variant is a
note, not a failure) and that there is no tie.

**L3. Twin pistols.** Put one Lexington in hand and the other on the weapon wheel.
Expected: both are listed as separate items, and the equipped one passes the weapon gate (the combo works).

**L4. No duplicates.** Reload the save, restart the game, and reload CET.
Expected: nothing is added again.

**L5. Sold stays sold.** Sell the coat and reload.
Expected: it isn't given back.

**L6. Check loadout now.** Press the button.
Expected: nothing is added when the fact is set; the result line says it is already granted.

**L7. New save.** Start a new game or a different V and check the inventory.
Expected: the loadout is granted once again for that save.

Run L1-L7 on both a male V and a female V.

## M. Everything together

**M1. Combat run.** In a fight, dive, shoot a few enemies from the air, land and keep moving, shoot more
throughout, stand, and repeat with the hourglass mode in between.
Expected: no stuck slow-mo, no stuck camera, no console errors, and the hourglass refills with kills.

**M2. Save and load mid-states.** Save while prone, while in the air (if possible), and in Bullet Time mode,
then load.
Expected: on load State is `NONE`, the world is at normal speed and the camera at standing height.

## N. Vortex install (C2SD-T27)

Build the zip first: `powershell -ExecutionPolicy Bypass -File tools/package.ps1` (it prints the
entries). Use a Vortex profile with Cyber Engine Tweaks, redscript and Phone Extension already
installed, and no copy of ShootDodge in the game folder.

**N1. Zip layout.** Open `dist/ShootDodge-<version>.zip`.
Expected: only `bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/init.lua`, its `modules/*.lua`,
`r6/scripts/ShootDodge/*.reds` (the phone contact and `ShootDodgeBulletTimeKey.reds`) and `r6/input/ShootDodge.xml`. No docs, no `polish_restore.txt`, no `db.sqlite3`,
no logs.

**N2. Install From File.** In Vortex's Mods page, **Install From File** and pick the zip.
Expected: it installs with no "manual install", "fallback installer" or "install as-is" prompt. Vortex's
log (Settings > Vortex > open the log, or `%APPDATA%\Vortex\vortex.log`) has a `MultiType` line
for this mod.

**N3. Deploy.** Enable the mod and deploy.
Expected: `<game>/bin/x64/plugins/cyber_engine_tweaks/mods/ShootDodge/init.lua` and
`<game>/r6/scripts/ShootDodge/ShootDodgePhone.reds` and `<game>/r6/input/ShootDodge.xml` exist (as Vortex links), and nothing landed
anywhere else (no stray `bin` or `ShootDodge` folder at the game root).

**N4. It runs.** Start the game.
Expected: no redscript compile error at startup, and cases A1 and O1 pass.

**N5. Uninstall.** Disable and remove the mod in Vortex, then deploy.
Expected: the mod's files are gone from the game folder, and the game starts with no redscript error.

## O. Text from Max Payne (C2SD-T27)

Needs redscript, Phone Extension and Codeware (setup step 1). The text does not depend on the **Enabled** tick.

**O1. First text.** Load a save that never had the mod (or start a new game). Wait about 10 seconds
after V appears, unpaused.
Expected: the phone's "new message" notification pops with the sender **Max Payne** and the line
"The sun went down with practiced bravado." The overlay line reads `Text from Max Payne: sent`, and
the console shows `[ShootDodge] text from Max Payne sent to V's phone`.

**O2. A real phone text.** Open the phone (or use the notification's action) and go to Messages.
Expected: a **Max Payne** contact with an unread badge and the generic "unknown" avatar. Opening it
shows a thread of 14 texts from Max Payne, in his first person, ending with "The dead never check
their messages." No popup or on-screen banner text is used anywhere.

**O3. Content.** Read the thread.
Expected: it covers Shift + Space with a direction, (the texts may still say pistol/revolver/SMG only), the slow-mo with aim and fire at
full speed, landing (the in-game texts still describe prone) and shooting or moving/jumping to get up, holding the direction through the
landing, and binding Bullet Time in the overlay's Bindings tab with the hourglass (drains while on,
refills on its own and with kills, a shootdodge costs nothing).

**O4. Read state.** Close and reopen the phone's Messages.
Expected: the unread badge is gone after opening the thread once.

**O5. Never re-sent.** Save, reload that save, restart the game, and reload CET (overlay's Reload all
mods) in game.
Expected: no notification ever again on that save. The Max Payne thread is still in Messages (read),
and the overlay says `already sent for this save (read)`.

**O6. Unread survives a reload.** On a fresh save, let the text arrive, don't open it, save and
reload.
Expected: no new notification, and the thread is still there with its unread badge; the overlay says
`already sent for this save (unread)`.

**O7. Another save.** Load a different save that never had the mod.
Expected: the text arrives once for that save, as in O1.

**O8. Missing framework.** Remove Phone Extension only (keep ShootDodge's `.reds`) and load a save.
Expected: redscript compiles with no error (the phone script compiles to nothing), the game and all
other redscript mods work, no text, no on-screen substitute, and the overlay shows `Intro message
problem: phone route missing ...`. Put Phone Extension back afterwards.

**O9. Phone Extension without Codeware.** Install Phone Extension but remove Codeware.
Expected: a "REDScript compilation has failed" popup naming `PhoneExtension` (`GetInkSystem` not found);
no redscript mod loads, ShootDodge's included. Installing Codeware (or disabling Phone Extension) fixes it.

The overlay's **Re-send to phone** button (under **Texts from Max Payne**) pops the notification
again for retesting O2-O4 without a new save; it does not change the save's fact.

## P. Dual wielding with Double Trouble (C2SD-T30)

Needs game 2.5 or later and a V with Cool 9 and the **Double Trouble** perk (Cool tree). Equip one
Lexington in the primary weapon slot and the other in the secondary slot the perk adds, and draw them
so V holds one in each hand. Keep the overlay open.

**P1. Lexingtons qualify.** Open the inventory with the perk bought.
Expected: the second Lexington can go in the secondary (dual-wield) slot; drawn, V holds both.

**P2. The combo arms.** With both guns drawn, do the combo.
Expected: it triggers and V leaps (the combo's detected count rises by 1).

**P3. Both guns at full cadence.** Dive and fire continuously.
Expected: both guns fire at the same cadence as out of the dive while the world is slowed; the overlay
reads "Exempt now: weapons 2".

**P4. Clears on landing.** Land.
Expected: "Exempt now: weapons 0 | V no", and the world and both guns are back at normal speed.

**P5. Clears on weapon swap.** Dive with both guns, then swap to a single weapon (or holster) mid-dive.
Expected: the count follows what is held (1, or 0 when holstered), and on landing it reads 0. Swap back
to the pair in a later dive and it reads 2 again.

**P6. Clears on a CET reload.** Dive with both guns and reload CET mid-dive, then trigger a game slow-mo
(Kerenzikov or Sandevistan) after landing.
Expected: both guns slow with the world under the game's own slow-mo (neither was left exempted).

**P7. Off-hand not allowed.** (Only if a mod such as Dual Wield Any Weapon lets you pair a pistol with
a non-allowed gun.) Hold the pair and do the combo.
Expected: no trigger; "Last jump not a combo: weapon not allowed (off-hand ...)".

**P8. Single weapon unchanged.** Unequip the secondary gun and repeat B2, F1 and F6.
Expected: exactly as before ("Exempt now: weapons 1" during the dive).

**P9. Independent Pistol Controls (optional, untested).** If you use
[Independent Pistol Controls](https://www.nexusmods.com/cyberpunk2077/mods/35649), note whether the
combo still detects Shift + Space and whether each gun fires at full cadence in the dive.
Expected: note the result only; it is not a requirement.

## Q. Space is the Shootdodge in Bullet Time mode (C2SD-T38)

Enabled, a pistol drawn, a full hourglass (overlay **Refill meter**), the Bullet Time hotkey bound
(case I3). Keep the overlay open.

**Q1. Overlay hint.** Start Bullet Time mode.
Expected: the overlay shows "Space = Shootdodge (Bullet Time)" under the Combo line; stop the mode and
the line disappears.

**Q2. Space with a direction.** Start Bullet Time mode, hold strafe left (no aim, no Shift), press Space.
Expected: V dives left relative to the camera, locked as usual; the detected count rises by 1, the
mode ends ("Bullet-time mode last ended: shootdodge") and the dive's slow-mo carries on to the landing.

**Q3. Space with no direction.** Start Bullet Time mode, stand still, no aim, press Space.
Expected: V dives straight forward (where the camera faces); the console's `combo detected` line
shows move 0.00, 1.00.

**Q4. Disallowed weapon.** Draw a rifle or shotgun (or fists), start Bullet Time mode, press Space
(with and without a direction).
Expected: a normal jump, no dive; "Last jump not a combo: weapon not allowed (...)"; the mode stays on.

**Q5. Guards still apply.** In Bullet Time mode: press Space mid-air (jump first, then Space again),
and right after a Q2 dive's landing restart the mode and press Space within a second of the last
trigger.
Expected: no dive mid-air ("airborne"), none while prone or getting up (Space never stands V up), and
"cooldown" inside the second.

**Q6. Space outside Bullet Time mode.** Mode off, press Space alone, then with a direction held.
Expected: normal jumps, no dive ("Shift not held"); Shift + Space (B2) still works.

## R. Normal speed, lethal headshots, every ranged weapon (C2SD-T55, C2SD-T56, C2SD-T57)

**R1. V and weapon at normal speed.** Equip a gun, dive, and during the slow-mo draw, raise and fire it.
Expected: V and the weapon move at normal speed while the world is at 5%; the dive's air phase takes
about 0.7 s real time, not 4 s. CET's `scripting.log` has no repeated "exempt player" errors (one line
is fine if one lever failed, as long as the other worked).

**R2. ADS and reload mid-dive.** Mid-dive, aim down sights, fire, then reload.
Expected: all at normal speed, the reload completes at normal speed.

**R3. Lethal headshot mid-dive.** Dive at an ordinary enemy and shoot it in the head in the air.
Expected: it dies in one hit; the log shows "lethal headshots on".

**R4. Not lethal on foot, modifier removed.** Land, and shoot an enemy of the same type in the head from the
ground and after the landing.
Expected: normal headshot damage (not a one-hit kill); the log showed "lethal headshots off" the frame
the dive ended.

**R5. Every ranged weapon.** Dive with an assault rifle, a rifle, a shotgun, a sniper rifle and an LMG, hip
fire and aimed.
Expected: each dives; aim is not required.

**R6. Melee blocked.** Equip a katana, then bare fists, and try the combo.
Expected: no dive; "Last jump not a combo: weapon not allowed". Double Trouble pairs still work (section P).

## S. Max Payne 2 alignment: low flat dive, landing, Bullet Time depth (C2SD-T61 to T68)

**S1. One push.** Dive and watch V's movement closely, in slow-mo and after.
Expected: no jaggy motion: one launch impulse, then the game's own jump arc. The glide, slam and direction lock are off
(Dive `glideSec` 0, `slamSpeed` 0, `lockGain` 0).

**S2. Arc size.** Dive on flat ground five times and read the `dive arc` log lines (see H3s).
Expected: air about 0.7 s, peak about 0.6 m, about 6 m of travel, each time similar.

**S3. Bullet Time depth starts shallow.** Turn Bullet Time mode on with no recent kills (sand white).
Expected: world speed 0.35x in the overlay. V and the weapon stay at full speed.

**S4. Depth deepens with kills.** In the mode, kill enemies one after another.
Expected: world speed steps down in 0.05 increments toward 0.10x as the sand turns yellow (+34% per kill), and drifts back up as the
yellow fades (8% per second). It never goes below 0.10x in the mode.

**S5. The dive stays 0.05x.** Dive with the sand fully yellow, and start the mode while white then dive.
Expected: the dive is 0.05x each time (the mode ends when the dive starts, as before); the dive ignores the yellow.

**S6. Lie-down option.** Run H4s, H5 and H7.
Expected: as described there: prone, held until a fresh direction press; off by default.

## T. Audio muffle in Bullet Time mode (C2SD-T67)

**T1. Dive muffle.** Dive with music audible.
Expected: the music and ambience muffle during the dive and return on landing.

**T2. Mode muffle.** Turn Bullet Time mode on with music audible, then off.
Expected: the same muffle plays while the mode is on and clears when it ends or the pause menu opens. There is no yellow screen tint
(no known CET lever); that is not a bug.

## Results

| Case | Pass / Fail | Notes |
|---|---|---|
| A1 |  |  |
| A2 |  |  |
| A3 |  |  |
| B1 |  |  |
| B2 |  |  |
| B3 |  |  |
| B4 |  |  |
| B5 |  |  |
| B6 |  |  |
| B5 |  |  |
| C1 |  |  |
| C2 |  |  |
| C3 |  |  |
| C4 |  |  |
| D1 (M) |  |  |
| D1 (F) |  |  |
| D2 |  |  |
| D3 |  |  |
| D4 |  |  |
| D5 |  |  |
| D6 |  |  |
| D7 |  |  |
| D8 |  |  |
| D9 |  |  |
| D10 |  |  |
| E1 |  |  |
| E2 |  |  |
| E3 |  |  |
| E4 |  |  |
| E5 |  |  |
| E6 |  |  |
| F1 |  |  |
| F2 |  |  |
| F3 |  |  |
| F4 |  |  |
| F5 |  |  |
| F6 |  |  |
| G1 |  |  |
| G2 |  |  |
| G3 |  |  |
| G4 |  |  |
| G5 |  |  |
| H1 (M) |  |  |
| H1 (F) |  |  |
| H2 |  |  |
| H3 |  |  |
| H4 |  |  |
| H5 |  |  |
| H6 |  |  |
| H7 |  |  |
| H8 |  |  |
| H9 |  |  |
| H10 |  |  |
| I1 |  |  |
| I2 |  |  |
| I3 |  |  |
| I4 |  |  |
| I5 |  |  |
| I6 |  |  |
| I7 |  |  |
| I8 |  |  |
| I9 |  |  |
| I10 |  |  |
| I11 |  |  |
| I12 |  |  |
| I13 |  |  |
| I14 |  |  |
| I15 |  |  |
| I16 |  |  |
| I17 |  |  |
| I18 |  |  |
| J1 |  |  |
| J2 |  |  |
| J3 |  |  |
| J4 |  |  |
| K1 |  |  |
| K2 |  |  |
| K3 |  |  |
| K4 |  |  |
| K5 |  |  |
| K6 |  |  |
| K7 |  |  |
| K8 |  |  |
| K9 |  |  |
| L1 (M) |  |  |
| L1 (F) |  |  |
| L2 (M) |  |  |
| L2 (F) |  |  |
| L3 |  |  |
| L4 |  |  |
| L5 |  |  |
| L6 |  |  |
| L7 |  |  |
| M1 |  |  |
| M2 |  |  |
| N1 |  |  |
| N2 |  |  |
| N3 |  |  |
| N4 |  |  |
| N5 |  |  |
| O1 |  |  |
| O2 |  |  |
| O3 |  |  |
| O4 |  |  |
| O5 |  |  |
| O6 |  |  |
| O7 |  |  |
| O8 |  |  |
| P1 |  |  |
| P2 |  |  |
| P3 |  |  |
| P4 |  |  |
| P5 |  |  |
| P6 |  |  |
| P7 |  |  |
| P8 |  |  |
| P9 |  |  |
| Q1 |  |  |
| Q2 |  |  |
| Q3 |  |  |
| Q4 |  |  |
| Q5 |  |  |
| Q6 |  |  |
| R1 |  |  |
| R2 |  |  |
| R3 |  |  |
| R4 |  |  |
| R5 |  |  |
| R6 |  |  |
| S1 |  |  |
| S2 |  |  |
| S3 |  |  |
| S4 |  |  |
| S5 |  |  |
| S6 |  |  |
| T1 |  |  |
| T2 |  |  |
