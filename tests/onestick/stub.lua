-- Stand-in for the game: frames, secure snippets (run with the frame as "self")
-- and key overrides. Secure frames refuse addon changes in combat.
combat, uiFocus, padUI, held, printed, cvars = false, false, true, {}, {}, {}
overrides, ran = {}, {}
local inSecure = 0
strmatch = string.match
function InCombatLockdown() return combat end
function IsKeyDown(k) return held[k] or false end
function GetBindingAction(k) return overrides[k] or "" end
function print(t) printed[#printed + 1] = t end
C_Timer = { After = function(_, f) f() end }
C_CVar = { SetCVar = function(n, v) cvars[n] = v end }
InputUtil = { IsGamepadUIEnabled = function() return padUI end }
GamepadSharedUtility = { InputBindingManager = { IsOnlyCoreBindingSetActive = function() return not uiFocus end } }
SlashCmdList = {}
frames = {}
local M = {}
local function secure(self) assert(not self.secure or inSecure > 0 or not combat, "blocked in combat") end
local function snippet(self, args, body, ...)
	local f = assert(loadstring("return function(" .. args .. ") " .. body .. " end"))()
	setfenv(f, { strmatch = strmatch })   -- nothing else of the addon's is reachable
	inSecure = inSecure + 1
	f(self, ...)
	inSecure = inSecure - 1
end
function M:SetAttribute(n, v)
	secure(self)
	self.attributes[n] = v
	local state = n:match("^state%-(.+)")
	local body = state and self.attributes["_onstate-" .. state]
	if body then snippet(self, "self,stateid,newstate", body, state, v) end
end
function M:GetAttribute(n) return self.attributes[n] end
function M:RunAttribute(n) snippet(self, "self", self.attributes[n]) end
function M:SetFrameRef(n, f) self.refs[n] = f end
function M:GetFrameRef(n) return self.refs[n] end
function M:ClearBindings() assert(inSecure > 0) for k in pairs(overrides) do overrides[k] = nil end end
function M:SetBindingClick(p, k, n, b) assert(inSecure > 0 and p and _G[n]) overrides[k] = "CLICK " .. n .. ":" .. (b or "LeftButton") end
function M:SetBinding(p, k, c) assert(inSecure > 0 and p) overrides[k] = c end
function M:Click(b)
	if self.scripts.OnClick then self.scripts.OnClick(self, b) return end
	if self.attributes._onclick then snippet(self, "self,button,down", self.attributes._onclick, b, true) end
	if self.attributes.type == "click" then self.attributes.clickbutton:Click(b) end
end
function M:SetScript(e, f) self.scripts[e] = f end
function M:RegisterEvent(e) self.events[e] = true end
function M:SetShown(s) self.shown = s end
function M:Hide() self.shown = false end
function M:IsShown() return self.shown end
function M:SetText(t) self.text = t end
function M:CreateTexture() return CreateFrame() end
function M:CreateFontString() return CreateFrame() end
for _, n in ipairs({ "SetSize", "SetPoint", "ClearAllPoints", "SetFrameStrata", "SetBackdrop", "SetAllPoints", "SetColorTexture",
	"SetMovable", "SetClampedToScreen", "EnableMouse", "RegisterForDrag", "RegisterForClicks", "StartMoving", "StopMovingOrSizing" }) do
	M[n] = function() end
end
function CreateFrame(_, name, _, template)
	local f = setmetatable({ scripts = {}, events = {}, attributes = {}, refs = {}, shown = true,
		secure = template and template:find("Secure") ~= nil }, { __index = M })
	frames[#frames + 1] = f
	if name then _G[name] = f end
	return f
end
function RegisterStateDriver(f, state) assert(not combat) driver = { f, state } f:SetAttribute("state-" .. state, "no") end
-- the game's action bar
local page, change, inspect = 1, CreateFrame(), CreateFrame()
change.scripts.OnClick = function(_, b) page = (page - 1 + (b == "RightButton" and -1 or 1)) % 3 + 1 end
inspect.scripts.OnClick = function() ran[#ran + 1] = "inspect" end
GamepadMainActionBarFrame = { PageUnit = { PageTracker = { ChangePageButton = change }, GetCurrentPage = function() return page end,
	actionBars = { topBar = { Right = { ActionButton2 = inspect } } } } }
function getPage() return page end
-- the player and the game
function fire(e, ...) for _, f in ipairs(frames) do if f.events[e] then f.scripts.OnEvent(f, e, ...) end end end
function tick() for _, f in ipairs(frames) do if f.scripts.OnUpdate then f.scripts.OnUpdate(f, 0.5) end end end
function setCombat(on)
	inSecure = inSecure + 1
	driver[1]:SetAttribute("state-" .. driver[2], on and "yes" or "no")
	inSecure = inSecure - 1
	combat = on
	tick()
end
function press(k)
	local action = overrides[k] or "game"
	held[k] = true
	local frame, button = action:match("^CLICK ([^:]+):(.+)$")
	if frame then _G[frame]:Click(button) else ran[#ran + 1] = action end
	tick() held[k] = nil tick()
end
