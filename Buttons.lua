-- Buttons.lua: reaches the parts of the game's controller mode that need a second
-- stick, triggers or held button combinations, using only the left stick, the
-- D-pad, A, B, X, Y, LB and RB, one press at a time.
--
-- Y and the D-pad are taken over (plus others while something of ours is open). The
-- D-pad works the action wheels (Wheel.lua). Y opens a menu whose rows are the
-- game's own key binding commands, or in combat a wheel. With the wheels turned
-- off, the D-pad is the game's own, and Y in combat turns its page.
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
-- are on), state-popup (a question of the game's is up: "a" if A can answer it, "ab"
-- if B can too), menu (1: open) and wheel (0, or the one that's open: 1 up, 2 right, 3
-- down, 4 left).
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
	local stickCatcher = self:GetFrameRef("stickCatcher")
	if wheel then stickCatcher:Show() else stickCatcher:Hide() end
	if not free then return end
	if self:GetAttribute("menu") ~= 1 then
		if usesWheel then
			self:SetBindingClick(true, "PADDUP", "WoWForeverAccessibilityWheel", "1")
			self:SetBindingClick(true, "PADDRIGHT", "WoWForeverAccessibilityWheel", "2")
			self:SetBindingClick(true, "PADDDOWN", "WoWForeverAccessibilityWheel", "3")
			self:SetBindingClick(true, "PADDLEFT", "WoWForeverAccessibilityWheel", "4")
			-- These three also count as these keys (Wheel.lua), and the game has uses for
			-- some of the combinations.
			self:SetBindingClick(true, "ALT-PADDUP", "WoWForeverAccessibilityWheel", "1")
			self:SetBindingClick(true, "SHIFT-PADDRIGHT", "WoWForeverAccessibilityWheel", "2")
			self:SetBindingClick(true, "CTRL-PADDDOWN", "WoWForeverAccessibilityWheel", "3")
		end
		if wheel or (usesWheel and combat) then
			self:SetBindingClick(true, "PAD4", "WoWForeverAccessibilityWheel", "y")
		elseif combat then
			self:SetBindingClick(true, "PAD4", "WoWForeverAccessibilityPage", "LeftButton")
		else
			self:SetBindingClick(true, "PAD4", "WoWForeverAccessibilityMenu", "toggle")
		end
		if wheel then
			self:SetBindingClick(true, "PAD1", "WoWForeverAccessibilityWheel", "a")
			self:SetBindingClick(true, "PAD2", "WoWForeverAccessibilityWheelKeys", "close")
			self:SetBindingClick(true, "PAD3", "WoWForeverAccessibilityWheelKeys", "nothing")
			self:SetBindingClick(true, "PADLSTICKUP", "WoWForeverAccessibilityWheelKeys", "stick")
			self:SetBindingClick(true, "PADLSTICKRIGHT", "WoWForeverAccessibilityWheelKeys", "stick")
			self:SetBindingClick(true, "PADLSTICKDOWN", "WoWForeverAccessibilityWheelKeys", "stick")
			self:SetBindingClick(true, "PADLSTICKLEFT", "WoWForeverAccessibilityWheelKeys", "stick")
		elseif not combat then
			local popup = self:GetAttribute("state-popup")
			if popup == "a" or popup == "ab" then self:SetBindingClick(true, "PAD1", "WoWForeverAccessibilityAccept", "LeftButton") end
			if popup == "ab" then self:SetBindingClick(true, "PAD2", "WoWForeverAccessibilityDecline", "LeftButton") end
		end
		return
	end
	self:SetBindingClick(true, "PAD4", "WoWForeverAccessibilityMenu", "toggle")
	self:SetBindingClick(true, "PADDUP", "WoWForeverAccessibilityMenu", "up")
	self:SetBindingClick(true, "PADDDOWN", "WoWForeverAccessibilityMenu", "down")
	if usesWheel then
		self:SetBindingClick(true, "PADDLEFT", "WoWForeverAccessibilityMenu", "nothing")
		self:SetBindingClick(true, "PADDRIGHT", "WoWForeverAccessibilityMenu", "nothing")
	else
		self:SetBindingClick(true, "PADDLEFT", "WoWForeverAccessibilityPage", "RightButton")
		self:SetBindingClick(true, "PADDRIGHT", "WoWForeverAccessibilityPage", "LeftButton")
	end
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
for _, state in ipairs({ "combat", "window", "wheel", "popup" }) do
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

