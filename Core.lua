-- Core.lua: settings, and the camera lock. It keeps the camera locked behind the character, for players who
-- can't work a second stick (or a mouse) to look around.
--
-- Everything is done with the game's own camera settings, on the temporary
-- layer (C_CVar.SetTempCVar): the player's saved settings are never changed,
-- and they are back as soon as the lock is off or the addon is removed.
local ADDON, ns = ...

ns.DEFAULTS = {
	on = true,           -- the whole addon
	enabled = true,
	distance = 15,   -- yards
	pitch = 15,      -- degrees, looking down
	shoulder = 0,    -- yards; positive = camera to the right
	stickTurns = true,
	turnSpeed = 1,
	reticle = true,      -- mark who the character is facing (Reticle.lua)
	reticleSize = 80,
	controller = true,   -- the controller works at all
	autoLoot = true,     -- the game's Auto Loot: one press of X takes everything
	yButton = true,      -- Menu, Y and the D-pad are ours (Buttons.lua)
	wheel = true,        -- the D-pad has action wheels (Wheel.lua)
	holdTime = 0.5,      -- seconds until a press is a hold, which opens the wheel
	triggers = false,    -- show the LT, RT and LT+RT groups of the game's controller bar
	reminder = true,     -- the text on screen that says what the buttons do
}
ns.LIMITS = {
	distance = { 3, 39, 1 },
	pitch = { 0, 45, 1 },
	shoulder = { -6, 6, 0.5 },
	turnSpeed = { 0.2, 3, 0.1 },
	reticleSize = { 40, 200, 10 },
	holdTime = { 0.2, 2, 0.1 },
}

local db = ns.DEFAULTS

local function Print(text) print("|cff66ccffAccessibility|r: " .. text) end
ns.Print = Print

local function IsSecret(v) return issecretvalue ~= nil and issecretvalue(v) end

function ns.Get(key) return db[key] end
function ns.On(key) return db.on and db[key] end   -- wanted, and the addon isn't switched off
function ns.Keep(key, value) db[key] = value end   -- saved, but not a setting in the window

function ns.Clamp(key, value)
	local limit = ns.LIMITS[key]
	value = tonumber(value)
	if not value or value ~= value then return ns.DEFAULTS[key] end
	value = math.max(limit[1], math.min(limit[2], value))
	return tonumber(("%.2f"):format(math.floor(value / limit[3] + 0.5) * limit[3]))
end

---------------------------------------------------------------------------
-- Temporary settings
---------------------------------------------------------------------------

-- Values are tried in order until the game accepts one (a client may refuse 0).
local STOPPED = { "0", "0.001", "0.01", "1" }

-- What the game's own controller UI keeps on the temporary layer
-- (Blizzard_Gamepad/Core.lua). Unlocking has to put these back, not clear them.
local CONTROLLER_UI_VALUES = {
	CameraFollowYawSpeed = "1.0",
	CameraFollowPitchSpeed = "0.5",
	CameraFollowPitchStrength = "1.0",
	CameraFollowPitchDeadZone = "0.0",
	CameraReduceUnexpectedMovement = "0",
	CameraKeepCharacterCentered = "1",
	SoftTargetInteract = "1",
	SoftTargetInteractArc = "1",
	SoftTargetInteractRange = "20",
	SoftTargetNameplateInteract = "0",
	SoftTargetIconInteract = "1",
	SoftTargetIconGameObject = "1",
}

-- The game lets addons change these only out of combat.
local NOT_IN_COMBAT = { SoftTargetInteract = true, SoftTargetInteractRange = true }

function ns.ControllerUI()
	return InputUtil ~= nil and InputUtil.IsGamepadUIEnabled ~= nil and InputUtil.IsGamepadUIEnabled() and true or false
end

local ready = false   -- the game is up and the settings are loaded
local applied = {}   -- setting -> the value the game accepted
local refused = {}   -- setting -> what we asked for, when the game took none of it

