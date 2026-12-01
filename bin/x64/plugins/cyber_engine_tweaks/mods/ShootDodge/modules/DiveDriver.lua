-- DiveDriver: CET glue that turns a detected combo into the Shootdodge leap (C2SD-T7).
--
-- On a combo trigger, while the state machine is in NONE:
--   1. read the camera's heading and work out the dive direction from the held movement input
--      (modules/Dive.lua does the math);
--   2. fire NONE -> DIVING on the state machine (the only legal way in, so a combo mid-dive is
--      refused there even if the input layer let one through);
--   3. queue ONE PSMImpulse on V: the game's own locomotion impulse, layered on the stock jump the
--      same button press already starts (no custom animation; see docs/DESIGN.md). It folds in
--      Dive's launchLift (-1.5 m/s, a low flat arc) and launchSpeed (8.5 m/s forward) (C2SD-T65).
-- After that the game's own jump arc carries V. C2SD-T61..T63: per-frame impulses jolt V in game,
-- so the mid-air glide, the slam and the direction lock are all disabled in Dive's config
-- (glideSec 0, slamSpeed 0, lockGain 0) and the per-frame calls below are inert. Every frame of
-- the dive it still drives the state machine, tracks the arc (a "dive arc" line goes to
-- scripting.log when the dive ends, C2SD-T65) and ends the dive once V has landed. It never touches
-- the camera or aim: V stays first person and free to look and shoot anywhere while flying.
--
-- C2SD-T10 ground contact: the driver owns both DIVING and AIRBORNE. The frame V actually leaves
-- the ground it fires DIVING -> AIRBORNE (launch). C2SD-T63 landing rule: V has landed only after it
-- has come down (fallen) and stopped vertically, or after LAND_STILL_SEC (0.1 s) of stillness (a
-- ledge it never fell to), so the arc's apex no longer ends the dive and its slow-mo mid-air; Dive:Update
-- also rejects grazes. The frame the landing is confirmed it fires land -> PRONE, whatever input is
-- held, and records one landing event with whether a movement input was held at impact
-- (`lastLanding`, for the get-up in C2SD-T12, modules/GetUpDriver.lua). The default landing is on
-- V's feet with the momentum kept (C2SD-T62: no fake slide, no camera drop); with the overlay's
-- Max Payne 2 landing option (C2SD-T68, Prone slide = false) V lies prone until a fresh direction
-- press. PRONE itself is driven by ProneDriver (C2SD-T11), until the get-up takes over. A dive that
-- never lifts off or hits the time cap is not a landing and still aborts to NONE.

local Dive = require("modules/Dive")
local PlayerGlue = require("modules/PlayerGlue") -- C2SD-T96

local DiveDriver = {
  dive = Dive.new(),
  lastPos = nil,
  lastEnd = nil, -- { reason, time } of the most recent dive, for the overlay
  lastError = nil,
  impulseOk = nil, -- whether the last impulse was queued successfully
  -- Ground check, injected from modules/PlayerGlue.lua so every mechanic uses one definition of "grounded".
  isGrounded = function() return true end,
  -- C2SD-T10: whether a movement input is held right now (held, magnitude), injected from the
  -- combo detector, which tracks MoveX/MoveY at all times.
  isMoveHeld = function() return false, 0 end,
  -- C2SD-T10: the most recent landing { index, time, moveHeld, moveMagnitude, airTime, grazes }
  -- and the number of landings this session.
  lastLanding = nil,
  landingCount = 0,
  landingListeners = {},
}

-- C2SD-T10: fn(landing) is called once per landing, right after AIRBORNE -> PRONE.
function DiveDriver.AddLandingListener(fn)
  table.insert(DiveDriver.landingListeners, fn)
end

-- C2SD-T50: V counts as airborne this far above the launch point (m), or falling faster than
-- this (m/s, game time).
local AIR_HEIGHT = 0.08
local AIR_FALL_SPEED = 0.5
-- C2SD-T61/T62: below this vertical speed (m/s) V counts as stopped vertically (on the ground),
-- and mid-glide V can only land this close to (or below) the launch height (m).
local AIR_STILL_SPEED = 0.3
-- C2SD-T63: stillness this long (s) counts as a landing even without a fall first.
local LAND_STILL_SEC = 0.1

local function queueImpulse(player, x, y, z)
  local ok, err = PlayerGlue.QueueImpulse(player, x, y, z)
  DiveDriver.impulseOk = ok
  if not ok then DiveDriver.lastError = "impulse: " .. tostring(err) end
  return ok
