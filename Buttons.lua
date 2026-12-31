-- Buttons.lua: reaches the parts of the game's controller mode that need a second
-- stick, triggers or held button combinations, using only the left stick, the
-- D-pad, A, B, X, Y, LB and RB, one press at a time.
--
-- Only Y and one more button are taken over (plus others while something of ours
-- is open). They work the action wheels (Wheel.lua); out of combat a second Y, with
-- nothing picked, opens a menu whose rows are the game's own key binding commands. With
-- the wheel turned off, Y opens the menu at once, and in combat it turns the
-- game's own action bar to its next page.
-- The key changes are made by a secure header, so they also work in combat.
local ADDON, ns = ...

-- label, key binding command (or "CLICK <button>")
local ROWS = {
	{ "Auto-run on or off", "TOGGLEAUTORUN" },
	{ "Put the camera behind me", "WFACCESS_RECENTER" },
	{ "Bags", "OPENALLBAGS" },
	{ "Quest log", "TOGGLEQUESTLOG" },
	{ "World map", "TOGGLEWORLDMAP" },
	{ "Character", "TOGGLECHARACTER0" },
	{ "Spellbook", "TOGGLESPELLBOOK" },
	{ "Talents", "TOGGLETALENTS" },
	{ "Professions", "TOGGLEPROFESSIONBOOK" },
	{ "Mounts and collections", "TOGGLECOLLECTIONS" },
	{ "Target myself", "TARGETSELF" },
	{ "Follow my target", "FOLLOWTARGET" },
	{ "Target's options (trade, invite...)", "CLICK WoWForeverAccessibilityInspect" },
	{ "Move to an open window", "TOGGLEUIFOCUS" },
	{ "Accessibility settings", "WFACCESS_SETTINGS" },
	{ "Game menu", "TOGGLEGAMEMENU" },
}

---------------------------------------------------------------------------
-- Secure part
---------------------------------------------------------------------------

local header = CreateFrame("Frame", "WoWForeverAccessibilityHeader", UIParent, "SecureHandlerStateTemplate")
ns.header = header

