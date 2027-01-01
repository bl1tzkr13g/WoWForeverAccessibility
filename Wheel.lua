-- Wheel.lua: the four D-pad directions as action buttons, each with a wheel of its
-- own, filled from the game's main action bar: up has places 1 to 3, right 4 to 6,
-- down 7 to 9 and left 0, - and =. A direction carries one of its three actions. A
-- short press uses it. A hold opens the wheel, which stays open: the stick points,
-- and the next press puts the new action on the direction.
--
-- The game lets only secure code pick an action in combat. So the stick is read
-- and the action chosen by the snippets here, at the press; the drawing below
-- them follows the same rule but decides nothing.
local _, ns = ...

local header = ns.header
local SLOTS = 3
local LABELS = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "=" }
local PUSHED = 0.15   -- the square of how far the stick must be pushed (about 40%)

---------------------------------------------------------------------------
-- Secure part
---------------------------------------------------------------------------

-- Sets "pick" to where the stick points, 1 at the top and on clockwise. A stick
-- that was let go keeps its pick, so one hand can point and then press.
header:SetAttribute("aim", [[
	local state = GetGamePadState()
	local stick = state and state.sticks and state.sticks[1]
	if stick and stick.x and stick.y and stick.x * stick.x + stick.y * stick.y >= ]] .. PUSHED .. [[ then
		self:SetAttribute("pick", floor(math.deg(math.atan2(stick.x, stick.y)) / 120 + 0.5) % 3 + 1)
	end
	return self:GetAttribute("pick")
]])
header:SetAttribute("wheel", 0)
header:SetAttribute("pick", 0)

-- The action in a place of a wheel (args: wheel, place), found the way the game's
-- main bar does it: a form, stance or vehicle can have a bar of its own.
header:SetAttribute("action", [[
	local wheel, place = ...
	local page = GetActionBarPage()
	if HasVehicleActionBar() then
		page = GetVehicleBarIndex()
	elseif HasOverrideActionBar() then
		page = GetOverrideBarIndex()
	elseif HasTempShapeshiftActionBar() then
		page = GetTempShapeshiftBarIndex()
	elseif HasBonusActionBar() and page == 1 then
		page = GetBonusBarIndex()
	end
	return (page - 1) * 12 + (wheel - 1) * 3 + place
]])

-- Snippets have no clock, but the game can tell a tap from a hold by itself: a
-- button that stands in for Alt, Shift or Ctrl (GamePadEmulateAlt...) also does its
-- own job if it's let go within GamePadEmulateTapWindowMs. So for up, right and
-- down: Alt, Shift or Ctrl down is the button down, the click on useButton is a
-- tap, and the key up without that click was a hold.
--
-- There are only three such keys. Left is timed by the addon (ns.ShowWheel) out of
-- combat; in combat, where that isn't allowed, it is used at once, and its wheel is
-- reached from Y or from another wheel. The same goes for any direction for which
-- the game doesn't take the setting ("native" isn't yes).
--
-- "pending" is the time before a press has become a hold: the wheel is open, but
-- not drawn yet.
header:SetAttribute("pending", 0)
for i = 1, 4 do header:SetAttribute("carry" .. i, 1) end

-- A press while the wheel is open: set the action, or just close.
header:SetAttribute("settle", [[
	local pick = self:RunAttribute("aim")
	if pick ~= 0 then self:SetAttribute("carry" .. self:GetAttribute("wheel"), pick) end
	self:SetAttribute("wheel", 0)
	self:RunAttribute("update")
]])
header:SetAttribute("open", [[
	local which, pending = ...
	self:SetAttribute("pick", 0)
	self:SetAttribute("pending", pending)
	self:SetAttribute("wheel", which)
	self:RunAttribute("update")
]])
header:SetAttribute("held", [[
	local which, down = ...
	if self:GetAttribute("state-wheel") ~= "yes" then return end
	if down then
		local state, index = GetGamePadState(), self:GetAttribute("index" .. which)
		if index and state and state.buttons and state.buttons[index] == false then return end   -- the keyboard's own key
		if self:GetAttribute("menu") == 1 then return end
		self:SetAttribute("tapped", 0)
		self:SetAttribute("switched", 0)
		self:SetAttribute("down", which)
		local wheel = self:GetAttribute("wheel")
		if wheel == 0 then
			self:RunAttribute("open", which, 1)
		elseif wheel ~= which then
			self:SetAttribute("switched", 1)
			self:RunAttribute("open", which, 0)
		end
	elseif self:GetAttribute("down") == which then
		self:SetAttribute("down", 0)
		if self:GetAttribute("pending") == 1 then
			self:SetAttribute("pending", 0)
		elseif self:GetAttribute("wheel") == which and self:GetAttribute("tapped") ~= 1 and self:GetAttribute("switched") ~= 1 then
			self:RunAttribute("settle")   -- a slow press counts too
		end
		self:SetAttribute("switched", 0)
	end
]])
for which, state in ipairs({ "alt", "shift", "ctrl" }) do
	header:SetAttribute("_onstate-" .. state, ([[ self:RunAttribute("held", %d, newstate == "yes") ]]):format(which))