local function ReadCVar(name)
	local ok, value = pcall(C_CVar.GetCVar, name)
	if ok then return value end
end

local function Same(a, b)
	if a == b then return a ~= nil end
	a, b = tonumber(a), tonumber(b)
	return a ~= nil and b ~= nil and math.abs(a - b) < 0.0005
end

local function WantedForCamera()
	local w = {
		-- Mouse look and the camera stick turn the camera at speed zero.
		cameraYawMoveSpeed = STOPPED,
		cameraPitchMoveSpeed = STOPPED,
		GamePadCameraYawSpeed = STOPPED,
		GamePadCameraPitchSpeed = STOPPED,
		GamePadCameraLookMaxYaw = { "0" },
		GamePadCameraLookMaxPitch = { "0" },
		GamePadCursorPushCamera = { "0" },

		-- Always swing in behind the character, quickly. (2 = "Always".)
		cameraSmoothStyle = { "2" },
		cameraSmoothTrackingStyle = { "2" },
		cameraYawSmoothSpeed = { "720", "360", "270" },
		cameraSmoothPitch = { "0" },   -- the pitch is ours, below
		cameraTerrainTilt = { "0" },

		-- The game's follow camera, for its pitch only: it eases to an angle in
		-- degrees whenever the character moves. Its sideways half is off, because
		-- it would turn a strafing character.
		CameraFollowOnStick = { "1" },
		GamepadCameraFollowOnStick = { "1" },
		CameraFollowYawSpeed = { "0" },
		CameraFollowPitchSpeed = { "2", "1" },
		CameraFollowPitchStrength = { "0" },
		CameraFollowPitchDeadZone = { "0" },
		CameraFollowGamepadAdjustDelay = { "0" },
		CameraFollowGamepadAdjustEaseIn = { "0" },
		CameraFollowPitchOffset = { tostring(db.pitch) },
		GamepadCameraFollowPitchOffset = { tostring(db.pitch) },

		cameraDistanceMaxZoomFactor = { "2.6", "2", "1.9" },
		cameraZoomSpeed = { "50", "20" },
	}
	if db.stickTurns then
		-- One stick does it all: left/right turns the character and the camera
		-- together, forward/back moves.
		w.GamePadTankTurnSpeed = { tostring(db.turnSpeed) }
		w.GamePadTurnWithCamera = { "0" }
		w.GamePadRunThreshold = { "0" }   -- turning must not slow you to a walk
	end
	if db.shoulder ~= 0 then
		w.CameraKeepCharacterCentered = { "0" }   -- 1 ignores the offset
		w.CameraReduceUnexpectedMovement = { "0" }
		w.test_cameraOverShoulder = { tostring(db.shoulder) }
		w.test_cameraDynamicPitch = { "0" }
	end
	return w
end

local function Wanted()
	local w = ns.On("enabled") and WantedForCamera() or {}
	if db.on then w.GamePadEnable = { db.controller and "1" or "0" } end
	if ns.On("reticle") then
		w.SoftTargetNameplateInteract = { "1" }   -- the marker hangs on the nameplate
		w.SoftTargetInteractArc = { "1" }         -- anywhere in front, not only dead ahead
		-- Quest boards and other objects have no nameplate, and the game tells addons
		-- nothing about where they are. Its own icon over them is the only mark there
		-- is: show it, larger, and also on those that already have a quest "!".
		w.SoftTargetIconInteract = { "1" }
		w.SoftTargetIconGameObject = { "1" }
		w.SoftTargetLowPriorityIcons = { "1" }
		w.SoftTargetWorldtextSize = { "64", "48" }
		if not ns.ControllerUI() then   -- the controller UI looks after these itself
			w.SoftTargetInteract = { "3" }
			w.SoftTargetInteractRange = { "20" }
		end
	end
	if ns.On("yButton") then w.instantQuestText = { "1" } end   -- Accept waits for slowly written text
	if ns.WheelOpen() then w.GamePadStickAxisButtons = { "1" } end   -- see Wheel.lua
	if ns.On("yButton") and ns.PlainButtons() then
		-- On the normal screen LB and LT stand for Ctrl and Shift, and LB has a use here.
		w.GamePadEmulateCtrl, w.GamePadEmulateShift = { "none" }, { "none" }
	end
	if ns.WantsHold() then ns.AddHoldSettings(w) end
	return w
