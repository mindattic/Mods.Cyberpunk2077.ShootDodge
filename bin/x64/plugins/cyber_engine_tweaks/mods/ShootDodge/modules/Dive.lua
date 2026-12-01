-- Dive: the rules of the Shootdodge leap (C2SD-T7 / C2SD-US-D4).
--
-- Pure Lua, no CET or game API (the CET glue is modules/DiveDriver.lua), so the math and the
-- lifecycle can be exercised outside the game.
--
-- The leap goes the way V is *moving*, not the way V is aiming: the held movement axes
-- (x = strafe right, y = forward) are turned into a world direction using the camera's yaw at the
-- instant of launch, and the one launch push sets the line: no per-frame push steers, floats or
-- slams V afterwards (C2SD-T63: they jolt V in game; C2SD-T100 removed them), while the camera and
-- aim stay entirely free.
--
-- World axes follow the game: X and Y horizontal, Z up.

local Dive = {}
Dive.__index = Dive

Dive.defaults = {
  -- Horizontal speed added at launch (m/s), along the locked direction.
  launchSpeed = 8.5, -- C2SD-T65: up from 7.5 so the lower arc still covers ~6 m
  -- Upward speed added at launch (m/s), on top of the stock jump it rides on. C2SD-T49: 0, the
  -- Shootdodge is a low flat leap, not a full-height jump (it was 2.5, higher than a jump).
  -- C2SD-T65: negative: a downward cut folded into the one launch push, so the leap is low and
  -- flat like MP2's instead of the full stock jump arc (~1.2 m). No mid-air pushes (they jolt V).
  launchLift = -1.5,
  -- Below this movement-input magnitude there is no direction to lock, so no dive.
  minMoveMagnitude = 0.2,
  -- Grounded frames before this much air time don't count as the dive having landed (the stock
  -- jump needs a moment to actually leave the ground).
  minAirSec = 0.15,
  -- C2SD-T10: consecutive grounded frames needed before touchdown counts as the landing. A single
  -- grounded frame between airborne ones is a graze (clipping a low obstacle, a ledge lip) and
  -- the dive carries on. Counted in frames, not seconds, so slow-mo doesn't stretch the delay.
  landConfirmFrames = 2,
  -- C2SD-T10: a grounded reading while V is still rising faster than this (m/s, game time) is a
  -- graze too: the arc hasn't come down yet.
  maxLandingRiseSpeed = 1.0,
  -- If V never visibly leaves the ground (blocked by a wall, low ceiling) give up after this long.
  leaveGroundTimeoutSec = 0.6,
  -- Hard cap on a single dive, whatever the ground check says.
  maxDurationSec = 4.0,
}

-- Why a dive ended, reported to the state machine and the overlay.
Dive.End = {
  landed = "landed",
  noLiftOff = "never left the ground",
  timeout = "dive time limit",
}

local function length2(x, y)
  return math.sqrt(x * x + y * y)
end

function Dive.new(config)
  local self = setmetatable({}, Dive)
  self.config = {}
  for k, v in pairs(Dive.defaults) do self.config[k] = v end
  for k, v in pairs(config or {}) do self.config[k] = v end
  self:Clear()
  return self
end

function Dive:Clear()
  self.active = false
  self.dirX, self.dirY = 0, 0
  self.elapsed = 0
  self.airTime = 0
  self.leftGround = false
  -- C2SD-T10 ground contact: the current run of grounded frames, when it began (elapsed time of
  -- the touchdown frame), and how many runs were rejected as grazes.
  self.groundedFrames = 0
  self.touchdownAt = nil
  self.grazes = 0
end

-- World-space unit direction for movement input (moveX right, moveY forward) relative to a camera
-- looking along (forwardX, forwardY). The camera's pitch is ignored: only its yaw matters.
-- Returns x, y, or nil when there is no usable movement or camera heading.
function Dive.Direction(moveX, moveY, forwardX, forwardY, minMoveMagnitude)
  moveX, moveY = moveX or 0, moveY or 0
  if length2(moveX, moveY) < (minMoveMagnitude or Dive.defaults.minMoveMagnitude) then
    return nil
  end
  local fLen = length2(forwardX or 0, forwardY or 0)
  if fLen < 1e-4 then return nil end -- camera looking straight up/down: no yaw to build from
  local fx, fy = forwardX / fLen, forwardY / fLen
  -- Right of forward in a Z-up world: forward (0, 1) -> right (1, 0).
  local rx, ry = fy, -fx
  local x = moveX * rx + moveY * fx
  local y = moveX * ry + moveY * fy
  local len = length2(x, y)
  if len < 1e-4 then return nil end
  return x / len, y / len
end

-- Start a dive. Locks the direction and returns the launch impulse { x, y, z }, or nil (and the
-- reason) when there's no direction to dive in.
function Dive:Launch(moveX, moveY, forwardX, forwardY)
  local cfg = self.config
  local x, y = Dive.Direction(moveX, moveY, forwardX, forwardY, cfg.minMoveMagnitude)
  if x == nil then return nil, "no movement direction" end
  self:Clear()
  self.active = true
  self.dirX, self.dirY = x, y
  return { x = x * cfg.launchSpeed, y = y * cfg.launchSpeed, z = cfg.launchLift }
end

-- Advance the dive one frame. `vz` is V's vertical velocity (m/s, up positive, game time), or nil
-- when unknown. Returns an end reason (Dive.End.*) once the dive is over, else nil.
--
-- C2SD-T10 ground contact: the landing is the airborne -> grounded transition, confirmed once V
-- has stayed grounded for landConfirmFrames frames in a row without still rising. A shorter run
-- (a graze) is dropped and the airborne arc continues. touchdownAt keeps the first frame of the
-- run that confirmed, i.e. the actual moment of impact.
function Dive:Update(deltaTime, grounded, vz)
  if not self.active then return nil end
  local cfg = self.config
  deltaTime = deltaTime or 0
  self.elapsed = self.elapsed + deltaTime
  if not grounded then
    self.leftGround = true
    self.airTime = self.airTime + deltaTime
    if self.groundedFrames > 0 then self.grazes = self.grazes + 1 end
    self.groundedFrames = 0
    self.touchdownAt = nil
  elseif self.leftGround then
    -- C2SD-T20: no minimum airtime gate here; a short hop (low ceiling, step) must still land.
    -- Grazes are rejected by the rise-speed check and the landConfirmFrames run below.
    if vz ~= nil and vz > cfg.maxLandingRiseSpeed then
      -- Touching something while the arc is still going up: not a landing.
      if self.groundedFrames > 0 then self.grazes = self.grazes + 1 end
      self.groundedFrames = 0
      self.touchdownAt = nil
    else
      if self.groundedFrames == 0 then self.touchdownAt = self.elapsed end
      self.groundedFrames = self.groundedFrames + 1
    end
  end

  local reason
  if self.leftGround and self.groundedFrames >= cfg.landConfirmFrames then
    reason = Dive.End.landed
  elseif self.elapsed >= cfg.maxDurationSec then
    reason = Dive.End.timeout
  elseif not self.leftGround and self.elapsed >= cfg.leaveGroundTimeoutSec then
    reason = Dive.End.noLiftOff
  end
  if reason then self.active = false end
  return reason
end

return Dive