end

-- The D-pad ("1" to "4"), and Y ("y") and A ("a") while a wheel is open.
-- Y also opens one, for changing an action without a hold.
local useButton = CreateFrame("Button", "WoWForeverAccessibilityWheel", UIParent, "SecureActionButtonTemplate")
useButton:RegisterForClicks("AnyDown", "AnyUp")
useButton:SetAttribute("type", "action")
SecureHandlerSetFrameRef(useButton, "header", header)
SecureHandlerWrapScript(useButton, "OnClick", header, [[
	local header = self:GetFrameRef("header")
	local wheel, pending = header:GetAttribute("wheel"), header:GetAttribute("pending") == 1
	local which = tonumber(button)
	if not which then
		if not down or pending then return false end
		if wheel == 0 then
			if button == "y" then header:RunAttribute("open", 4, 0) end
		elseif button == "y" or header:RunAttribute("aim") ~= 0 then
			header:RunAttribute("settle")
		end
		return false
	end
	local native = header:GetAttribute("native" .. which) == "yes"
	if down then
		if header:GetAttribute("switched") == 1 then return false end
		header:SetAttribute("tapped", 1)
		if wheel ~= 0 and wheel ~= which then
			header:RunAttribute("open", which, 0)
			return false
		elseif wheel == which and not pending then
			header:RunAttribute("settle")
			return false
		elseif wheel == 0 and not native and header:GetAttribute("state-combat") ~= "yes" then
			header:RunAttribute("open", which, 1)
			return false
		end
	elseif native or not pending or wheel ~= which then
		return false
	end
	self:SetAttribute("useOnKeyDown", down and true or false)
	self:SetAttribute("action", header:RunAttribute("action", which, header:GetAttribute("carry" .. which)))
	header:SetAttribute("wheel", 0)
	header:RunAttribute("update")
	return "LeftButton"
]])

-- B, and the stick crossing a direction (which is how a pick is kept in combat)
local keys = CreateFrame("Button", "WoWForeverAccessibilityWheelKeys", UIParent, "SecureHandlerClickTemplate")
keys:RegisterForClicks("AnyDown", "AnyUp")
keys:SetFrameRef("header", header)
keys:SetAttribute("_onclick", [[
	local header = self:GetFrameRef("header")
	if header:GetAttribute("wheel") == 0 then return end
	if button == "stick" then
		header:RunAttribute("aim")
	elseif down and button == "close" then
		header:SetAttribute("wheel", 0)
		header:RunAttribute("update")
	end
]])

-- While shown, this keeps the stick from moving the character. The game moves on
-- the "Movement" events; letting go has to get through, or a run wouldn't stop.
local stickCatcher = CreateFrame("Frame", "WoWForeverAccessibilityStickCatcher", UIParent, "SecureHandlerBaseTemplate")
stickCatcher:SetFrameStrata("TOOLTIP")
stickCatcher:SetPropagateKeyboardInput(false)
stickCatcher:SetScript("OnGamePadStick", function(_, stick, x, y)
	if ns.WheelOpen() and stick == "Movement" and (x ~= 0 or y ~= 0) then return end
	return true
end)
stickCatcher:EnableGamePadStick(true)
stickCatcher:Hide()
header:SetFrameRef("stickCatcher", stickCatcher)

