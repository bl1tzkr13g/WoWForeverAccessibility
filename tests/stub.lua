saved = setmetatable({ cameraYawMoveSpeed="180", GamePadTankTurnSpeed="0", CameraKeepCharacterCentered="1", CameraFollowPitchSpeed="1" }, { __index = function() return "0.77" end })
temp, seenCVars, minimum, readonly = {}, {}, {}, {}
C_CVar = {
	GetCVar = function(n) seenCVars[n] = true return temp[n] or saved[n] end,
	SetTempCVar = function(n, v) assert(not (combat and (n == "SoftTargetInteract" or n == "SoftTargetInteractRange")), n) seenCVars[n] = true assert(type(v) == "string") if readonly[n] then error("ro") end if minimum[n] and tonumber(v) < minimum[n] then return end temp[n] = v end,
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
C_GamePad = { GetActiveDeviceID = function() return 1 end, GetDeviceMappedState = function() return { sticks = { stick } } end }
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
function GetBindingAction(k) return bindings[k] or "" end
function GetBindingKey(c) local t = {} for k, v in pairs(bindings) do if v == c then t[#t+1] = k end end return unpack(t) end
function SetOverrideBindingClick(o, _, k, n) assert(not combat) bindCalls = bindCalls + 1 overrides[k] = n fire("UPDATE_BINDINGS") end
function ClearOverrideBindings() assert(not combat) overrides = {} fire("UPDATE_BINDINGS") end
frames = {}
npc, plates = nil, {}
function UnitExists(u) assert(u == "softinteract") return npc ~= nil and not npc.object end
function UnitIsGameObject() return npc ~= nil and npc.object == true end
function UnitName() return npc and npc.name end
function UnitIsInInteractRange() return npc.near end
function UnitHasLootInteraction() return npc.loot == true end
function UnitIsUnit(a, b) return npc ~= nil and a == npc.token end
function GetBindingText(k) return "<" .. k .. ">" end
C_NamePlate = { GetNamePlateForUnit = function() return directPlate end, GetNamePlates = function() return plates end }
local M = {}
function M:SetScript(e, f) self.scripts[e] = f end
function M:RegisterEvent(e) self.events[e] = true end
function M:Show() self.shown = true end
function M:Hide() local was = self.shown self.shown = false if was and self.scripts.OnHide then self.scripts.OnHide(self) end end
function M:IsShown() return self.shown end
function M:SetAttribute(k, v) assert(not combat) self.attributes = self.attributes or {} self.attributes[k] = v end
function M:SetParent(p) self.parent = p end
function M:SetColorTexture(r, g, b) self.color = { r, g, b } end
function M:SetText(t) self.text = t end
function M:SetShown(s) self.shown = s end
function M:SetPropagateKeyboardInput(v) assert(not combat) self.propagate = v end
function M:CreateTexture() return CreateFrame() end
function M:CreateFontString() return CreateFrame() end
for _, n in ipairs({"SetSize","SetPoint","SetFrameStrata","SetClampedToScreen","EnableMouse","SetMovable","RegisterForDrag","StartMoving","StopMovingOrSizing","SetBackdrop","EnableGamePadButton","SetAllPoints","ClearAllPoints","SetIgnoreParentScale","SetIgnoreParentAlpha","RegisterForClicks"}) do M[n] = function() end end
function CreateFrame(_, name) local f = setmetatable({ scripts = {}, events = {}, shown = true }, { __index = M }) frames[#frames+1] = f if name then _G[name] = f end return f end
function fire(e, ...) for _, f in ipairs(frames) do if f.events[e] and f.scripts.OnEvent then f.scripts.OnEvent(f, e, ...) end end end
function tick(s) for _ = 1, math.floor(s / 0.05 + 0.5) do for _, f in ipairs(frames) do if f.shown and f.scripts.OnUpdate then f.scripts.OnUpdate(f, 0.05) end end end end