-- These press buttons of the game's own: on its action bar, the way its LB+RB
-- shortcut and Y do, and on its popups.
local function MakePresser(name)
	local button = CreateFrame("Button", name, UIParent, "SecureActionButtonTemplate")
	button:RegisterForClicks("AnyDown")
	button:SetAttribute("useOnKeyDown", true)
	button:SetAttribute("type", "click")
	return button
end
local pageButton = MakePresser("WoWForeverAccessibilityPage")
local inspectButton = MakePresser("WoWForeverAccessibilityInspect")
local acceptButton = MakePresser("WoWForeverAccessibilityAccept")
local declineButton = MakePresser("WoWForeverAccessibilityDecline")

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

local ready = false   -- Setup() has run

-- The D-pad's tap or hold rests on some game settings (see Wheel.lua). Core.lua asks
-- for them while neither a window nor our menu has the D-pad.
function ns.WantsHold()
	return ready and ns.On("yButton") and ns.On("wheel") and ns.ControllerUI()
		and (InCombatLockdown() or not (WindowHasButtons() or header:GetAttribute("menu") == 1))
end

local function CurrentPage()
	local unit = PageUnit()
	return unit and unit:GetCurrentPage() or 1
end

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
	ns.UpdateNative()
	header:SetAttribute("state-wheel", WheelState())
	header:SetAttribute("state-window", WindowState())
	RegisterStateDriver(header, "combat", "[combat] yes; no")
	RegisterStateDriver(header, "alt", "[mod:alt] yes; no")
	RegisterStateDriver(header, "shift", "[mod:shift] yes; no")
	RegisterStateDriver(header, "ctrl", "[mod:ctrl] yes; no")
end

---------------------------------------------------------------------------
-- Popups that don't take the buttons
---------------------------------------------------------------------------

-- In controller mode A accepts and B declines in the game's windows and popups.
-- But questions that come from someone or something else (an invite, a trade, a
-- resurrection) are left without the buttons, so that a jump can't answer them, and
-- the game's way to reach them needs a button this player doesn't have. So here A
-- and B answer them too, once they've been up for a moment and both are let go.
-- The number is that moment, in seconds.
local ANSWERABLE = {
	RESURRECT = 1.5, TRADE = 1.5, PARTY_INVITE = 1.5, GROUP_INVITE_CONFIRMATION = 1.5, CHAT_CHANNEL_INVITE = 1.5,
	VOICE_CHAT_JOIN_GROUP = 1.5, DUEL_REQUESTED = 1.5, PET_BATTLE_PVP_DUEL_REQUESTED = 1.5, RECOVER_CORPSE = 1.5,
	CONFIRM_SUMMON = 1.5, CONFIRM_SUMMON_SCENARIO = 1.5, CONFIRM_SUMMON_STARTING_AREA = 1.5, VOTE_BOOT_PLAYER = 1.5,
	LEAVING_TUTORIAL_AREA = 1.5, DEATH = 3,
}
local popup, popupFor = nil, 0
local popupHint = CreateFrame("Frame", "WoWForeverAccessibilityPopupHint", UIParent)
popupHint:SetSize(400, 30)
popupHint:SetFrameStrata("DIALOG")
popupHint.text = popupHint:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
popupHint.text:SetPoint("CENTER")
popupHint:Hide()

local function Usable(button) return button and button:IsShown() and button:IsEnabled() end