end

local function Release(name)
	applied[name] = nil
	if ns.ControllerUI() and CONTROLLER_UI_VALUES[name] then
		pcall(C_CVar.SetTempCVar, name, CONTROLLER_UI_VALUES[name])
	else
		pcall(C_CVar.RemoveTempCVar, name)
	end
end

local function Hold(name, values)
	if refused[name] == values[1] then return end   -- asked before; Apply() asks again
	local current = ReadCVar(name)
	if current == nil then
		refused[name] = values[1]
		return
	end
	-- Still what the game accepted last time, for the same request: nothing to do.
	local held = applied[name]
	if held and held.first == values[1] and Same(current, held.value) then return end
	for _, value in ipairs(values) do
		pcall(C_CVar.SetTempCVar, name, value)
		if Same(ReadCVar(name), value) then
			applied[name] = { first = values[1], value = value }
			refused[name] = nil
			return
		end
	end
	refused[name] = values[1]
	Release(name)
end

-- The shoulder offset is one of the game's "ActionCam" settings, which need the
-- feature switched on once a session. It makes the game show a warning window
-- whose Disable button would clear the offset, so that window is closed again.
local actionCam = false
local hooked = false
local function SetActionCam(on)
	if on == actionCam then return end
	actionCam = on
	if on and not hooked and StaticPopup_Show then
		hooked = true
		hooksecurefunc("StaticPopup_Show", function(which)
			if which == "EXPERIMENTAL_CVAR_WARNING" and actionCam then StaticPopup_Hide(which) end
		end)
	end
	if ConsoleExec then pcall(ConsoleExec, on and "ActionCam basic" or "ActionCam off") end
end

local function HoldSettings()
	local wanted, combat = Wanted(), InCombatLockdown()
	local function Allowed(name) return not (combat and NOT_IN_COMBAT[name]) end
	for name in pairs(applied) do
		if not wanted[name] and Allowed(name) then Release(name) end
	end
	for name, values in pairs(wanted) do
		if Allowed(name) then Hold(name, values) end
	end
end

ns.HoldSettings = HoldSettings

---------------------------------------------------------------------------
-- Camera keys: zoom and saved views do nothing while locked
---------------------------------------------------------------------------

local BLOCKED = {
	CAMERAZOOMIN = true, CAMERAZOOMOUT = true, NEXTVIEW = true, PREVVIEW = true, FLIPCAMERAYAW = true,
}
for i = 1, 5 do
	BLOCKED["SETVIEW" .. i], BLOCKED["SAVEVIEW" .. i], BLOCKED["RESETVIEW" .. i] = true, true, true
end

local sink = CreateFrame("Button", "WoWForeverAccessibilityKeySink", UIParent)   -- a click on it does nothing
local blockedKeys = {}
local keysPending = false
local updatingKeys = false   -- changing keys fires UPDATE_BINDINGS, which leads back here

local function KeysAreCurrent()
	for key in pairs(blockedKeys) do
		if not BLOCKED[GetBindingAction(key) or ""] then return false end
	end
	for command in pairs(BLOCKED) do
		for _, key in ipairs({ GetBindingKey(command) }) do
			if not blockedKeys[key] then return false end
		end
	end
	return true
end

