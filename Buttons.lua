-- Buttons.lua: reaches the parts of the game's controller screen that need a second
-- stick, triggers or held button combinations, using only the left stick, the
-- D-pad, A, B, X, Y, LB, RB and Menu, one press at a time.
--
-- Menu, Y and the D-pad are taken over (plus others while something of ours is
-- open). The D-pad works the action wheels (Wheel.lua), and Y opens one without a
-- hold. With the wheels turned off, the D-pad is the game's own, and Y turns its page.
-- Outside combat Menu opens a menu whose rows are the game's own key binding commands.
-- The key changes are made by a secure header, so they also work in combat.
--
-- On the game's normal screen (its "Gamepad UI" off) the game gives the controller
-- little to do, so there RB, LB, A and B are set here too, to what they do on the
-- controller screen.
local ADDON, ns = ...

-- The left side of the menu is the game's row of small buttons, as the game shows it:
-- its button, its name for it, and the key binding command (or "CLICK <button>").
local MICRO = {
	{ "CharacterMicroButton", "CHARACTER_BUTTON", "TOGGLECHARACTER0" },
	{ "ProfessionMicroButton", "PROFESSIONS_BUTTON", "TOGGLEPROFESSIONBOOK" },
	{ "SpellbookMicroButton", "SPELLBOOK_BUTTON", "TOGGLESPELLBOOK" },
	{ "TalentMicroButton", "PLAYERSPELLS_BUTTON", "TOGGLETALENTS" },
	{ "LegacyMicroButton", "LEGACY_BUTTON", "TOGGLELEGACYSYSTEM" },
	{ "QuestLogMicroButton", "QUESTLOG_BUTTON", "TOGGLEQUESTLOG" },
	{ "GuildMicroButton", "GUILD", "TOGGLEGUILDTAB" },
	{ "LFDMicroButton", "DUNGEONS_BUTTON", "TOGGLEGROUPFINDER" },
	{ "CollectionsMicroButton", "COLLECTIONS", "TOGGLECOLLECTIONS" },
	{ "StoreMicroButton", "BLIZZARD_STORE", "CLICK WoWForeverAccessibilityStore" },
	{ "MainMenuMicroButton", "MAINMENU_BUTTON", "TOGGLEGAMEMENU" },
}
-- The right side: label, command, the game's picture for it, and whether it only
-- works on the controller screen.
local EXTRA = {
	{ "Accessibility settings", "WFACCESS_SETTINGS", "Interface\\Icons\\INV_Misc_Spyglass_03" },
	{ "Bags", "OPENALLBAGS", "gamepad-radial-icon-bags" },
	{ "World map", "TOGGLEWORLDMAP", "gamepad-radial-icon-fullmap-up" },
	{ "Auto-run on or off", "TOGGLEAUTORUN", "Interface\\Icons\\Ability_Rogue_Sprint" },
	{ "Put the camera behind me", "WFACCESS_RECENTER", "gamepad-radial-icon-inspecthud-up" },
	{ "Target myself", "TARGETSELF", "gamepad-radial-icon-targeting-up" },
	{ "Follow my target", "FOLLOWTARGET", "Interface\\Icons\\Ability_Tracking" },
	{ "Target's options (trade...)", "CLICK WoWForeverAccessibilityInspect", "gamepad-radial-icon-group-up", true },
	{ "Move to an open window", "TOGGLEUIFOCUS", "gamepad-radial-icon-controllermap", true },
}

---------------------------------------------------------------------------
-- Secure part
---------------------------------------------------------------------------

local header = CreateFrame("Frame", "WoWForeverAccessibilityHeader", UIParent, "SecureHandlerStateTemplate")
ns.header = header

