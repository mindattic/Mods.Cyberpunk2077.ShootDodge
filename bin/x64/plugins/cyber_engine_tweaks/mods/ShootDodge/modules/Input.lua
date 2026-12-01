-- Input: CET glue that feeds the game's input actions into the ComboDetector (C2SD-T5).
--
-- Observes PlayerPuppet:OnAction (it does not consume or block any action, so normal aiming,
-- jumping and moving are untouched) and translates the three actions the combo needs:
--   CameraAim  -> aim held / released
--   Jump       -> fresh jump press / release
--   MoveX/MoveY -> movement axes (keyboard WASD and the left stick both report through these)
-- The mod's own clock (advanced in onUpdate) timestamps every event so the detector's hold
-- times and cooldown use one time base.

local ComboDetector = require("modules/ComboDetector")
local Session = require("modules/Session") -- C2SD-T45
local WeaponGate = require("modules/WeaponGate")
local PlayerGlue = require("modules/PlayerGlue") -- C2SD-T96

local Input = {
  clock = 0,
  detector = nil,
  installed = false,
  -- Extra veto the state machine (C2SD-T6) can set, e.g. to block a new combo mid-dive.
  isBlocked = function() return false end,
  -- C2SD-T38: whether Bullet Time mode is on (set by init.lua from the meter); while it is, jump
  -- alone is the Shootdodge (see modules/ComboDetector.lua).
  isBulletTimeMode = function() return false end,
  controlsInactive = false, -- C2SD-T73: last frame's on-foot-controls-inactive read
}

-- Shared with the dive (C2SD-T7) and prone so lift-off, landing and the combo use one ground check;
-- the game reads live in modules/PlayerGlue.lua since C2SD-T96.
Input.IsGrounded = PlayerGlue.IsGrounded

-- C2SD-T13: result of the last weapon check ({ allowed = bool, label = string }).
Input.weapon = nil

-- Reads the equipped weapon(s) live (no caching), so a weapon swap applies to the next combo.
-- C2SD-T30: while dual wielding both guns must pass the gate (WeaponGate.ClassifyPair).
function Input.WeaponStatus(player)
  local right, left = nil, nil
  if player ~= nil then right, left = PlayerGlue.EquippedWeaponTypes(player) end
  local allowed, label = WeaponGate.ClassifyPair(right, left)
  Input.weapon = { allowed = allowed, label = label }
  return allowed, label
end

-- C2SD-T46: the redscript side's own read of Shift (r6/scripts/ShootDodge/ShootDodgeBulletTimeKey.reds),
-- false when redscript or Input Loader is missing. C2SD-T48: must be defined above Input.Context,
-- which calls it (a local declared later is an undefined global there).
local function ctrlHeldByScript()
  local ok, held = pcall(function()
    local system = Game.GetScriptableSystemsContainer():Get("ShootDodgeBulletTimeKeySystem")
    if system == nil then return false end
    return system:IsModifierHeld()
  end)
  return ok and held == true
end

-- The combo context at the instant jump is pressed.
function Input.Context(player)
  local blocked = player == nil or PlayerGlue.IsInVehicle(player) or Input.isBlocked()
  local weaponAllowed, weapon = Input.WeaponStatus(player)
  return {
    blocked = blocked,
    grounded = player ~= nil and PlayerGlue.IsGrounded(player) or false,
    weaponAllowed = weaponAllowed,
    weapon = weapon,
    bulletTime = Input.isBulletTimeMode() == true,
    modifier = ctrlHeldByScript(), -- C2SD-T46
  }
end

-- C2SD-T51: the actions that mean "Shift (sprint) is down" (C2SD-T46 had Ctrl). Vanilla binds Left
-- Shift to ToggleSprint and Right Shift to Sprint (hold); ShootDodgeModifier is this mod's own
-- Input Loader action on both Shift keys, so Shift still counts whatever those are bound to.
-- Sprint + jump = the Shootdodge.
local MODIFIER_ACTIONS = { Sprint = true, ToggleSprint = true, ShootDodgeModifier = true }

local function actionName(action)
  return Game.NameToString(action:GetName(action))
end

local function actionType(action)
  return action:GetType(action).value
end

local function onAction(player, action)
  local d = Input.detector
  if d == nil then return end
  if not Session.Ready() then return end -- C2SD-T45: ignore the main menu's player

  local name = actionName(action)
  local isCtrl = MODIFIER_ACTIONS[name] == true
  if not isCtrl and name ~= "CameraAim" and name ~= "Jump" and name ~= "MoveX" and name ~= "MoveY" then
    return
  end

  local kind = actionType(action)
  local now = Input.clock

  if isCtrl then
    -- C2SD-T51: Shift held / released (Shift + Space is the Shootdodge).
    if kind == "BUTTON_PRESSED" then
      d:OnModifier(true)
    elseif kind == "BUTTON_RELEASED" then
      d:OnModifier(false)
    end
  elseif name == "CameraAim" then
    if kind == "BUTTON_PRESSED" then
      d:OnAim(true, now)
    elseif kind == "BUTTON_RELEASED" then
      d:OnAim(false, now)
    end
  elseif name == "Jump" then
    if kind == "BUTTON_PRESSED" then
      d:OnJump(true, now, Input.Context(player))
    elseif kind == "BUTTON_RELEASED" then
      d:OnJump(false, now)
    end
  elseif kind == "AXIS_CHANGE" then
    local value = action:GetValue(action)
    if name == "MoveX" then
      d:OnMove(value, nil, now)
    else
      d:OnMove(nil, value, now)
    end
  end