local function UpdateKeys()
	if updatingKeys then return end
	if InCombatLockdown() then
		keysPending = true   -- the game allows no key changes in combat
		return
	end
	keysPending = false
	if ns.On("enabled") and next(blockedKeys) and KeysAreCurrent() then return end
	updatingKeys = true
	if next(blockedKeys) then
		ClearOverrideBindings(sink)
		wipe(blockedKeys)
	end
	if not ns.On("enabled") then
		updatingKeys = false
		return
	end
	for command in pairs(BLOCKED) do
		for _, key in ipairs({ GetBindingKey(command) }) do blockedKeys[key] = true end
	end
	for key in pairs(blockedKeys) do
		SetOverrideBindingClick(sink, true, key, "WoWForeverAccessibilityKeySink")
	end
	updatingKeys = false
end

---------------------------------------------------------------------------
-- X talks, also without the game's controller screen
---------------------------------------------------------------------------

-- On the controller screen the game itself has X talk. Outside it nothing may be set,
-- so if a controller is there and has no button for it, X gets the game's interact command.
local INTERACT = "INTERACTTARGET"
local xOwner = CreateFrame("Frame")
local xHeld = false

function ns.Loaded() return ready end

local function HasController()
	local ok, ids = pcall(C_GamePad.GetAllDeviceIDs)
	return ok and type(ids) == "table" and #ids > 0
end

-- The controller is there and switched on.
function ns.ControllerWorks() return db.controller and (ns.ControllerUI() or HasController()) end
-- It works on the game's normal screen, where the game itself gives its buttons little to do.
function ns.PlainButtons() return ns.ControllerWorks() and not ns.ControllerUI() end

local function HasPadKey(command)
	for _, key in ipairs({ GetBindingKey(command) }) do
		if key:find("PAD") == 1 then return true end
	end
	return false
end

local function UpdateX()
	if InCombatLockdown() then return end
	local want = db.on and ns.PlainButtons() and not HasPadKey(INTERACT)
	if want == xHeld then return end
	xHeld = want
	if want then SetOverrideBinding(xOwner, false, "PAD3", INTERACT) else ClearOverrideBindings(xOwner) end
end

function ns.InteractKey()
	if ns.ControllerUI() or xHeld then return "PAD3" end
	return (GetBindingKey(INTERACT))
end

-- The game's controller screen (its "Gamepad UI") is a different interface, so the
-- change needs a reload. It is apart from the controller working at all: that's the
-- "controller" setting, which holds the game's GamePadEnable (see Wanted). What the
-- screen was before the addon changed it is remembered, for when the addon goes off.
local function SetScreen(on)
	local types = Enum.InputDeviceInterfaceType
	pcall(C_CVar.SetCVar, "InputDeviceInterfaceStyle", tostring(on and types.Gamepad or types.Mkb))
end

function ns.SwitchControllerScreen()
	if InCombatLockdown() then
		Print("that has to wait until you're out of combat.")
		return
	end
	local now = ns.ControllerUI()
	if db.on then
		if db.screenBefore == nil then db.screenBefore = now
		elseif db.screenBefore == not now then db.screenBefore = nil end   -- back to what it was
	end
	SetScreen(not now)
	C_UI.Reload()
end

---------------------------------------------------------------------------
-- Saved game settings: Auto Loot and the controller screen are the only two the addon
-- changes for good, so it remembers what they were
---------------------------------------------------------------------------

local function RestoreAutoLoot()
	if not db.autoLootBefore then return end
	pcall(C_CVar.SetCVar, "autoLootDefault", db.autoLootBefore)
	db.autoLootBefore = nil
end

local function HoldAutoLoot()
	if not ns.On("autoLoot") then
		RestoreAutoLoot()
	elseif not db.autoLootBefore then
		db.autoLootBefore = ReadCVar("autoLootDefault") or "0"
		pcall(C_CVar.SetCVar, "autoLootDefault", "1")
	end
end

-- Turned off in the game's own options: that's the player's choice, so keep it.
local function NoticeAutoLoot()
	if db.autoLootBefore and ReadCVar("autoLootDefault") == "0" then
		db.autoLootBefore, db.autoLoot = nil, false
		if ns.RefreshWindow then ns.RefreshWindow() end
	end
end