-- One place decides what every button does, from these attributes:
-- state-combat, state-window (yes: a game window has the buttons,
-- off: the player or the game has this turned off), state-wheel (yes: the wheels
-- are on), state-plain (yes: the game's normal screen), state-close (yes: B closes a
-- window there), state-popup (a question of the game's is up: "a" if A can answer it, "ab"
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
	local plain = self:GetAttribute("state-plain") == "yes"
	if self:GetAttribute("menu") ~= 1 then
		if plain then
			self:SetBinding(true, "PADRSHOULDER", "TARGETNEARESTENEMY")
			self:SetBinding(true, "PADLSHOULDER", "TARGETNEARESTFRIEND")
			self:SetBinding(true, "PAD1", "JUMP")
			if not combat and self:GetAttribute("state-close") == "yes" then
				self:SetBinding(true, "PAD2", "TOGGLEGAMEMENU")
			else
				self:SetBindingClick(true, "PAD2", "WoWForeverAccessibilityStop", "LeftButton")
			end
		end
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
		if usesWheel then
			self:SetBindingClick(true, "PAD4", "WoWForeverAccessibilityWheel", "y")
		elseif not plain then
			self:SetBindingClick(true, "PAD4", "WoWForeverAccessibilityPage", "LeftButton")
		end
		-- In combat, Menu is the game's own: its game menu.
		if not combat then self:SetBindingClick(true, "PADFORWARD", "WoWForeverAccessibilityMenu", "toggle") end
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
	self:SetBindingClick(true, "PADFORWARD", "WoWForeverAccessibilityMenu", "toggle")
	self:SetBindingClick(true, "PADDUP", "WoWForeverAccessibilityMenu", "up")
	self:SetBindingClick(true, "PADDDOWN", "WoWForeverAccessibilityMenu", "down")
	self:SetBindingClick(true, "PADDLEFT", "WoWForeverAccessibilityMenu", "side")
	self:SetBindingClick(true, "PADDRIGHT", "WoWForeverAccessibilityMenu", "side")
	self:SetBindingClick(true, "PAD4", "WoWForeverAccessibilityMenu", "nothing")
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
for _, state in ipairs({ "combat", "window", "wheel", "popup", "plain", "close" }) do
	header:SetAttribute("_onstate-" .. state, [[ self:RunAttribute("update") ]])
end
header:SetAttribute("_onstate-done", [[ self:SetAttribute("menu", 0) self:RunAttribute("update") ]])
header:SetAttribute("menu", 0)
header:SetAttribute("row", 1)
header:SetAttribute("rows", 1)
header:SetAttribute("left", 1)   -- how many of the rows are on the left side

local menuButton = CreateFrame("Button", "WoWForeverAccessibilityMenu", UIParent, "SecureHandlerClickTemplate")
menuButton:RegisterForClicks("AnyDown")
menuButton:SetFrameRef("header", header)
menuButton:SetAttribute("_onclick", [[
	local header = self:GetFrameRef("header")
	local row, rows, left = header:GetAttribute("row"), header:GetAttribute("rows"), header:GetAttribute("left")
	if button == "toggle" then
		header:SetAttribute("menu", 1 - header:GetAttribute("menu"))
		header:SetAttribute("wheel", 0)
		row = 1
	elseif button == "up" then
		row = row > 1 and row - 1 or rows
	elseif button == "down" then
		row = row < rows and row + 1 or 1
	elseif button == "side" then
		if row > left then
			row = row - left
			if row > left then row = left end
		elseif rows > left then
			row = row + left
			if row > rows then row = rows end
		end
	elseif button == "close" then
		header:SetAttribute("menu", 0)
	else
		return
	end
	header:SetAttribute("row", row)
	header:RunAttribute("update")
]])

-- These press buttons of the game's own: on its action bar, the way its LB+RB
-- shortcut and Y do, in its row of small buttons, and on its popups.
local function MakePresser(name)
	local button = CreateFrame("Button", name, UIParent, "SecureActionButtonTemplate")
	button:RegisterForClicks("AnyDown")
	button:SetAttribute("useOnKeyDown", true)
	button:SetAttribute("type", "click")
	return button
end
local pageButton = MakePresser("WoWForeverAccessibilityPage")
local inspectButton = MakePresser("WoWForeverAccessibilityInspect")
local storeButton = MakePresser("WoWForeverAccessibilityStore")
local stopButton = MakePresser("WoWForeverAccessibilityStop")
stopButton:SetAttribute("type", "macro")
stopButton:SetAttribute("macrotext", "/stopcasting\n/cleartarget [nocombat]")
local acceptButton = MakePresser("WoWForeverAccessibilityAccept")
local declineButton = MakePresser("WoWForeverAccessibilityDecline")

---------------------------------------------------------------------------
-- What the game's controller screen is doing (only ever read, never changed)
---------------------------------------------------------------------------

local function PageUnit() return GamepadMainActionBarFrame and GamepadMainActionBarFrame.PageUnit end

function ns.GameHasButtons()
	local manager = GamepadSharedUtility and GamepadSharedUtility.InputBindingManager
	return manager ~= nil and not manager:IsOnlyCoreBindingSetActive()
end

-- True while a window, or a held LB/RB, has its own use for the buttons.
local function WindowHasButtons()
	if WoWForeverAccessibilitySettings and WoWForeverAccessibilitySettings:IsShown() then return true end
	return ns.QuestHasButtons() or ns.GameHasButtons()
end

local function WindowState()
	if not ns.ControllerWorks() or not ns.On("yButton") then return "off" end
	return WindowHasButtons() and "yes" or "no"
end

-- On the normal screen: is there something open that Escape would close?
local function SomethingOpen()
	if GameMenuFrame:IsShown() or SettingsPanel:IsShown() or IsAnyBagOpen() then return true end
	for _, place in ipairs({ "left", "center", "right", "doublewide", "fullscreen" }) do
		if GetUIPanel(place) then return true end
	end
	return false
end

local function WheelState() return ns.On("wheel") and "yes" or "no" end

local ready = false   -- Setup() has run

-- The D-pad's tap or hold rests on some game settings (see Wheel.lua). Core.lua asks
-- for them while neither a window nor our menu has the D-pad.
function ns.WantsHold()
	return ready and ns.On("yButton") and ns.On("wheel") and ns.ControllerWorks()
		and (InCombatLockdown() or not (WindowHasButtons() or header:GetAttribute("menu") == 1))
end

local function CurrentPage()
	local unit = PageUnit()
	return unit and unit:GetCurrentPage() or 1
end

-- What's in the menu follows the game's row of small buttons, which can lack some
-- (what the game has turned off, or a trial can't use). Out of combat, menu closed.
local rows, leftRows = {}, 0
local function UpdateRows()
	local micro = {}
	for _, entry in ipairs(MICRO) do
		local button = _G[entry[1]]
		if button and button.layoutIndex and button:IsShown() then
			micro[#micro + 1] = { label = _G[entry[2]] or entry[2], command = entry[3], button = button, name = entry[1] }
		end
	end
	table.sort(micro, function(a, b) return a.button.layoutIndex < b.button.layoutIndex end)
	leftRows = #micro
	for _, entry in ipairs(EXTRA) do
		if not entry[4] or ns.ControllerUI() then micro[#micro + 1] = { label = entry[1], command = entry[2], icon = entry[3] } end
	end
	rows = micro
	for i, row in ipairs(rows) do
		if header:GetAttribute("command" .. i) ~= row.command then header:SetAttribute("command" .. i, row.command) end
	end
	if header:GetAttribute("rows") ~= #rows then header:SetAttribute("rows", #rows) end
	if header:GetAttribute("left") ~= leftRows then header:SetAttribute("left", leftRows) end
end

-- The LT, RT and LT+RT groups of the game's bar can't be used without triggers. They're
-- made see-through by what they hang on, which the game itself never fades. What's in
-- them stays there.
local function UpdateTriggers()
	local unit, alpha = PageUnit(), (not ns.Get("on") or ns.Get("triggers")) and 1 or 0
	for _, name in ipairs({ "LeftCenteredAnchor", "RightCenteredAnchor", "BottomCenteredAnchor" }) do
		local group = unit and unit[name]
		if group and group:GetAlpha() ~= alpha then group:SetAlpha(alpha) end
	end
end

-- The screen can also be switched in the game's own options, so this is looked at
-- again and again. Out of combat.
local function UpdateScreen()
	local unit = PageUnit()
	local changer = unit and unit.PageTracker and unit.PageTracker.ChangePageButton
	if changer and pageButton:GetAttribute("clickbutton") ~= changer then
		pageButton:SetAttribute("clickbutton", changer)
		inspectButton:SetAttribute("clickbutton", unit.actionBars.topBar.Right.ActionButton2)
	end
	local plain = ns.ControllerUI() and "no" or "yes"
	if header:GetAttribute("state-plain") ~= plain then header:SetAttribute("state-plain", plain) end
	local close = plain == "yes" and SomethingOpen() and "yes" or "no"
	if header:GetAttribute("state-close") ~= close then header:SetAttribute("state-close", close) end
end

local function Setup()
	if ready or InCombatLockdown() or not ns.ControllerWorks() then return end
	if ns.ControllerUI() then
		local unit = PageUnit()
		if not (unit and unit.PageTracker and unit.PageTracker.ChangePageButton) then return end
	end
	ready = true
	UpdateScreen()
	storeButton:SetAttribute("clickbutton", StoreMicroButton)
	UpdateRows()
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

-- On the controller screen A accepts and B declines in the game's windows and popups.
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

-- On the normal screen no popup listens to the controller, so there it's all of them,
-- apart from the ones about addons.
local function PopupToAnswer()
	local found
	if ns.ControllerUI() then
		local handler = GamepadMode and GamepadMode.PopupHandler
		for _, dialog in ipairs(handler and handler.visiblePopups or {}) do
			if not found and ANSWERABLE[dialog.which] and dialog:IsShown() then found = dialog end
		end
	else
		StaticPopup_ForEachShownDialog(function(dialog)
			if not found and dialog.which and not dialog.which:find("^ADDON") then found = dialog end
		end)
	end
	return found
end

local function UpdatePopup(elapsed)   -- out of combat only
	local found = ns.On("yButton") and ns.ControllerWorks() and not WindowHasButtons() and PopupToAnswer() or nil
	local which = found and found.which
	if popup ~= which then popup, popupFor = which, 0 end
	local state = "no"
	if found then
		popupFor = popupFor + elapsed
		local one, two = found:GetButton1(), found:GetButton2()
		local was = header:GetAttribute("state-popup")
		local armed = popupFor >= (ANSWERABLE[which] or 1.5) and ((was or "no") ~= "no" or not (IsKeyDown("PAD1") or IsKeyDown("PAD2")))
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

local ROW_HEIGHT, COLUMN = 44, 400
local window
local lines = {}

local function BuildWindow()
	window = CreateFrame("Frame", "WoWForeverAccessibilityMenuWindow", UIParent, "BackdropTemplate")
	window:SetPoint("CENTER")
	window:SetFrameStrata("DIALOG")
	window:SetBackdrop({
		bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
		edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
		tile = true, tileSize = 32, edgeSize = 32,
		insets = { left = 11, right = 12, top = 12, bottom = 11 },
	})
	window.title = window:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
	window.title:SetPoint("TOP", 0, -20)
	window.title:SetText("Menu")
	window.hint = window:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
	window.hint:SetPoint("BOTTOM", 0, 20)
	window.hint:SetText("D-pad: choose     A: open     B: close")
end

local function MakeLine()
	local line = CreateFrame("Frame", nil, window)
	line:SetSize(COLUMN - 10, ROW_HEIGHT - 2)
	line.highlight = line:CreateTexture(nil, "BACKGROUND")
	line.highlight:SetAllPoints()
	line.highlight:SetColorTexture(1, 0.82, 0, 0.35)
	-- the size and parts of one of the game's small buttons
	line.back = line:CreateTexture(nil, "BORDER")
	line.back:SetSize(32, 40)
	line.back:SetPoint("LEFT", 8, 0)
	line.back:SetAtlas("UI-HUD-MicroMenu-ButtonBG-Up")
	line.icon = line:CreateTexture(nil, "ARTWORK")
	line.icon:SetPoint("CENTER", line.back, "CENTER")
	line.emblem = line:CreateTexture(nil, "OVERLAY")
	line.emblem:SetSize(12, 14)
	line.emblem:SetPoint("CENTER", line.back, "CENTER", 0, 2)
	line.news = line:CreateTexture(nil, "OVERLAY")
	line.news:SetSize(21, 21)
	line.news:SetPoint("TOP", line.back, "TOP", 0, 6)
	line.news:SetAtlas("UI-HUD-MicroMenu-Communities-Icon-Notification")
	line.label = line:CreateFontString(nil, "ARTWORK", "GameFontHighlightHuge")
	line.label:SetPoint("LEFT", 52, 0)
	return line
end

-- A row's picture. The game's small buttons are copied as they look right now: the
-- player's face, the guild's emblem and color, greyed out, or something new.
local function DrawIcon(line, row)
	local icon, button = line.icon, row.button
	local normal = button and button:GetNormalTexture()
	local atlas = button and normal and normal:GetAtlas()
	icon:SetTexCoord(0, 1, 0, 1)
	icon:SetVertexColor(1, 1, 1)
	icon:SetSize(28, 28)
	line.emblem:Hide()
	if row.name == "CharacterMicroButton" then
		SetPortraitTexture(icon, "player")
		icon:SetTexCoord(0.2, 0.8, 0.0666, 0.9)
		icon:SetSize(18, 26)
	elseif atlas then
		icon:SetAtlas(atlas)
		icon:SetVertexColor(normal:GetVertexColor())
		icon:SetSize(32, 40)
		if button.Emblem and button.Emblem:IsShown() then
			SetSmallGuildTabardTextures("player", line.emblem)
			line.emblem:Show()
		end
	elseif row.icon and row.icon:find("^Interface") then
		icon:SetTexture(row.icon)
		icon:SetSize(22, 22)
	elseif row.icon then
		icon:SetAtlas(row.icon)
	end
	local usable = not button or button:IsEnabled()
	icon:SetDesaturated(not usable)
	line.label:SetTextColor(usable and 1 or 0.5, usable and 1 or 0.5, usable and 1 or 0.5)
	line.news:SetShown(button ~= nil and button.HasNotification ~= nil and button:HasNotification())
end

local function FillWindow()
	if not window then BuildWindow() end
	window:SetSize(40 + 2 * COLUMN, 60 + math.max(leftRows, #rows - leftRows) * ROW_HEIGHT + 56)
	for i, row in ipairs(rows) do
		local line = lines[i] or MakeLine()
		lines[i] = line
		local right = i > leftRows
		line:ClearAllPoints()
		line:SetPoint("TOPLEFT", 20 + (right and COLUMN or 0), -52 - ((right and i - leftRows or i) - 1) * ROW_HEIGHT)
		line.label:SetText(row.label)
		DrawIcon(line, row)
		line:Show()
	end
	for i = #rows + 1, #lines do lines[i]:Hide() end
end

local reminder = CreateFrame("Frame", "WoWForeverAccessibilityReminder", UIParent)
reminder:SetSize(230, 44)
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

-- Until it's dragged somewhere, it's just above the D-pad on screen, clear of the game's
-- bars in the middle, and goes along when that is dragged.
function ns.PlaceReminder()
	local place, pad = ns.Get("reminderPlace"), WoWForeverAccessibilityPad
	reminder:ClearAllPoints()
	if place then
		reminder:SetPoint(place[1], UIParent, place[2], place[3], place[4])
	elseif pad then
		reminder:SetPoint("BOTTOM", pad, "TOP", 0, 6)
	else
		reminder:SetPoint("LEFT", UIParent, "LEFT", 10, 100)
	end
end

local function Show(elapsed)
	local page, wheels = CurrentPage(), header:GetAttribute("state-wheel") == "yes"
	local open = header:GetAttribute("menu") == 1
	if open and not (window and window:IsShown()) then FillWindow() end
	if window then
		window:SetShown(open)
		if open then
			local row = header:GetAttribute("row")
			for i, line in ipairs(lines) do line.highlight:SetShown(i == row) end
		end
	end
	reminder:SetShown(ns.Get("reminder") and ready and ns.On("yButton") and ns.ControllerWorks())
	local combat = header:GetAttribute("state-combat") == "yes"
	if wheels then
		reminder.text:SetText(combat and "Y: change an action" or "Menu button: menu\nHold D-pad: change an action")
	else
		reminder.text:SetText(not ns.ControllerUI() and "Menu button: menu" or ("%sY: next page, now %d"):format(combat and "" or "Menu button: menu\n", page))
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
		header:SetAttribute("state-done", closes)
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
		ns.PlaceReminder()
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
				ns.Print(ns.Get("controller") and "no controller found yet. The menu and the D-pad start working when one is connected." or "the controller is switched off. Type /access to turn it on.")
			end
			if ready and not ns.Get("seenButtons") then
				ns.Keep("seenButtons", true)
				ns.Print("ready. Press the Menu button (three lines) for the menu. The D-pad uses actions from your action bar: hold a direction to change its action. Auto Loot is on while the addon is on, so one press of X takes everything (/access has a switch for it).")
			end
		end)
	end
end)

local waited, heldBefore, rowsAge = 0, nil, 0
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
		UpdateScreen()
		ns.UpdateNative()
		local wheel = WheelState()
		if header:GetAttribute("state-wheel") ~= wheel then header:SetAttribute("state-wheel", wheel) end
		rowsAge = rowsAge + elapsed
		if rowsAge >= 1 and header:GetAttribute("menu") ~= 1 then
			rowsAge = 0
			UpdateRows()
		end
		CloseAfterPress()
		UpdatePopup(elapsed)
	end
	UpdateTriggers()
	Show(elapsed)
end)

function ns.ButtonStatus()
	ns.Print(("Buttons %s. Controller %s, controller screen %s, ability page %d, combat %s, a window has the buttons: %s."):format(
		ready and "ready" or "not ready", ns.ControllerWorks() and "on" or "off", ns.ControllerUI() and "on" or "off", CurrentPage(),
		tostring(header:GetAttribute("state-combat")), tostring(header:GetAttribute("state-window"))))
	ns.Print(("D-pad wheels: %s. The game times up: %s, right: %s, down: %s."):format(tostring(header:GetAttribute("state-wheel")),
		tostring(header:GetAttribute("native1")), tostring(header:GetAttribute("native2")), tostring(header:GetAttribute("native3"))))
	for _, key in ipairs({ "PADFORWARD", "PAD4", "PAD1", "PADDUP", "PADDLEFT" }) do
		ns.Print(key .. " does: " .. tostring(GetBindingAction(key, true)))
	end
end