end

-- Call once from onInit. Returns the detector so init.lua can add listeners.
function Input.Install(config)
  if Input.installed then return Input.detector end
  Input.detector = ComboDetector.new(config)
  Observe("PlayerPuppet", "OnAction", function(player, action)
    local ok, err = pcall(onAction, player, action)
    if not ok then print("[ShootDodge] input error: " .. tostring(err)) end
  end)
  Input.installed = true
  return Input.detector
end

-- C2SD-T73: whether the on-foot (Locomotion) input context is likely inactive right now: V in a
-- vehicle, a menu open, or a scene that takes the controls away. While it is, the game delivers no
-- Shift/Space release to PlayerPuppet:OnAction or to the redscript listener, so a key let go there
-- would stay "held". Every read is pcall-guarded; a failed read counts as "active".
local function onFootControlsInactive()
  local player = Game.GetPlayer()
  if player == nil then return true end
  if PlayerGlue.IsInVehicle(player) then return true end
  local okMenu, inMenu = pcall(function()
    local defs = GetAllBlackboardDefs().UI_System
    return Game.GetBlackboardSystem():Get(defs):GetBool(defs.IsInMenu)
  end)
  if okMenu and inMenu == true then return true end
  local okTier, tier = pcall(function()
    local defs = GetAllBlackboardDefs().PlayerStateMachine
    local bb = Game.GetBlackboardSystem():GetLocalInstanced(player:GetEntityID(), defs)
    return bb:GetInt(defs.SceneTier)
  end)
  -- SceneTier 1 is free control; higher tiers restrict or take over V's movement.
  if okTier and type(tier) == "number" and tier > 1 then return true end
  return false
end

-- C2SD-T73: forget held Shift/Space (Lua detector and the redscript modifier), keeping aim, move
-- axes, the trigger history and the enabled toggle. A key that is still down needs a fresh press.
function Input.ReleaseHeld()
  local d = Input.detector
  if d ~= nil then
    d:OnJump(false, Input.clock)
    d:OnModifier(false)
  end
  pcall(function()
    local system = Game.GetScriptableSystemsContainer():Get("ShootDodgeBulletTimeKeySystem")
    if system ~= nil then system:ReleaseModifier() end
  end)
end

-- Call from onUpdate with its deltaTime.
function Input.Update(deltaTime)
  Input.clock = Input.clock + (deltaTime or 0)
  -- C2SD-T21: session start (the player reappearing after none: main menu -> load, same signal
  -- MeterDriver/LoadoutDriver use) drops held aim / stale move axes from the previous session.
  local hasPlayer = Session.Ready() -- C2SD-T45: not the main menu's player
  if hasPlayer and not Input.hadPlayer then Input.Reset() end
  Input.hadPlayer = hasPlayer
  -- C2SD-T73: on-foot controls going inactive (or coming back) drops a held Shift/Space whose
  -- release the game never delivered.
  if hasPlayer then
    local ok, inactive = pcall(onFootControlsInactive)
    inactive = ok and inactive == true
    if inactive ~= Input.controlsInactive then Input.ReleaseHeld() end
    Input.controlsInactive = inactive
  else
    Input.controlsInactive = false
  end
end

-- Forget held inputs (on game load / session end), so a stale "aim held" can't carry over.
function Input.Reset()
  local d = Input.detector
  if not d then return end
  local enabled = d.enabled
  d:Reset()
  if enabled ~= nil then d.enabled = enabled end -- Reset() re-enables; keep the user's toggle
end


-- C2SD-T97: this driver's section of the CET debug overlay (C2SD-T5/T51: the combo, what the last jump was); init.lua calls it in order.
function Input.DrawOverlay(bulletTimeMode)
  local combo = Input.detector
  if combo then
    -- C2SD-T51: the Shootdodge is Shift + Space.
    ImGui.Text(string.format("Shift + Space = Shootdodge | Shift %s | move %.2f | detected %d",
      combo.modifierHeld and "held" or "-", combo:MoveMagnitude(), combo.triggerCount))
    -- C2SD-T38: Space alone dives while Bullet Time mode is on.
    if bulletTimeMode then ImGui.Text("Space = Shootdodge (Bullet Time)") end
    if combo.lastReject then
      ImGui.Text(string.format("Last jump not a combo: %s", combo.lastReject.reason))
    end
  end
end

return Input