---------------------------------------------------------------------------
-- Distance
---------------------------------------------------------------------------

local lastZoom, triedFrom, zoomWait = nil, nil, 0

local function HoldDistance(elapsed)
	zoomWait = zoomWait - elapsed
	if UnitInVehicle and UnitInVehicle("player") then return end
	local zoom = GetCameraZoom()
	if IsSecret(zoom) or type(zoom) ~= "number" then return end
	local still = lastZoom ~= nil and math.abs(zoom - lastZoom) < 0.05
	lastZoom = zoom
	if not still or zoomWait > 0 then return end   -- let a zoom finish first
	local off = zoom - db.distance
	if math.abs(off) < 0.3 then
		triedFrom = nil
		return
	end
	-- The last correction changed nothing: the game caps it here. Ask less often.
	if triedFrom and math.abs(zoom - triedFrom) < 0.05 then zoomWait = 3 end
	triedFrom = zoom
	if off > 0 then CameraZoomIn(off) else CameraZoomOut(-off) end
end

---------------------------------------------------------------------------
-- Recentering
---------------------------------------------------------------------------

-- With a controller the camera keeps its own direction, so when something else
-- turns the character (a flight path, a fear, following a player) the camera is
-- left looking the old way, and there is no stick to fix it with. The game
-- doesn't tell addons where the camera looks, but it does tell where the
-- character faces: a turn the stick didn't make means the camera is off.
local padActive = false
local refFacing, lastFacing, stillFor, sinceCenter = nil, nil, 0, 10

local function AngleBetween(a, b)
	local d = math.abs(a - b) % (2 * math.pi)
	return d > math.pi and 2 * math.pi - d or d
end

local function StickPushed()
	local ok, state = pcall(C_GamePad.GetDeviceMappedState, C_GamePad.GetActiveDeviceID())
	local stick = ok and state and state.sticks and state.sticks[1]
	if not stick then return false end
	local x, y = stick.x or 0, stick.y or 0
	if IsSecret(x) or IsSecret(y) then return true end
	return x * x + y * y > 0.01
end

function ns.Recenter()
	refFacing, sinceCenter = nil, 0
	if CenterCamera then CenterCamera() end
end

local function FollowOutsideTurns(elapsed)
	sinceCenter = sinceCenter + elapsed
	local facing = GetPlayerFacing()   -- nil in dungeons
	if not padActive or IsSecret(facing) or type(facing) ~= "number" or StickPushed() then
		refFacing, lastFacing = nil, nil
		return
	end
	stillFor = lastFacing and AngleBetween(facing, lastFacing) < 0.01 and stillFor + elapsed or 0
	lastFacing = facing
	if not refFacing then
		refFacing = facing
		return
	end
	local turned = AngleBetween(facing, refFacing)
	if sinceCenter > 1 and ((turned > math.rad(10) and stillFor >= 0.2) or turned > math.rad(30)) then
		ns.Recenter()
	end
end

---------------------------------------------------------------------------
-- On and off
---------------------------------------------------------------------------


function ns.Apply()
	if not ready then return end
	UpdateKeys()
	triedFrom, zoomWait = nil, 0
	wipe(refused)
	SetActionCam(ns.On("enabled") and db.shoulder ~= 0)
	HoldSettings()
	UpdateX()
	HoldAutoLoot()
end

---------------------------------------------------------------------------
-- The whole addon on and off
---------------------------------------------------------------------------