local function UpdatePopup(elapsed)   -- out of combat only
	local handler = GamepadMode and GamepadMode.PopupHandler
	local found
	if ns.On("yButton") and ns.ControllerUI() and handler and not WindowHasButtons() then
		for _, dialog in ipairs(handler.visiblePopups or {}) do
			if ANSWERABLE[dialog.which] and dialog:IsShown() then found = dialog break end
		end
	end
	local which = found and found.which
	if popup ~= which then popup, popupFor = which, 0 end
	local state = "no"
	if found then
		popupFor = popupFor + elapsed
		local one, two = found:GetButton1(), found:GetButton2()
		local was = header:GetAttribute("state-popup")
		local armed = popupFor >= ANSWERABLE[which] and ((was or "no") ~= "no" or not (IsKeyDown("PAD1") or IsKeyDown("PAD2")))
		if armed and Usable(one) then
			-- The second button of the death popup isn't a "no" but another way back.
			state = which ~= "DEATH" and Usable(two) and "ab" or "a"
			if acceptButton:GetAttribute("clickbutton") ~= one then acceptButton:SetAttribute("clickbutton", one) end
			if declineButton:GetAttribute("clickbutton") ~= two then declineButton:SetAttribute("clickbutton", two) end
			popupHint.text:SetText("A: " .. (one:GetText() or "") .. (state == "ab" and "     B: " .. (two:GetText() or "") or ""))
			popupHint:ClearAllPoints()
			popupHint:SetPoint("TOP", found, "BOTTOM", 0, -4)
		end
	end
	if header:GetAttribute("state-popup") ~= state then header:SetAttribute("state-popup", state) end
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
	window.hint = window:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
	window.hint:SetPoint("BOTTOM", 0, 20)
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
	local page, wheels = CurrentPage(), header:GetAttribute("state-wheel") == "yes"
	local open = header:GetAttribute("menu") == 1
	if open and not window then BuildWindow() end
	if window then
		window:SetShown(open)
		if open then
			window.page:SetText(wheels and "Menu" or ("Ability page %d of 3"):format(page))
			window.hint:SetText("Up/Down: choose     A: open     B: close" .. (wheels and "" or "\nLeft/Right: change ability page"))
			local row = header:GetAttribute("row")
			for i, line in ipairs(lines) do line.highlight:SetShown(i == row) end
		end
	end
	reminder:SetShown(ns.Get("reminder") and ns.On("yButton") and ns.ControllerUI())
	local combat = header:GetAttribute("state-combat") == "yes"
	if wheels then
		reminder.text:SetText(combat and "Y: change an action" or "Y: menu     Hold D-pad: change an action")
	else
		reminder.text:SetText(("%s     D-pad page %d"):format(combat and "Y: next page" or "Y: menu", page))
	end
	popupHint:SetShown(not combat and header:GetAttribute("wheel") == 0 and not open and (header:GetAttribute("state-popup") or "no") ~= "no")
	ns.ShowWheel(elapsed, PageUnit())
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
				ns.Print("ready. Press Y for the menu. The D-pad uses actions from your action bar: hold a direction to change its action. Auto Loot is on while the addon is on, so one press of X takes everything (/access has a switch for it).")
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
		ns.UpdateNative()
		local wheel = WheelState()
		if header:GetAttribute("state-wheel") ~= wheel then header:SetAttribute("state-wheel", wheel) end
		CloseAfterPress()
		UpdatePopup(elapsed)
	end
	Show(elapsed)
end)

function ns.ButtonStatus()
	ns.Print(("Buttons %s. Controller mode %s, ability page %d, combat %s, a window has the buttons: %s."):format(
		ready and "ready" or "not ready", ns.ControllerUI() and "on" or "off", CurrentPage(),
		tostring(header:GetAttribute("state-combat")), tostring(header:GetAttribute("state-window"))))
	ns.Print(("D-pad wheels: %s. The game times up: %s, right: %s, down: %s."):format(tostring(header:GetAttribute("state-wheel")),
		tostring(header:GetAttribute("native1")), tostring(header:GetAttribute("native2")), tostring(header:GetAttribute("native3"))))
	for _, key in ipairs({ "PAD4", "PAD1", "PADDUP", "PADDLEFT" }) do
		ns.Print(key .. " does: " .. tostring(GetBindingAction(key, true)))
	end
end