end

-- Called from the combo listener. Returns true when a dive started.
function DiveDriver.Start(machine, trigger)
  if not machine:Can("dive") then
    -- Mid-dive (or any non-NONE state): record the refusal, don't re-launch.
    machine:Fire("dive", "combo while " .. machine.state)
    return false
  end
  local player = Game.GetPlayer()
  if player == nil then return false end

  local fx, fy = PlayerGlue.CameraForward(player)
  if fx == nil then
    DiveDriver.lastError = "no camera heading"
    return false
  end
  local impulse, why = DiveDriver.dive:Launch(trigger.moveX, trigger.moveY, fx, fy)
  if impulse == nil then
    DiveDriver.lastError = why
    return false
  end

  machine:Fire("dive", string.format("move %.2f, %.2f", trigger.moveX, trigger.moveY))
  if not queueImpulse(player, impulse.x, impulse.y, impulse.z) then
    DiveDriver.dive:Clear()
    machine:Fire("abort", "impulse failed")
    return false
  end
  DiveDriver.lastPos = PlayerGlue.WorldPosition(player)
  -- C2SD-T50: the launch height, for the physical airborne check in Update.
  DiveDriver.launchZ = DiveDriver.lastPos and DiveDriver.lastPos.z or nil
  DiveDriver.wasFalling = false -- C2SD-T63
  DiveDriver.stillTime = 0
  DiveDriver.arc = { vz = {}, peak = 0 } -- C2SD-T65: arc telemetry, printed when the dive ends
  DiveDriver.lastError = nil
  return true
end