-- The same as the "action" snippet, for drawing.
local function Action(wheel, place)
	local bar = C_ActionBar
	local page = bar.GetActionBarPage()
	if bar.HasVehicleActionBar() then
		page = bar.GetVehicleBarIndex()
	elseif bar.HasOverrideActionBar() then
		page = bar.GetOverrideBarIndex()
	elseif bar.HasTempShapeshiftActionBar() then
		page = bar.GetTempShapeshiftBarIndex()
	elseif bar.HasBonusActionBar() and page == 1 then
		page = bar.GetBonusBarIndex()
	end
	return (page - 1) * 12 + (wheel - 1) * SLOTS + place
end

-- The wheel the player sees, or nil: only once the button was held long enough.
local pendingFor = 0
function ns.WheelOpen()
	local wheel = header:GetAttribute("wheel")
	if wheel == 0 or (header:GetAttribute("pending") == 1 and pendingFor < ns.Get("holdTime")) then return nil end
	return wheel
end

local KEYS = { "PADDUP", "PADDRIGHT", "PADDDOWN", "PADDLEFT" }
local NAMES = { "Up", "Right", "Down", "Left" }
local EMULATE = { "GamePadEmulateAlt", "GamePadEmulateShift", "GamePadEmulateCtrl" }

-- The game settings behind the tap or hold, for Core.lua.
function ns.AddHoldSettings(wanted)
	for i, setting in ipairs(EMULATE) do wanted[setting] = { KEYS[i] } end
	wanted.GamePadEmulateTapWindowMs = { ("%d"):format(ns.Get("holdTime") * 1000 + 0.5) }
end

function ns.UpdateNative()   -- out of combat only
	for i, setting in ipairs(EMULATE) do
		local native = ns.WantsHold() and C_CVar.GetCVar(setting) == KEYS[i] and "yes" or "no"
		if header:GetAttribute("native" .. i) ~= native then header:SetAttribute("native" .. i, native) end
	end
end

-- What the buttons carry is remembered for each character.
local function Me() return UnitName("player") .. "-" .. GetRealmName() end
function ns.SetupWheel()
	local mine = (ns.Get("dpad") or {})[Me()] or {}
	for i, key in ipairs(KEYS) do
		local index = C_GamePad.ButtonBindingToIndex(key)
		header:SetAttribute("index" .. i, index and index + 1)
		header:SetAttribute("carry" .. i, mine[i] or 1)
	end
end
local function KeepCarries()
	local all = ns.Get("dpad") or {}
	local mine = all[Me()] or {}
	for i = 1, 4 do
		local carry = header:GetAttribute("carry" .. i)
		if (mine[i] or 1) ~= carry then
			mine[i], all[Me()] = carry, mine
			for j = 1, 4 do mine[j] = mine[j] or 1 end
			ns.Keep("dpad", all)
		end
	end
end

---------------------------------------------------------------------------
-- What the player sees
---------------------------------------------------------------------------

local CIRCLE = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local RADIUS, ICON = 150, 96
local window, slots
local shownWheel, shownPick, redrawIn = nil, 0, 0

local function Disc(parent, layer, level, size, r, g, b, a)
	local disc = parent:CreateTexture(nil, layer, nil, level)
	disc:SetTexture(CIRCLE)
	disc:SetVertexColor(r, g, b, a)
	disc:SetSize(size, size)
	disc:SetPoint("CENTER")
	return disc
end