-- Off puts every game setting back. The controller screen goes back too if the addon
-- changed it, which needs a reload; switching on again brings the choice back.
function ns.SetOn(on)
	if db.on == on then return end
	if InCombatLockdown() then
		Print("that has to wait until you're out of combat.")
		return
	end
	if on then
		db.zoomBefore = GetCameraZoom()
	end
	db.on = on
	local now, screen = ns.ControllerUI(), nil
	if on then screen, db.screenKept = db.screenKept, nil else screen = db.screenBefore end
	local reload = screen ~= nil and screen ~= now
	if reload then
		if not on then db.screenKept = now end
		SetScreen(screen)
	end
	ns.Apply()
	if on then
		if db.enabled then ns.Recenter() end
	elseif db.enabled and type(db.zoomBefore) == "number" and not IsSecret(db.zoomBefore) then
		local off = GetCameraZoom() - db.zoomBefore
		if off > 0 then CameraZoomIn(off) elseif off < 0 then CameraZoomOut(-off) end
	end
	Print(on and "on." or "off. Your game settings are back as they were. To turn it on again, type /access on.")
	if ns.RefreshWindow then ns.RefreshWindow() end
	if reload then C_UI.Reload() end
end

-- An addon that has been unticked never runs again, so nothing may be left
-- behind when the game unloads it: put everything back at every logout and
-- reload. The next login applies it all again if the addon is still ticked.
local function PutEverythingBack()
	ready = false
	local ok, state = pcall(C_AddOns.GetAddOnEnableState, ADDON, UnitName("player"))
	if ok and state == 0 and db.on and db.screenBefore ~= nil then
		SetScreen(db.screenBefore)
		db.screenBefore = nil
	end
	for name in pairs(applied) do Release(name) end
	SetActionCam(false)
	RestoreAutoLoot()
end

function ns.Set(key, value)
	if ns.LIMITS[key] then value = ns.Clamp(key, value) else value = value and true or false end
	if db[key] == value then return end
	db[key] = value
	ns.Apply()
	if key == "enabled" and value then ns.Recenter() end
	if ns.RefreshWindow then ns.RefreshWindow() end
end

function ns.Reset()
	for key, value in pairs(ns.DEFAULTS) do
		if key ~= "on" then db[key] = value end
	end
	ns.Apply()
	if ns.RefreshWindow then ns.RefreshWindow() end
end

local function LoadSettings()
	if type(WoWForeverAccessibilityDB) ~= "table" then WoWForeverAccessibilityDB = {} end
	db = WoWForeverAccessibilityDB
	for key, default in pairs(ns.DEFAULTS) do
		if ns.LIMITS[key] then
			db[key] = ns.Clamp(key, db[key])
		elseif type(db[key]) ~= "boolean" then
			db[key] = default
		end
	end
	db.holdStyle, db.secondButton, db.carry, db.carries = nil, nil, nil, nil   -- up to 0.8.0
	if db.controllerMode then db.screenBefore, db.controllerMode = false, nil end   -- up to 0.11.0
	-- Up to 0.4.0 Auto Loot was switched on without noting what it was. The game's
	-- own default is off.
	if db.seenButtons and not db.notesAutoLoot then
		if ReadCVar("autoLootDefault") == "1" then db.autoLootBefore = "0" else db.autoLoot = false end
	end
	db.notesAutoLoot = true
	if db.zoomBefore == nil then db.zoomBefore = false end
end

local frame = CreateFrame("Frame")
for _, event in ipairs({ "ADDON_LOADED", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "UPDATE_BINDINGS",
	"GAME_PAD_ACTIVE_CHANGED", "PLAYER_LOGOUT" }) do
	frame:RegisterEvent(event)
end

frame:SetScript("OnEvent", function(_, event, arg)
	if event == "ADDON_LOADED" then
		if arg == ADDON then LoadSettings() end
	elseif event == "PLAYER_LOGOUT" then
		PutEverythingBack()
	elseif event == "PLAYER_ENTERING_WORLD" then
		-- After the game's own controller setup, which runs around now too.
		C_Timer.After(0.5, function()
			local first = not ready
			ready = true
			if db.zoomBefore == false then
				local zoom = GetCameraZoom()
				if not IsSecret(zoom) then db.zoomBefore = zoom end
			end
			ns.Apply()
			if ns.On("enabled") then ns.Recenter() end
			if first and not db.seenWindow and ns.ShowWindow and ns.ShowWindow() then db.seenWindow = true end
		end)
	elseif event == "GAME_PAD_ACTIVE_CHANGED" then
		padActive = arg and true or false
	elseif ready and (event == "UPDATE_BINDINGS" or keysPending) then
		UpdateKeys()
	end
end)