-- One place decides what every button does, from these attributes:
-- state-combat, state-window (yes: a game window has the buttons,
-- off: the player or the game has this turned off), state-wheel (yes: the wheels
-- are on), state-second (the second wheel's key, or none), menu (1: open) and wheel
-- (0, or the one that's open).
header:SetAttribute("update", [[
	self:ClearBindings()
	local combat = self:GetAttribute("state-combat") == "yes"
	local window = self:GetAttribute("state-window")
	local usesWheel = self:GetAttribute("state-wheel") == "yes"
	local free = window == "no" or (combat and window ~= "off")
	if combat or not free then self:SetAttribute("menu", 0) end
	if not free or not usesWheel then self:SetAttribute("wheel", 0) end
	local wheel = self:GetAttribute("wheel") ~= 0
	if not wheel then self:SetAttribute("pending", 0) end
	local second = self:GetAttribute("state-second")
	local stickCatcher = self:GetFrameRef("stickCatcher")
	if wheel then stickCatcher:Show() else stickCatcher:Hide() end
	if not free then return end
	if wheel then
		self:SetBindingClick(true, "PAD4", "WoWForeverAccessibilityWheel", "first")
		self:SetBindingClick(true, "PAD1", "WoWForeverAccessibilityWheel", "a")
		self:SetBindingClick(true, "PAD2", "WoWForeverAccessibilityWheelKeys", "close")
		self:SetBindingClick(true, "PAD3", "WoWForeverAccessibilityPage", "LeftButton")
		self:SetBindingClick(true, "PADLSTICKUP", "WoWForeverAccessibilityWheelKeys", "stick")
		self:SetBindingClick(true, "PADLSTICKRIGHT", "WoWForeverAccessibilityWheelKeys", "stick")
		self:SetBindingClick(true, "PADLSTICKDOWN", "WoWForeverAccessibilityWheelKeys", "stick")
		self:SetBindingClick(true, "PADLSTICKLEFT", "WoWForeverAccessibilityWheelKeys", "stick")
		if second ~= "none" then self:SetBindingClick(true, second, "WoWForeverAccessibilityWheel", "second") end
		return
	end
	if self:GetAttribute("menu") ~= 1 then
		if usesWheel then
			self:SetBindingClick(true, "PAD4", "WoWForeverAccessibilityWheel", "first")
			if second ~= "none" then self:SetBindingClick(true, second, "WoWForeverAccessibilityWheel", "second") end
		elseif combat then
			self:SetBindingClick(true, "PAD4", "WoWForeverAccessibilityPage", "LeftButton")
		else
			self:SetBindingClick(true, "PAD4", "WoWForeverAccessibilityMenu", "toggle")
		end
		return
	end
	self:SetBindingClick(true, "PAD4", "WoWForeverAccessibilityMenu", "toggle")
	self:SetBindingClick(true, "PADDUP", "WoWForeverAccessibilityMenu", "up")
	self:SetBindingClick(true, "PADDDOWN", "WoWForeverAccessibilityMenu", "down")
	self:SetBindingClick(true, "PADDLEFT", "WoWForeverAccessibilityPage", "RightButton")
	self:SetBindingClick(true, "PADDRIGHT", "WoWForeverAccessibilityPage", "LeftButton")
	self:SetBindingClick(true, "PAD2", "WoWForeverAccessibilityMenu", "close")
	self:SetBindingClick(true, "PAD3", "WoWForeverAccessibilityMenu", "nothing")
	local command = self:GetAttribute("command" .. self:GetAttribute("row"))
	local button = strmatch(command, "^CLICK (.+)$")
	if button then
		self:SetBindingClick(true, "PAD1", button, "LeftButton")
	else
		self:SetBinding(true, "PAD1", command)
	end
]])
for _, state in ipairs({ "combat", "window", "wheel" }) do
	header:SetAttribute("_onstate-" .. state, [[ self:RunAttribute("update") ]])
end
header:SetAttribute("_onstate-close", [[ self:SetAttribute("menu", 0) self:RunAttribute("update") ]])
header:SetAttribute("menu", 0)
header:SetAttribute("row", 1)
header:SetAttribute("rows", 1)

local menuButton = CreateFrame("Button", "WoWForeverAccessibilityMenu", UIParent, "SecureHandlerClickTemplate")
menuButton:RegisterForClicks("AnyDown")
menuButton:SetFrameRef("header", header)
menuButton:SetAttribute("_onclick", [[
	local header = self:GetFrameRef("header")
	local row, rows = header:GetAttribute("row"), header:GetAttribute("rows")
	if button == "toggle" then
		header:SetAttribute("menu", 1 - header:GetAttribute("menu"))
		row = 1
	elseif button == "up" then
		row = row > 1 and row - 1 or rows
	elseif button == "down" then
		row = row < rows and row + 1 or 1
	elseif button == "close" then
		header:SetAttribute("menu", 0)
	else
		return
	end
	header:SetAttribute("row", row)
	header:RunAttribute("update")
]])

-- These two press buttons of the game's own action bar, the way the game's LB+RB
-- shortcut and Y do.
local function MakePresser(name)
	local button = CreateFrame("Button", name, UIParent, "SecureActionButtonTemplate")
	button:RegisterForClicks("AnyDown")
	button:SetAttribute("useOnKeyDown", true)
	button:SetAttribute("type", "click")
	return button
end
local pageButton = MakePresser("WoWForeverAccessibilityPage")
local inspectButton = MakePresser("WoWForeverAccessibilityInspect")

---------------------------------------------------------------------------
-- What the game's controller mode is doing (only ever read, never changed)
---------------------------------------------------------------------------

local function PageUnit() return GamepadMainActionBarFrame and GamepadMainActionBarFrame.PageUnit end

-- True while a window, or a held LB/RB, has its own use for the buttons.
local function WindowHasButtons()
	if WoWForeverAccessibilitySettings and WoWForeverAccessibilitySettings:IsShown() then return true end
	local manager = GamepadSharedUtility and GamepadSharedUtility.InputBindingManager
	return manager ~= nil and not manager:IsOnlyCoreBindingSetActive()
end

local function WindowState()
	if not ns.ControllerUI() or not ns.On("yButton") then return "off" end
	return WindowHasButtons() and "yes" or "no"
end

local function WheelState() return ns.On("wheel") and "yes" or "no" end

-- The hold style rests on two game settings (see Wheel.lua), asked for by Core.lua
-- while no window has Y. If the game doesn't take them, Y works in the press style.
function ns.WantsHold()
	return ns.On("yButton") and ns.On("wheel") and ns.On("holdStyle") and ns.ControllerUI()
		and (InCombatLockdown() or not WindowHasButtons())
end

local function StyleState()
	local second = ns.SecondKey()
	return ns.WantsHold() and C_CVar.GetCVar("GamePadEmulateAlt") == "PAD4"
		and (second == "none" or C_CVar.GetCVar("GamePadEmulateShift") == second) and "hold" or "press"
end

local function CurrentPage()
	local unit = PageUnit()
	return unit and unit:GetCurrentPage() or 1
end

local ready = false
local function Setup()
	if ready or InCombatLockdown() or not ns.ControllerUI() then return end
	local unit = PageUnit()
	if not (unit and unit.PageTracker and unit.PageTracker.ChangePageButton) then return end
	ready = true
	pageButton:SetAttribute("clickbutton", unit.PageTracker.ChangePageButton)
	inspectButton:SetAttribute("clickbutton", unit.actionBars.topBar.Right.ActionButton2)
	for i, row in ipairs(ROWS) do header:SetAttribute("command" .. i, row[2]) end
	header:SetAttribute("rows", #ROWS)
	ns.SetupWheel()
	header:SetAttribute("state-style", StyleState())
	header:SetAttribute("state-wheel", WheelState())
	header:SetAttribute("state-window", WindowState())
	RegisterStateDriver(header, "combat", "[combat] yes; no")
	RegisterStateDriver(header, "alt", "[mod:alt] yes; no")
	RegisterStateDriver(header, "shift", "[mod:shift] yes; no")
end

---------------------------------------------------------------------------
-- What the player sees
---------------------------------------------------------------------------

local ROW_HEIGHT, WIDTH = 34, 460
local window, lines

local function BuildWindow()
	window = CreateFrame("Frame", "WoWForeverAccessibilityMenuWindow", UIParent, "BackdropTemplate")
	window:SetSize(WIDTH, 60 + #ROWS * ROW_HEIGHT + 64)
	window:SetPoint("CENTER")
	window:SetFrameStrata("DIALOG")
	window:SetBackdrop({
		bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
		edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
		tile = true, tileSize = 32, edgeSize = 32,
		insets = { left = 11, right = 12, top = 12, bottom = 11 },
	})
	window.page = window:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
	window.page:SetPoint("TOP", 0, -20)
	local hint = window:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
	hint:SetPoint("BOTTOM", 0, 20)
	hint:SetText("Up/Down: choose     A: open     B: close\nLeft/Right: change ability page")
	lines = {}
	for i, row in ipairs(ROWS) do
		local line = CreateFrame("Frame", nil, window)
		line:SetSize(WIDTH - 40, ROW_HEIGHT - 2)
		line:SetPoint("TOPLEFT", 20, -52 - (i - 1) * ROW_HEIGHT)
		line.highlight = line:CreateTexture(nil, "BACKGROUND")
		line.highlight:SetAllPoints()
		line.highlight:SetColorTexture(1, 0.82, 0, 0.35)
		local label = line:CreateFontString(nil, "ARTWORK", "GameFontHighlightHuge")
		label:SetPoint("LEFT", 12, 0)
		label:SetText(row[1])
		lines[i] = line
	end
end

local reminder = CreateFrame("Frame", "WoWForeverAccessibilityReminder", UIParent)
reminder:SetSize(260, 30)
reminder:SetMovable(true)
reminder:SetClampedToScreen(true)
reminder:EnableMouse(true)
reminder:RegisterForDrag("LeftButton")
reminder:SetScript("OnDragStart", reminder.StartMoving)
reminder:SetScript("OnDragStop", function()
	reminder:StopMovingOrSizing()
	local point, _, relative, x, y = reminder:GetPoint(1)
	ns.Keep("reminderPlace", { point, relative, x, y })
end)
reminder.text = reminder:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
reminder.text:SetPoint("CENTER")
reminder:Hide()

local function PlaceReminder()
	local place = ns.Get("reminderPlace") or { "BOTTOM", "BOTTOM", 0, 270 }
	reminder:ClearAllPoints()
	reminder:SetPoint(place[1], UIParent, place[2], place[3], place[4])
end

local function Show(elapsed)
	local page = CurrentPage()
	local open = header:GetAttribute("menu") == 1
	if open and not window then BuildWindow() end
	if window then
		window:SetShown(open)
		if open then
			window.page:SetText(("Ability page %d of 3"):format(page))
			local row = header:GetAttribute("row")
			for i, line in ipairs(lines) do line.highlight:SetShown(i == row) end
		end
	end
	reminder:SetShown(ns.Get("reminder") and ns.On("yButton") and ns.ControllerUI())
	local does = header:GetAttribute("state-combat") == "yes" and "Y: next page" or "Y: menu"
	if header:GetAttribute("state-wheel") == "yes" then does = ns.ButtonText(1)
		if ns.SecondKey() ~= "none" then does = does .. "     " .. ns.ButtonText(2) end
	end
	reminder.text:SetText(("%s     D-pad page %d"):format(does, page))
	ns.ShowWheel(elapsed, page)
end

---------------------------------------------------------------------------
-- Keeping up with the game
---------------------------------------------------------------------------

-- The game runs a row's command itself, so the addon isn't told about it. It
-- closes the menu when A comes back up.
local aWasDown, closes = nil, 0
local function CloseAfterPress()
	if header:GetAttribute("menu") ~= 1 then
		aWasDown = nil
		return
	end
	local down = IsKeyDown("PAD1")
	if aWasDown == false and down then
		aWasDown = "pressed"
	elseif aWasDown == "pressed" and not down then
		aWasDown, closes = nil, closes + 1
		header:SetAttribute("state-close", closes)
	elseif aWasDown == nil then
		-- A held from before the menu opened doesn't count until it's let go.
		if not down then aWasDown = false end
	end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:SetScript("OnEvent", function(_, event, arg)
	if event == "ADDON_LOADED" then
		if arg ~= ADDON then return end
		PlaceReminder()
	else
		C_Timer.After(1, function()
			Setup()
			for _, old in ipairs({ "LockedCam", "OneStick" }) do
				if C_AddOns.IsAddOnLoaded(old) then
					ns.Print("the old " .. old .. " addon is still installed and does the same things. Close the game and delete its folder.")
				end
			end
			if not ns.Get("on") then
				ns.Print("the addon is off. Type /access on to turn it on.")
				return
			end
			if not ready and not InCombatLockdown() then
				ns.Print("controller mode is off, so Y has no menu yet. Type /access and choose Turn on controller mode.")
			end
			if ready and not ns.Get("seenButtons") then
				ns.Keep("seenButtons", true)
				ns.Print("ready. Press Y for the action wheel, and Y again for the menu. Auto Loot is on while the addon is on, so one press of X takes everything (/access has a switch for it).")
			end
		end)
	end
end)

local waited, heldBefore = 0, nil
events:SetScript("OnUpdate", function(_, elapsed)
	if not ready then
		waited = waited + elapsed
		if waited < 1 then return end
		waited = 0
		Setup()
		if not ready then return end
	end
	if not InCombatLockdown() then
		local state = WindowState()
		if header:GetAttribute("state-window") ~= state then header:SetAttribute("state-window", state) end
		if ns.WantsHold() ~= heldBefore then
			heldBefore = ns.WantsHold()
			ns.HoldSettings()
		end
		ns.UpdateSecond()
		local style = StyleState()
		if header:GetAttribute("state-style") ~= style then header:SetAttribute("state-style", style) end
		local wheel = WheelState()
		if header:GetAttribute("state-wheel") ~= wheel then header:SetAttribute("state-wheel", wheel) end
		CloseAfterPress()
	end
	Show(elapsed)
end)

function ns.ButtonStatus()
	ns.Print(("Buttons %s. Controller mode %s, ability page %d, combat %s, a window has the buttons: %s."):format(
		ready and "ready" or "not ready", ns.ControllerUI() and "on" or "off", CurrentPage(),
		tostring(header:GetAttribute("state-combat")), tostring(header:GetAttribute("state-window"))))
	ns.Print(("Wheel: %s, Y works by %s, the game's tap setting is %s."):format(tostring(header:GetAttribute("state-wheel")),
		tostring(header:GetAttribute("state-style")), tostring(C_CVar.GetCVar("GamePadEmulateAlt"))))
	for _, key in ipairs({ "PAD4", "PAD1", "PADDUP" }) do
		ns.Print(key .. " does: " .. tostring(GetBindingAction(key, true)))
	end
end