-- A round or square action icon with its cooldown and count.
local function MakeSlot(parent, size, square)
	local slot = CreateFrame("Frame", nil, parent)
	slot:SetSize(size, size)
	if not square then
		Disc(slot, "BACKGROUND", 2, size + 10, 0.55, 0.5, 0.42, 1)
		Disc(slot, "BACKGROUND", 3, size + 2, 0.05, 0.05, 0.05, 1)
	end
	slot.icon = slot:CreateTexture(nil, "ARTWORK")
	slot.icon:SetAllPoints()
	if square then
		slot.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)   -- without the picture's own border
	else
		local mask = slot:CreateMaskTexture()
		mask:SetTexture(CIRCLE, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
		mask:SetAllPoints(slot.icon)
		slot.icon:AddMaskTexture(mask)
	end
	slot.cooldown = CreateFrame("Cooldown", nil, slot, "CooldownFrameTemplate")
	slot.cooldown:SetAllPoints()
	if not square then slot.cooldown:SetSwipeTexture(CIRCLE) end
	slot.cooldown:SetSwipeColor(0, 0, 0, 0.75)
	slot.cooldown:SetDrawEdge(false)
	slot.top = CreateFrame("Frame", nil, slot)   -- above the cooldown
	slot.top:SetAllPoints()
	slot.count = slot.top:CreateFontString(nil, "OVERLAY", "NumberFontNormalLarge")
	slot.count:SetPoint("BOTTOMRIGHT", -4, 4)
	return slot
end

local function Build()
	window = CreateFrame("Frame", "WoWForeverAccessibilityWheelWindow", UIParent)
	window:SetSize(2 * RADIUS + ICON + 40, 2 * RADIUS + ICON + 40)
	window:SetPoint("CENTER")
	window:SetFrameStrata("HIGH")
	Disc(window, "BACKGROUND", 0, 2 * RADIUS + ICON + 34, 0, 0, 0, 0.45)
	window.name = window:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
	window.name:SetPoint("BOTTOM", window, "TOP", 0, 10)
	window.name:SetWidth(460)
	window.hint = window:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	window.hint:SetPoint("CENTER")
	window.hint:SetWidth(150)
	slots = {}
	for i = 1, SLOTS do
		local angle = math.rad((i - 1) * 360 / SLOTS)
		local slot = MakeSlot(window, ICON)
		slot:SetPoint("CENTER", window, "CENTER", RADIUS * math.sin(angle), RADIUS * math.cos(angle))
		slot.highlight = Disc(slot, "BACKGROUND", 1, ICON + 26, 1, 0.82, 0, 1)
		slot.label = slot.top:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
		slot.label:SetPoint("TOP", 0, 14)
		slots[i] = slot
	end
end

local function ActionName(action)
	if not C_ActionBar.HasAction(action) then return "Empty" end
	local kind, id = GetActionInfo(action)
	local name
	if kind == "spell" then
		name = C_Spell.GetSpellName(id)
	elseif kind == "item" then
		name = C_Item.GetItemNameByID(id)
	else
		name = C_ActionBar.GetActionText(action)
	end
	return name or ""
end

local function Carried(wheel) return Action(wheel, header:GetAttribute("carry" .. wheel)) end

-- Counts and cooldowns can be hidden from addons in combat. They may still be
-- handed on to be drawn, so nothing here looks at them.
local function DrawSlot(slot, action)
	local filled = C_ActionBar.HasAction(action)
	slot.icon:SetShown(filled)
	slot.count:SetShown(filled)
	slot.cooldown:SetShown(filled)
	if filled then
		slot.icon:SetTexture(C_ActionBar.GetActionTexture(action))
		slot.count:SetText(C_ActionBar.GetActionDisplayCount(action))
		pcall(slot.cooldown.SetCooldownFromDurationObject, slot.cooldown, C_ActionBar.GetActionCooldownDuration(action))
	end
end

-- The D-pad on screen: one joined cross with a square action icon on each arm. Four
-- round icons looked like A, B, X and Y. It starts on the left of the screen and can be
-- dragged with a mouse.
local pad, faded, padIn = nil, nil, 0
local ARM, EDGE, PICTURE = 48, 3, 40
local function Bar(level, width, height, shade)
	local bar = pad:CreateTexture(nil, "BACKGROUND", nil, level)
	bar:SetColorTexture(shade, shade, shade, 1)
	bar:SetSize(width, height)
	bar:SetPoint("CENTER")
end

local function BuildPad()
	pad = CreateFrame("Frame", "WoWForeverAccessibilityPad", UIParent)
	pad:SetFrameStrata("MEDIUM")
	pad:SetSize(3 * ARM + 2 * EDGE, 3 * ARM + 2 * EDGE)
	pad:SetMovable(true)
	pad:SetClampedToScreen(true)
	pad:EnableMouse(true)
	pad:RegisterForDrag("LeftButton")
	pad:SetScript("OnDragStart", pad.StartMoving)
	pad:SetScript("OnDragStop", function()
		pad:StopMovingOrSizing()
		local point, _, relative, x, y = pad:GetPoint(1)
		ns.Keep("dpadPlace", { point, relative, x, y })
	end)
	local place = ns.Get("dpadPlace") or { "LEFT", "LEFT", 40, 0 }   -- above the chat
	pad:SetPoint(place[1], UIParent, place[2], place[3], place[4])
	Bar(0, ARM + 2 * EDGE, 3 * ARM + 2 * EDGE, 0.5)
	Bar(0, 3 * ARM + 2 * EDGE, ARM + 2 * EDGE, 0.5)
	Bar(1, ARM, 3 * ARM, 0.1)
	Bar(1, 3 * ARM, ARM, 0.1)
	Bar(2, 9, 26, 0.6)
	Bar(2, 26, 9, 0.6)
	for i, at in ipairs({ { 0, ARM }, { ARM, 0 }, { 0, -ARM }, { -ARM, 0 } }) do   -- as in KEYS
		pad[i] = MakeSlot(pad, PICTURE, true)
		pad[i]:SetPoint("CENTER", at[1], at[2])
	end
end

local function DrawPad(elapsed, unit)
	local window = header:GetAttribute("state-window")
	local shown = header:GetAttribute("state-wheel") == "yes" and window ~= nil and window ~= "off"
	-- On the controller screen the game's bar shows its own D-pad abilities, which the
	-- D-pad doesn't use now, so that part of it is made see-through.
	local bars, group = unit and unit.actionBars, nil
	if shown and bars and header:GetAttribute("state-plain") ~= "yes" then
		for _, name in ipairs({ "possessBar", "stanceBar", "topBar" }) do
			local bar = bars[name]
			if not group and bar and bar.Left and bar:IsVisible() then group = bar.Left end
		end
	end
	if faded and faded ~= group then faded:SetAlpha(1) end
	faded = group
	if group then group:SetAlpha(0) end
	if not shown then
		if pad then pad:Hide() end
		return
	end
	if not pad then
		BuildPad()
		ns.PlaceReminder()
	end
	pad:Show()
	padIn = padIn - elapsed
	if padIn > 0 then return end
	padIn = 0.1
	for i = 1, 4 do DrawSlot(pad[i], Carried(i)) end
end

-- The snippet's own rule: where the stick points now, or else the kept pick.
local function Pick()
	local ok, state = pcall(C_GamePad.GetDeviceMappedState)
	local stick = ok and state and state.sticks and state.sticks[1]
	if stick and stick.x and stick.y and stick.x * stick.x + stick.y * stick.y >= PUSHED then
		local pick = math.floor(math.deg(math.atan2(stick.x, stick.y)) / 120 + 0.5) % SLOTS + 1
		if not InCombatLockdown() and header:GetAttribute("pick") ~= pick then header:SetAttribute("pick", pick) end
		return pick
	end
	return header:GetAttribute("pick")
end

function ns.ShowWheel(elapsed, unit)
	local pending = header:GetAttribute("pending") == 1
	pendingFor = pending and pendingFor + elapsed or 0
	local wheel = ns.WheelOpen()
	-- A direction the game doesn't time: held long enough.
	if wheel and pending and not InCombatLockdown() and header:GetAttribute("native" .. wheel) ~= "yes" then
		header:SetAttribute("pending", 0)
	end
	KeepCarries()
	DrawPad(elapsed, unit)
	local open = wheel ~= nil
	if not open and not (window and window:IsShown()) then return end
	if not window then
		Build()
		window:Hide()
	end
	if open ~= window:IsShown() then
		window:SetShown(open)
		ns.HoldSettings()   -- the stick's direction buttons are on only while it's open
		shownWheel = nil
	end
	if not open then return end
	if wheel ~= shownWheel then shownWheel, shownPick, redrawIn = wheel, nil, 0 end
	redrawIn = redrawIn - elapsed
	if redrawIn <= 0 then
		redrawIn = 0.2
		for i, slot in ipairs(slots) do
			slot.label:SetText(LABELS[(wheel - 1) * SLOTS + i])
			DrawSlot(slot, Action(wheel, i))
		end
	end
	local pick = Pick()
	if pick ~= shownPick then
		shownPick = pick
		for i, slot in ipairs(slots) do slot.highlight:SetShown(i == pick) end
		local direction = "D-pad " .. NAMES[wheel]:lower()
		window.name:SetText(pick == 0 and ("%s now: %s"):format(direction, ActionName(Carried(wheel)))
			or ("%s: %s"):format(direction, ActionName(Action(wheel, pick))))
		window.hint:SetText(pick == 0 and "Point with\nthe stick\n\nB: close" or ("%s or A:\nset it\n\nB: cancel"):format(NAMES[wheel]))
	end
end
