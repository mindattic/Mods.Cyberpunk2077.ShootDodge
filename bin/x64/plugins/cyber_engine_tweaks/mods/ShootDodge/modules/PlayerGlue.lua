-- PlayerGlue: the one place the drivers ask the game about V (C2SD-T96).
--
-- CET glue, no rules: every read is pcall-guarded and answers nil (or a safe default) when the
-- game refuses, so a renamed API costs a feature its effect, never the mod. Before C2SD-T96 these
-- calls were copied into the drivers that needed them (camera heading, position and the impulse in
-- DiveDriver and GetUpDriver, the dead check in BulletTimeDriver and DivePolishDriver, the ground,
-- vehicle and weapon reads in Input), and the copies had already drifted.

local PlayerGlue = {}

-- Detailed locomotion states in which V is not standing on the ground. Looked up by name and
-- skipped when a game version lacks one, so a renamed state can never break detection.
local AIRBORNE_STATE_NAMES = {
  "Jump", "DoubleJump", "ChargeJump", "HoverJump", "Fall", "AirThrusters", "AirHover", "DodgeAir",
}
local airborneStates = nil

local function buildAirborneStates()
  local set = {}
  for _, name in ipairs(AIRBORNE_STATE_NAMES) do
    local ok, value = pcall(function() return EnumInt(gamePSMDetailedLocomotionStates[name]) end)
    if ok and value ~= nil then set[value] = true end
  end
  return set
end

-- Whether V stands on the ground. The combo, the dive's lift-off/landing and prone all use this one
-- check. If the lookup fails, don't silently disable the mod: assume grounded.
function PlayerGlue.IsGrounded(player)
  local ok, grounded = pcall(function()
    if airborneStates == nil then airborneStates = buildAirborneStates() end
    local defs = GetAllBlackboardDefs().PlayerStateMachine
    local bb = Game.GetBlackboardSystem():GetLocalInstanced(player:GetEntityID(), defs)
    local state = bb:GetInt(defs.LocomotionDetailed)
    return not airborneStates[state]
  end)
  if not ok then return true end
  return grounded
end

function PlayerGlue.IsInVehicle(player)
  local ok, vehicle = pcall(function() return Game.GetMountedVehicle(player) end)
  return ok and vehicle ~= nil
end

-- Whether V is dead; no player at all counts as dead (nothing to slow or muffle for).
function PlayerGlue.IsDead()
  local ok, dead = pcall(function()
    local player = Game.GetPlayer()
    if player == nil then return true end
    return player:IsDead()
  end)
  return ok and dead == true
end

-- The camera's horizontal heading (x, y), falling back to V's own facing; nil, nil when neither reads.
function PlayerGlue.CameraForward(player)
  local ok, fwd = pcall(function() return Game.GetCameraSystem():GetActiveCameraForward() end)
  if ok and fwd ~= nil then return fwd.x, fwd.y end
  ok, fwd = pcall(function() return player:GetWorldForward() end)
  if ok and fwd ~= nil then return fwd.x, fwd.y end
  return nil, nil
end

-- V's world position as { x, y, z }, or nil.
function PlayerGlue.WorldPosition(player)
  local ok, pos = pcall(function() return player:GetWorldPosition() end)
  if ok and pos ~= nil then return { x = pos.x, y = pos.y, z = pos.z } end
  return nil
end

-- Queues one PSMImpulse on V: the game's own locomotion push (no custom animation).
-- Returns ok, err; the caller keeps its own error report.
function PlayerGlue.QueueImpulse(player, x, y, z)
  return pcall(function()
    local evt = PSMImpulse.new()
    evt.id = "impulse"
    evt.impulse = Vector4.new(x, y, z, 0)
    player:QueueEvent(evt)
  end)
end

-- A stable key for an entity (its EntityID hash as a string), or nil.
function PlayerGlue.EntityKey(entity)
  local ok, key = pcall(function() return tostring(entity:GetEntityID().hash) end)
  if ok then return key end
  return nil
end

local function enumName(enumType, value)
  if value == nil then return nil end
  local ok, name = pcall(function() return value.value end)
  if ok and type(name) == "string" and name ~= "" then return name end
  ok, name = pcall(function() return EnumValueToString(enumType, EnumInt(value)) end)
  if ok and type(name) == "string" and name ~= "" then return name end
  return nil
end

-- gamedataItemType name of one weapon object, or nil when unknown.
local function weaponType(weapon)
  if weapon == nil then return nil end
  local ok, name = pcall(function()
    local itemID = weapon:GetItemID()
    local t = enumName("gamedataItemType", RPGManager.GetItemType(itemID))
    if t then return t end
    local record = TweakDBInterface.GetItemRecord(ItemID.GetTDBID(itemID))
    return enumName("gamedataItemType", record:ItemType():Type())
  end)
  if ok then return name end
  return nil
end

-- gamedataItemType names of the weapons in V's hands right now: the main (right-hand) weapon and,
-- C2SD-T30, the off-hand gun the 2.5 Double Trouble perk puts in AttachmentSlots.WeaponLeft
-- (ScriptedPuppet.GetWeaponLeft, nil when V holds one weapon). Either is nil when absent/unknown.
function PlayerGlue.EquippedWeaponTypes(player)
  local ok, right, left = pcall(function()
    local main = ScriptedPuppet.GetWeaponRight(player)
    if main == nil then main = GameObject.GetActiveWeapon(player) end
    local leftOk, off = pcall(function() return ScriptedPuppet.GetWeaponLeft(player) end)
    if not leftOk then off = nil end
    -- GetActiveWeapon falls back to the left slot: the same gun is not a pair.
    if main ~= nil and off ~= nil and PlayerGlue.EntityKey(main) == PlayerGlue.EntityKey(off) then off = nil end
    return main, off
  end)
  if not ok then return nil, nil end
  return weaponType(right), weaponType(left)
end

return PlayerGlue
