-- what the game's controller mode sets, and removes when it's turned off (Blizzard_Gamepad/Core.lua)
controllerOwn = { "SoftTargetInteract", "SoftTargetInteractRange", "SoftTargetInteractArc", "SoftTargetNameplateInteract", "SoftTargetIconInteract",
	"SoftTargetIconGameObject", "CameraFollowYawSpeed", "CameraFollowPitchSpeed", "CameraFollowPitchStrength", "CameraFollowPitchDeadZone",
	"CameraReduceUnexpectedMovement", "CameraKeepCharacterCentered" }
saved = setmetatable({ autoLootDefault="0", cameraYawMoveSpeed="180", GamePadTankTurnSpeed="0", CameraKeepCharacterCentered="1", CameraFollowPitchSpeed="1" }, { __index = function() return "0.77" end })
kept = {}
temp, seenCVars, minimum, readonly = {}, {}, {}, {}
C_CVar = {
	GetCVar = function(n) seenCVars[n] = true return temp[n] or saved[n] end,
	SetTempCVar = function(n, v) assert(not (combat and (n == "SoftTargetInteract" or n == "SoftTargetInteractRange")), n) seenCVars[n] = true assert(type(v) == "string") if readonly[n] then error("ro") end if minimum[n] and tonumber(v) < minimum[n] then return end temp[n] = v end,
	SetCVar = function(n, v) kept[n] = v saved[n] = v if n == "InputDeviceInterfaceStyle" then padUI = v == "1" if not padUI then for _, own in ipairs(controllerOwn) do temp[own] = nil end end end end,
	RemoveTempCVar = function(n) assert(not (combat and (n == "SoftTargetInteract" or n == "SoftTargetInteractRange")), n) temp[n] = nil end,
}
padUI = false
InputUtil = { IsGamepadUIEnabled = function() return padUI end }
combat, zoom, zoomCap, centers, facing, stick, console, printed = false, 6, 39, 0, 0, {x=0,y=0}, {}, {}
function InCombatLockdown() return combat end
function GetCameraZoom() return zoom end
function CameraZoomIn(d) assert(d > 0) zoom = math.max(0, zoom - d) end
function CameraZoomOut(d) assert(d > 0) zoom = math.min(zoomCap, zoom + d) end
function CenterCamera() centers = centers + 1 end
function GetPlayerFacing() return facing end
function UnitInVehicle() return false end
pads, reloads = {}, 0
Enum = { InputDeviceInterfaceType = { Mkb = 0, Gamepad = 1 } }
C_UI = { Reload = function() reloads = reloads + 1 end }
function SetUnitCursorTexture() return not npc.noIcon end
C_GamePad = { GetAllDeviceIDs = function() return pads end, GetActiveDeviceID = function() return 1 end, ButtonBindingToIndex = function(k) return ({ PADDUP = 0, PADDRIGHT = 1, PADDDOWN = 2, PADDLEFT = 3 })[k] end, GetDeviceMappedState = function() return { sticks = { stick }, buttons = { held.PADDUP or false, held.PADDRIGHT or false, held.PADDDOWN or false, held.PADDLEFT or false } } end }
function ConsoleExec(c) console[#console+1] = c end
C_Timer = { After = function(_, f) f() end }
function print(t) printed[#printed+1] = t end
function wipe(t) for k in pairs(t) do t[k] = nil end return t end
tinsert = table.insert
UISpecialFrames, SlashCmdList = {}, {}
function StaticPopup_Show(w) shownPopup = w end
function StaticPopup_Hide(w) if shownPopup == w then shownPopup = nil end end
function hooksecurefunc(n, f) local o = _G[n] _G[n] = function(...) o(...) f(...) end end
bindings = { MOUSEWHEELUP="CAMERAZOOMIN", MOUSEWHEELDOWN="CAMERAZOOMOUT", HOME="NEXTVIEW", W="MOVEFORWARD" }
overrides, bindCalls = {}, 0
function GetBindingAction(k, override) if override then return overrides[k] or "" end return bindings[k] or "" end
function GetBindingKey(c) local t = {} for k, v in pairs(bindings) do if v == c then t[#t+1] = k end end return unpack(t) end
function SetOverrideBindingClick(o, _, k, n) assert(not combat) bindCalls = bindCalls + 1 overrides[k] = n fire("UPDATE_BINDINGS") end
function SetOverrideBinding(o, _, k, c) assert(not combat) o.keys = { k } overrides[k] = c fire("UPDATE_BINDINGS") end
function ClearOverrideBindings(o) assert(not combat) if o.keys then overrides[o.keys[1]] = nil o.keys = nil return end for k, n in pairs(overrides) do if not k:find("^PAD") then overrides[k] = nil end end fire("UPDATE_BINDINGS") end
function no() return false end
inSecure = 0
frames = {}
npc, plates = nil, {}
function UnitExists(u) assert(u == "softinteract") return npc ~= nil and not npc.object end
function UnitIsGameObject() return npc ~= nil and npc.object == true end
addonState = 2
function UnitName(u) if u == "player" then return "Me" end return npc and npc.name end
function UnitIsInInteractRange() return npc.near end
function UnitHasLootInteraction() return npc.loot == true end
function UnitIsUnit(a, b) return npc ~= nil and a == npc.token end
function GetBindingText(k) return "<" .. k .. ">" end
C_NamePlate = { GetNamePlateForUnit = function() return directPlate end, GetNamePlates = function() return plates end }
local M = {}
function M:SetScript(e, f) self.scripts[e] = f end
function M:RegisterEvent(e) self.events[e] = true end
function M:Show() assert(not self.secure or not combat or inSecure > 0) self.shown = true end
function M:RegisterForClicks(...) self.clicks = { ... } end
function M:EnableGamePadStick(v) assert(not combat) self.stick = v end
function M:CreateMaskTexture() return CreateFrame() end
function M:Hide() assert(not self.secure or not combat or inSecure > 0) local was = self.shown self.shown = false if was and self.scripts.OnHide then self.scripts.OnHide(self) end end
function M:IsShown() return self.shown end
function M:SetParent(p) self.parent = p end
function M:SetColorTexture(r, g, b) self.color = { r, g, b } end
function M:SetAlpha(a) self.alpha = a end
function M:SetEnabled(v) self.disabled = not v end
function M:IsEnabled() return not self.disabled end
function M:GetText() return self.text end
function M:SetAtlas(a) self.atlas = a end
function M:GetAtlas() return self.atlas end
function M:GetVertexColor() return 1, 1, 1 end
function M:GetNormalTexture() return self.normal end
function M:SetText(t) self.text = t end
function M:SetShown(s) self.shown = s end
function M:SetPropagateKeyboardInput(v) assert(not combat) self.propagate = v end
function M:CreateTexture() return CreateFrame() end
function M:CreateFontString() return CreateFrame() end
for _, n in ipairs({"SetSize","SetPoint","SetFrameStrata","SetClampedToScreen","EnableMouse","SetMovable","RegisterForDrag","StartMoving","StopMovingOrSizing","SetBackdrop","EnableGamePadButton","SetAllPoints","ClearAllPoints","SetIgnoreParentScale","SetIgnoreParentAlpha","SetFrameLevel","SetTexture","SetVertexColor","SetWidth","AddMaskTexture","SetSwipeTexture","SetTexCoord","SetTextColor","SetDesaturated","SetSwipeColor","SetDrawEdge","SetCooldownFromDurationObject"}) do M[n] = function() end end
function CreateFrame(_, name, _, template)
	local f = setmetatable({ scripts = {}, events = {}, attributes = {}, refs = {}, shown = true,
		secure = template and template:find("Secure") ~= nil }, { __index = M })
	frames[#frames+1] = f if name then _G[name] = f end return f
end
function fire(e, ...) for _, f in ipairs(frames) do if f.events[e] and f.scripts.OnEvent then f.scripts.OnEvent(f, e, ...) end end end
function tick(s) for _ = 1, math.floor(s / 0.05 + 0.5) do for _, f in ipairs(frames) do if f.shown and f.scripts.OnUpdate then f.scripts.OnUpdate(f, 0.05) end end end end

-- Secure frames: snippets run with nothing of the addon's reachable, and only
-- they may change these frames or key overrides in combat.
strmatch = string.match
inSecure = 0
local function snippet(self, args, body, ...)
	local f = assert(loadstring("return function(" .. args .. ") " .. body .. " end"))()
	setfenv(f, { strmatch = strmatch, tonumber = tonumber, floor = math.floor, math = math, GetGamePadState = C_GamePad.GetDeviceMappedState,
		GetActionBarPage = C_ActionBar.GetActionBarPage, HasBonusActionBar = C_ActionBar.HasBonusActionBar, GetBonusBarIndex = C_ActionBar.GetBonusBarIndex,
		HasVehicleActionBar = C_ActionBar.HasVehicleActionBar, GetVehicleBarIndex = C_ActionBar.GetVehicleBarIndex, HasOverrideActionBar = no, HasTempShapeshiftActionBar = no })
	inSecure = inSecure + 1
	local result = f(self, ...)
	inSecure = inSecure - 1
	return result
end
function M:SetAttribute(n, v)
	assert(not self.secure or inSecure > 0 or not combat, "blocked in combat")
	self.attributes[n] = v
	local state = n:match("^state%-(.+)")
	local body = state and self.attributes["_onstate-" .. state]
	if body then snippet(self, "self,stateid,newstate", body, state, v) end
end
function M:GetAttribute(n) return self.attributes[n] end
function M:RunAttribute(n, ...) return snippet(self, "self,...", self.attributes[n], ...) end
function M:SetFrameRef(n, f) self.refs[n] = f end
function M:GetFrameRef(n) return self.refs[n] end
function M:ClearBindings() assert(inSecure > 0) for k in pairs(overrides) do if k:find("PAD") then overrides[k] = nil end end end
function M:SetBindingClick(p, k, n, b) assert(inSecure > 0 and p and _G[n]) overrides[k] = "CLICK " .. n .. ":" .. (b or "LeftButton") end
function M:SetBinding(p, k, c) assert(inSecure > 0 and p) overrides[k] = c end
function SecureHandlerSetFrameRef(f, n, r) assert(f.secure) f.refs[n] = r end
function SecureHandlerWrapScript(f, script, h, pre) assert(f.secure and h.secure and script == "OnClick") f.wrap = pre end
used = {}
function M:Click(b, up)
	local want = up and "AnyUp" or "AnyDown"
	if self.clicks and self.clicks[1] ~= want and self.clicks[2] ~= want then return end
	if self.wrap then
		local new = snippet(self, "self,button,down", self.wrap, b, not up)
		if new == false then return end
		b = new or b
	end
	if self.attributes.type == "action" then used[#used + 1] = self.attributes.action end
	if self.scripts.OnClick then self.scripts.OnClick(self, b) return end
	if self.attributes._onclick then snippet(self, "self,button,down", self.attributes._onclick, b, not up) end
	if self.attributes.type == "click" then self.attributes.clickbutton:Click(b) end
end
function RegisterStateDriver(f, state) assert(not combat) if state == "combat" then driver = { f, state } end f:SetAttribute("state-" .. state, "no") end
-- the game's controller mode
uiFocus, held, ran, oldAddons = false, {}, {}, {}
function IsKeyDown(k) return held[k] or false end
C_AddOns = { GetAddOnEnableState = function() return addonState end, IsAddOnLoaded = function(n) return oldAddons[n] or false end }
GamepadSharedUtility = { InputBindingManager = { IsOnlyCoreBindingSetActive = function() return not uiFocus end } }
local page, change, inspect = 1, CreateFrame(), CreateFrame()
change.scripts.OnClick = function(_, b) page = (page - 1 + (b == "RightButton" and -1 or 1)) % 3 + 1 end
inspect.scripts.OnClick = function() ran[#ran + 1] = "inspect" end
topBar = { IsVisible = function() return true end, Right = { ActionButton2 = inspect }, Left = CreateFrame() }
for i = 1, 4 do topBar.Left["ActionButton" .. i] = CreateFrame() end
GamepadMainActionBarFrame = { PageUnit = { PageTracker = { ChangePageButton = change }, GetCurrentPage = function() return page end,
	actionBars = { topBar = topBar } } }
actions, barPage, form, vehicle = {}, 1, false, false
C_ActionBar = { GetActionBarPage = function() return barPage end, HasBonusActionBar = function() return form end, GetBonusBarIndex = function() return 7 end,
	HasVehicleActionBar = function() return vehicle end, GetVehicleBarIndex = function() return 16 end, HasOverrideActionBar = no, HasTempShapeshiftActionBar = no,
	HasAction = function(a) return actions[a] ~= nil end, GetActionTexture = function() return 1 end, GetActionText = function(a) return actions[a] end,
	GetActionDisplayCount = function() return "" end, GetActionCooldownDuration = function() return {} end }
function GetActionInfo(a) return "macro", a end
-- the stick moved to x, y; with its direction buttons on, a crossing presses or releases one
function point(x, y)
	local function on(v) return v > 0.5 and 1 or v < -0.5 and -1 or 0 end
	local changed = on(x) ~= on(stick.x) or on(y) ~= on(stick.y)
	stick.x, stick.y = x, y
	local click = (overrides.PADLSTICKUP or ""):match("^CLICK ([^:]+)")
	if changed and click and temp.GamePadStickAxisButtons == "1" then _G[click]:Click("stick", x == 0 and y == 0) end
	tick(0.05)
end
-- the game's popups that don't take the buttons
GamepadMode = { PopupHandler = { visiblePopups = {} } }
answers = {}
function popupOpen(which, yes, no)
	local d = CreateFrame()
	d.which = which
	local function button(text) local b = CreateFrame() b.text = text b.shown = text ~= nil b.scripts.OnClick = function() answers[#answers + 1] = which .. " " .. text popupClose() end return b end
	local one, two = button(yes), button(no)
	d.GetButton1, d.GetButton2 = function() return one end, function() return two end
	GamepadMode.PopupHandler.visiblePopups = { d }
	return d
end
function popupClose() GamepadMode.PopupHandler.visiblePopups = {} end
function getPage() return page end
function setCombat(on)
	if on then fire("PLAYER_REGEN_DISABLED") end
	inSecure = inSecure + 1
	driver[1]:SetAttribute("state-" .. driver[2], on and "yes" or "no")
	inSecure = inSecure - 1
	combat = on
	if not on then fire("PLAYER_REGEN_ENABLED") end
	tick(0.1)
end
function GetRealmName() return "Realm" end
-- Alt, also from a gamepad button that stands in for it
function alt(on, state)
	inSecure = inSecure + 1
	driver[1]:SetAttribute("state-" .. (state or "alt"), on and "yes" or "no")
	inSecure = inSecure - 1
end
function press(k, seconds)
	local state = temp.GamePadEmulateAlt == k and "alt" or temp.GamePadEmulateShift == k and "shift" or temp.GamePadEmulateCtrl == k and "ctrl"
	if state then   -- the game's own tap or hold
		seconds = seconds or 0.1
		held[k] = true alt(true, state) tick(seconds)
		held[k] = nil
		if seconds * 1000 <= tonumber(temp.GamePadEmulateTapWindowMs) then
			local frame, button = (overrides[k] or ""):match("^CLICK ([^:]+):(.+)$")
			if frame then _G[frame]:Click(button) _G[frame]:Click(button, true) end
		end
		alt(false, state) tick(0.1)
		return
	end
	local action = overrides[k] or "game"
	held[k] = true
	local frame, button = action:match("^CLICK ([^:]+):(.+)$")
	if frame then _G[frame]:Click(button) else ran[#ran + 1] = action if commands[action] then commands[action]() end end
	tick(seconds or 0.1) held[k] = nil
	action = overrides[k] or "game"   -- the release goes by the keys as they are now
	frame, button = action:match("^CLICK ([^:]+):(.+)$")
	if frame then _G[frame]:Click(button, true) end
	tick(0.1)
end
commands = { WFACCESS_SETTINGS = function() WoWForeverAccessibility_ToggleWindow() end }

-- the game's row of small buttons, in its order; housing and the like are left out
CHARACTER_BUTTON, QUESTLOG_BUTTON, MAINMENU_BUTTON, BLIZZARD_STORE = "Character Info", "Quest Log", "Game Menu", "Shop"
function SetPortraitTexture(t, unit) t.atlas = "face of " .. unit end
function SetSmallGuildTabardTextures(unit, t) t.emblem = unit end
for i, name in ipairs({ "Character", "Profession", "Spellbook", "Talent", "Legacy", "QuestLog", "Guild", "LFD", "Collections", "Store", "MainMenu" }) do
	local b = CreateFrame("Button", name .. "MicroButton")
	b.layoutIndex, b.HasNotification = i, function() return b.new == true end
	if name ~= "Character" then b.normal = CreateFrame() b.normal.atlas = "UI-HUD-MicroMenu-" .. name .. "-Up" end
end
StoreMicroButton.clicks = { "AnyDown" }   -- the game's Click() counts as a release, which it listens for
StoreMicroButton.scripts.OnClick = function() ran[#ran + 1] = "shop" end