local fast, slow = 0, 0
frame:SetScript("OnUpdate", function(_, elapsed)
	if not ready then return end
	fast, slow = fast + elapsed, slow + elapsed
	if fast >= 0.1 then
		if ns.On("enabled") then
			HoldDistance(fast)
			FollowOutsideTurns(fast)
		end
		fast = 0
	end
	-- Switching between controller and mouse makes the game set its own values:
	-- put ours back.
	if slow >= 0.5 then
		slow = 0
		HoldSettings()
		UpdateX()
		NoticeAutoLoot()
	end
end)

---------------------------------------------------------------------------
-- Commands and key bindings
---------------------------------------------------------------------------

BINDING_NAME_WFACCESS_SETTINGS = "Accessibility: open settings"
BINDING_NAME_WFACCESS_TOGGLE = "Accessibility: lock or unlock the camera"
BINDING_NAME_WFACCESS_RECENTER = "Accessibility: put the camera behind me"

function WoWForeverAccessibility_ToggleLock()
	ns.Set("enabled", not db.enabled)
	Print(db.enabled and "camera locked behind you." or "camera unlocked.")
end
function WoWForeverAccessibility_Recenter() ns.Recenter() end
function WoWForeverAccessibility_ToggleWindow() ns.ToggleWindow() end
function WoWForeverAccessibility_OnCompartmentClick() ns.ToggleWindow() end

local function Status()
	if not db.on then Print("the whole addon is off.") end
	Print(("%s. Distance %s (now %.1f), pitch %s, shoulder %s, stick turns %s at %s."):format(
		db.enabled and "Locked" or "Unlocked", db.distance, GetCameraZoom() or 0, db.pitch, db.shoulder,
		db.stickTurns and "on" or "off", db.turnSpeed))
	local names = {}
	for name in pairs(refused) do names[#names + 1] = name end
	table.sort(names)
	if #names > 0 then
		Print("the game refused these settings: " .. table.concat(names, ", "))
	elseif db.enabled then
		Print("the game accepted every setting.")
	end
	for _, name in ipairs({ "cameraYawMoveSpeed", "GamePadCameraYawSpeed" }) do
		Print(name .. " = " .. tostring(ReadCVar(name)))
	end
	ns.ButtonStatus()
end

local NUMBERS = { distance = "distance", pitch = "pitch", shoulder = "shoulder", turn = "turnSpeed" }

SLASH_WFACCESS1 = "/access"
SLASH_WFACCESS2 = "/lockcam"
SlashCmdList.WFACCESS = function(message)
	local command, value = (message or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
	if command == "" then
		ns.ToggleWindow()
	elseif command == "on" or command == "off" then
		ns.SetOn(command == "on")
	elseif command == "lock" then
		WoWForeverAccessibility_ToggleLock()
	elseif command == "controller" and (value == "on" or value == "off") then
		ns.Set("controller", value == "on")
		Print("controller " .. value .. ".")
	elseif command == "screen" then
		ns.SwitchControllerScreen()
	elseif command == "reticle" then
		ns.Set("reticle", not db.reticle)
		Print(db.reticle and "reticle on." or "reticle off.")
	elseif command == "center" then
		ns.Recenter()
	elseif command == "reset" then
		ns.Reset()
	elseif command == "status" then
		Status()
	elseif NUMBERS[command] and tonumber(value) then
		ns.Set(NUMBERS[command], value)
		Print(command .. " is now " .. db[NUMBERS[command]] .. ".")
	else
		Print("/access opens the settings. Also: on, off (the whole addon), controller on, controller off, screen (the game's controller screen on or off), lock, center, reticle, reset, status, distance 15, pitch 15, shoulder 1.5, turn 1")
	end
end