-- Call every onUpdate while the mod is enabled (after machine:Update).
function DiveDriver.Update(machine, deltaTime)
  local dive = DiveDriver.dive
  if not dive.active then return end
  if not (machine:Is("DIVING") or machine:Is("AIRBORNE")) then
    -- Something else (reset, abort, the driver timeout) took the state away: let go.
    DiveDriver.Cancel()
    return
  end
  machine:Drive()

  local player = Game.GetPlayer()
  if player == nil then
    DiveDriver.Cancel()
    machine:Fire("abort", "player gone")
    return
  end

  -- Direction lock: estimate V's horizontal velocity from the frame's movement and push back
  -- onto the locked line.
  local pos = PlayerGlue.WorldPosition(player)
  local vz = nil
  if pos and DiveDriver.lastPos and deltaTime and deltaTime > 0 then
    local vx = (pos.x - DiveDriver.lastPos.x) / deltaTime
    local vy = (pos.y - DiveDriver.lastPos.y) / deltaTime
    if pos.z and DiveDriver.lastPos.z then vz = (pos.z - DiveDriver.lastPos.z) / deltaTime end
    -- C2SD-T63: per-frame pushes jolt V (jaggy dive), so the lock only runs if lockGain > 0.
    if (dive.config.lockGain or 0) > 0 then
      local cx, cy = dive:Correction(vx, vy)
      if cx then queueImpulse(player, cx, cy, 0) end
    end
    DiveDriver.lastVel = { x = vx, y = vy }
  end
  DiveDriver.lastPos = pos

  -- C2SD-T10: sample the held movement input the same frame as the ground check, so the landing
  -- records what was held at impact.
  local moveHeld, moveMagnitude = DiveDriver.isMoveHeld()
  -- C2SD-T50: in game the locomotion-state check never reported V airborne (every dive aborted
  -- with "never left the ground"), so V's own motion decides too: off the ground while clearly
  -- above the launch point or falling. Either check saying airborne counts.
  local grounded = DiveDriver.isGrounded(player)
  if pos and pos.z and DiveDriver.launchZ then
    local above = pos.z - DiveDriver.launchZ
    local arc = DiveDriver.arc
    if arc then
      if above > arc.peak then arc.peak = above end
      if vz ~= nil and #arc.vz < 6 then arc.vz[#arc.vz + 1] = string.format("%.1f", vz) end
    end
    local still = vz ~= nil and vz > -AIR_FALL_SPEED and vz < AIR_STILL_SPEED
    if vz ~= nil and vz < -AIR_FALL_SPEED then DiveDriver.wasFalling = true end
    DiveDriver.stillTime = still and (DiveDriver.stillTime or 0) + (deltaTime or 0) or 0
    if not dive.leftGround then
      -- Lift-off: clearly above the launch point, or falling (stepped off an edge).
      if above > AIR_HEIGHT or (vz ~= nil and vz < -AIR_FALL_SPEED) then grounded = false end
    else
      -- C2SD-T62 / C2SD-T63: landed once V stops moving vertically, at any height, but only after
      -- coming down (the arc's apex also has vz near 0 and was ending the dive mid-air), or after
      -- staying still for LAND_STILL_SEC (a dive onto a ledge that never fell).
      grounded = grounded and still
        and (DiveDriver.wasFalling or DiveDriver.stillTime >= LAND_STILL_SEC)
    end
  end
  DiveDriver.lastGrounded = grounded
  local reason = dive:Update(deltaTime, grounded, vz)
  if reason == nil then
    -- C2SD-T10: V has really left the ground -> AIRBORNE (once; refused harmlessly otherwise).
    if dive.leftGround and machine:Is("DIVING") then machine:Fire("launch", "left the ground") end
    -- C2SD-T61 / C2SD-T63: float the low glide (open loop), then slam V down once it is over.
    local px, py, pz = dive:AirImpulse(vz, deltaTime)
    if px then queueImpulse(player, px, py, pz) end
    return
  end

  DiveDriver.lastEnd = { reason = reason, time = machine.clock }
  -- C2SD-T65: how the arc really went (verifies the launch push's lift cut in game).
  if DiveDriver.arc then
    print(string.format("[ShootDodge] dive arc: vz after launch %s m/s; peak %.2f m; air %.2fs",
      table.concat(DiveDriver.arc.vz, ", "), DiveDriver.arc.peak, dive.airTime))
    DiveDriver.arc = nil
  end
  DiveDriver.lastPos = nil
  local vel = DiveDriver.lastVel
  DiveDriver.lastVel = nil
  if reason ~= Dive.End.landed then
    machine:Fire("abort", "dive over: " .. reason)
    return
  end
  -- C2SD-T49: hit the ground and stay there: cancel the leap's horizontal speed on impact.
  local stop = dive.config.landingStop or 0
  if vel and stop > 0 then queueImpulse(player, -vel.x * stop, -vel.y * stop, 0) end

  -- C2SD-T10: the landing. Every dive that lands goes prone, held input or not.
  DiveDriver.landingCount = DiveDriver.landingCount + 1
  local landing = {
    index = DiveDriver.landingCount,
    time = machine.clock,
    moveHeld = moveHeld and true or false,
    moveMagnitude = moveMagnitude or 0,
    airTime = dive.airTime,
    -- C2SD-T53: the slide that follows carries on along the dive line at the landing speed.
    dirX = dive.dirX, dirY = dive.dirY,
    speed = vel and math.sqrt(vel.x * vel.x + vel.y * vel.y) or 0,
    grazes = dive.grazes,
  }
  DiveDriver.lastLanding = landing
  machine:Fire("land", landing.moveHeld and "landed, movement held" or "landed, no movement held")
  for _, fn in ipairs(DiveDriver.landingListeners) do
    local ok, err = pcall(fn, landing)
    if not ok then print("[ShootDodge] landing listener error: " .. tostring(err)) end
  end
end

function DiveDriver.Cancel()
  DiveDriver.dive:Clear()
  DiveDriver.lastPos = nil
  DiveDriver.lastVel = nil
  DiveDriver.launchZ = nil
end


-- C2SD-T97: this driver's section of the CET debug overlay (C2SD-T7/T10: the dive and its landing); init.lua calls it in order.
function DiveDriver.DrawOverlay()
  local dive = DiveDriver.dive
  if dive.active then
    ImGui.Text(string.format("Dive: locked dir %.2f, %.2f | air %.2fs", dive.dirX, dive.dirY,
      dive.airTime))
  elseif DiveDriver.lastEnd then
    ImGui.Text(string.format("Last dive ended: %s", DiveDriver.lastEnd.reason))
  end
  if DiveDriver.lastError then
    ImGui.Text(string.format("Dive problem: %s", DiveDriver.lastError))
  end
  -- C2SD-T10: one landing event per dive, with the held-movement flag at impact.
  local landing = DiveDriver.lastLanding
  ImGui.Text(string.format("Landings: %d%s", DiveDriver.landingCount,
    landing and string.format(" | last #%d at %.2fs: movement %s (%.2f), air %.2fs, grazes %d",
      landing.index, landing.time, landing.moveHeld and "held" or "not held",
      landing.moveMagnitude, landing.airTime, landing.grazes) or ""))
end

return DiveDriver
