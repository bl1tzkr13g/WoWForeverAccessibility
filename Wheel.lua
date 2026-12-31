-- Wheel.lua: two action wheels, filled from the game's main action bar: Y has
-- places 1 to 6 and a second button has 7 to =. The stick points at an action. They
-- work in one of two styles, in and out of combat:
--   press: the button opens its wheel, the same button or A uses the action.
--   hold:  the button carries one action. A short press uses that one; a hold opens
--          the wheel, which stays open, and the next press puts the new action on
--          the button.
--
-- The game lets only secure code pick an action in combat. So the stick is read
-- and the action chosen by the snippets here, at the press; the drawing below
-- them follows the same rule but decides nothing.
local _, ns = ...

local header = ns.header
local SLOTS = 6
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
		self:SetAttribute("pick", floor(math.deg(math.atan2(stick.x, stick.y)) / 60 + 0.5) % 6 + 1)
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
	return (page - 1) * 12 + (wheel - 1) * 6 + place
]])

-- Hold style. Snippets have no clock, but the game can tell a tap from a hold by
-- itself: a button that stands in for Alt or Shift (GamePadEmulateAlt/Shift) also
-- does its own job if it's let go within GamePadEmulateTapWindowMs. So Alt down is
-- Y down, the click on useButton is a tap, and Alt up without that click was a
-- hold. Shift is the same for the second button. "pending" is the time in between:
-- the wheel is open, but not drawn yet.
header:SetAttribute("pending", 0)
header:SetAttribute("carry1", 1)
header:SetAttribute("carry2", 1)

-- A press while the wheel is open.
header:SetAttribute("settle", [[
	local wheel, pick = self:GetAttribute("wheel"), self:RunAttribute("aim")
	self:SetAttribute("wheel", 0)
	if pick ~= 0 then
		self:SetAttribute("carry" .. wheel, pick)
	elseif wheel == 1 and self:GetAttribute("state-combat") ~= "yes" then
		self:SetAttribute("row", 1)
		self:SetAttribute("menu", 1)
	end
	self:RunAttribute("update")
]])
header:SetAttribute("held", [[
	local which, down = ...
	if self:GetAttribute("state-style") ~= "hold" then return end
	if down then
		local state, index = GetGamePadState(), self:GetAttribute("index" .. which)
		if index and state and state.buttons and state.buttons[index] == false then return end   -- the keyboard's Alt or Shift
		self:SetAttribute("tapped", 0)
		self:SetAttribute("down", which)
		if self:GetAttribute("wheel") ~= which and self:GetAttribute("menu") ~= 1 then
			self:SetAttribute("pick", 0)
			self:SetAttribute("pending", 1)
			self:SetAttribute("wheel", which)
			self:RunAttribute("update")
		end
	elseif self:GetAttribute("down") == which then
		self:SetAttribute("down", 0)
		if self:GetAttribute("pending") == 1 then
			self:SetAttribute("pending", 0)
		elseif self:GetAttribute("wheel") == which and self:GetAttribute("tapped") ~= 1 then
			self:RunAttribute("settle")   -- a slow press counts too
		end
	end
]])
header:SetAttribute("_onstate-alt", [[ self:RunAttribute("held", 1, newstate == "yes") ]])
header:SetAttribute("_onstate-shift", [[
	if self:GetAttribute("state-second") ~= "none" then self:RunAttribute("held", 2, newstate == "yes") end
]])
for _, state in ipairs({ "style", "second" }) do
	header:SetAttribute("_onstate-" .. state, [[
		self:SetAttribute("wheel", 0)
		self:RunAttribute("update")
	]])
end

-- Y ("first"), the second button ("second") and A
local useButton = CreateFrame("Button", "WoWForeverAccessibilityWheel", UIParent, "SecureActionButtonTemplate")
useButton:RegisterForClicks("AnyDown")
useButton:SetAttribute("useOnKeyDown", true)
useButton:SetAttribute("type", "action")
SecureHandlerSetFrameRef(useButton, "header", header)
SecureHandlerWrapScript(useButton, "OnClick", header, [[
	local header = self:GetFrameRef("header")
	local wheel = header:GetAttribute("wheel")
	local which = button == "first" and 1 or button == "second" and 2 or 0
	if header:GetAttribute("state-style") == "hold" then
		local pending = header:GetAttribute("pending") == 1
		if which == 0 then
			if wheel ~= 0 and not pending and header:RunAttribute("aim") ~= 0 then header:RunAttribute("settle") end
			return false
		end
		header:SetAttribute("tapped", 1)
		if wheel == which and not pending then
			header:RunAttribute("settle")
			return false
		end
		self:SetAttribute("action", header:RunAttribute("action", which, header:GetAttribute("carry" .. which)))
		header:SetAttribute("wheel", 0)
		header:RunAttribute("update")
		return "LeftButton"
	end
	if which ~= 0 and wheel ~= which then   -- also straight from one wheel to the other
		header:SetAttribute("pick", 0)
		header:SetAttribute("wheel", which)
		header:RunAttribute("update")
		return false
	end
	if wheel == 0 then return false end
	local pick = header:RunAttribute("aim")
	if pick == 0 then
		if which ~= 0 then
			header:SetAttribute("wheel", 0)
			if which == 1 and header:GetAttribute("state-combat") ~= "yes" then
				header:SetAttribute("row", 1)
				header:SetAttribute("menu", 1)
			end
			header:RunAttribute("update")
		end
		return false
	end
	self:SetAttribute("action", header:RunAttribute("action", wheel, pick))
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
	elseif down then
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

-- The wheel the player sees, or nil: in the hold style, only once the button was
-- held long enough.
local pendingFor = 0
function ns.WheelOpen()
	local wheel = header:GetAttribute("wheel")
	if wheel == 0 or (header:GetAttribute("pending") == 1 and pendingFor < ns.Get("holdTime")) then return nil end
	return wheel
end

-- What can open the second wheel. The default is the button that costs least: with
-- both wheels, a D-pad direction is only an extra ability slot.
local SECOND = {
	[0] = { "none", "None" },
	{ "PADDRIGHT", "D-pad right" }, { "PADDDOWN", "D-pad down" }, { "PADDLEFT", "D-pad left" }, { "PADDUP", "D-pad up" },
	{ "PADLSHOULDER", "LB" }, { "PADRSHOULDER", "RB" },
}
function ns.SecondKey() return SECOND[ns.Get("secondButton")][1] end
function ns.SecondName(value) return SECOND[value or ns.Get("secondButton")][2] end

local function SetIndex(which, key)
	local index = key ~= "none" and C_GamePad.ButtonBindingToIndex(key)
	index = index and index + 1 or nil
	if header:GetAttribute("index" .. which) ~= index then header:SetAttribute("index" .. which, index) end
end
function ns.UpdateSecond()   -- out of combat only
	SetIndex(2, ns.SecondKey())
	if header:GetAttribute("state-second") ~= ns.SecondKey() then header:SetAttribute("state-second", ns.SecondKey()) end
end

-- What the buttons carry is remembered for each character.
local function Me() return UnitName("player") .. "-" .. GetRealmName() end
function ns.SetupWheel()
	SetIndex(1, "PAD4")
	ns.UpdateSecond()
	local mine = (ns.Get("carries") or {})[Me()] or { 1, 1 }
	header:SetAttribute("carry1", mine[1])
	header:SetAttribute("carry2", mine[2])
end
local function KeepCarries()
	local one, two = header:GetAttribute("carry1"), header:GetAttribute("carry2")
	local all = ns.Get("carries") or {}
	local mine = all[Me()] or { 1, 1 }
	if mine[1] == one and mine[2] == two then return end
	all[Me()] = { one, two }
	ns.Keep("carries", all)
end

---------------------------------------------------------------------------
-- What the player sees
---------------------------------------------------------------------------

local CIRCLE = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local RADIUS, ICON = 165, 76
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

local function Build()
	window = CreateFrame("Frame", "WoWForeverAccessibilityWheelWindow", UIParent)
	window:SetSize(2 * RADIUS + ICON + 40, 2 * RADIUS + ICON + 40)
	window:SetPoint("CENTER")
	window:SetFrameStrata("HIGH")
	Disc(window, "BACKGROUND", 0, 2 * RADIUS + ICON + 34, 0, 0, 0, 0.45)
	window.name = window:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
	window.name:SetPoint("CENTER", 0, 26)
	window.name:SetWidth(2 * RADIUS - ICON - 40)
	window.hint = window:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	window.hint:SetPoint("CENTER", 0, -34)
	window.hint:SetWidth(2 * RADIUS - ICON - 40)
	slots = {}
	for i = 1, SLOTS do
		local slot = CreateFrame("Frame", nil, window)
		local angle = math.rad((i - 1) * 360 / SLOTS)
		slot:SetSize(ICON, ICON)
		slot:SetPoint("CENTER", window, "CENTER", RADIUS * math.sin(angle), RADIUS * math.cos(angle))
		slot.highlight = Disc(slot, "BACKGROUND", 1, ICON + 26, 1, 0.82, 0, 1)
		Disc(slot, "BACKGROUND", 2, ICON + 10, 0.55, 0.5, 0.42, 1)
		Disc(slot, "BACKGROUND", 3, ICON + 2, 0.05, 0.05, 0.05, 1)
		slot.icon = slot:CreateTexture(nil, "ARTWORK")
		slot.icon:SetAllPoints()
		local mask = slot:CreateMaskTexture()
		mask:SetTexture(CIRCLE, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
		mask:SetAllPoints(slot.icon)
		slot.icon:AddMaskTexture(mask)
		slot.cooldown = CreateFrame("Cooldown", nil, slot, "CooldownFrameTemplate")
		slot.cooldown:SetAllPoints()
		slot.cooldown:SetSwipeTexture(CIRCLE)
		slot.cooldown:SetSwipeColor(0, 0, 0, 0.75)
		slot.cooldown:SetDrawEdge(false)
		slot.top = CreateFrame("Frame", nil, slot)   -- above the cooldown
		slot.top:SetAllPoints()
		slot.count = slot.top:CreateFontString(nil, "OVERLAY", "NumberFontNormalLarge")
		slot.count:SetPoint("BOTTOMRIGHT", -4, 4)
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

-- For the text on screen: what a button does now, with its icon.
function ns.ButtonText(wheel)
	local name = wheel == 1 and "Y" or ns.SecondName()
	if header:GetAttribute("state-style") ~= "hold" then
		return ("%s: wheel %s"):format(name, wheel == 1 and "1 to 6" or "7 to =")
	end
	local action = Carried(wheel)
	local icon = C_ActionBar.HasAction(action) and ("|T%s:28|t "):format(C_ActionBar.GetActionTexture(action)) or ""
	return ("%s: %s%s"):format(name, icon, ActionName(action))
end

-- Counts and cooldowns can be hidden from addons in combat. They may still be
-- handed on to be drawn, so nothing here looks at them.
local function DrawSlots(wheel)
	for i, slot in ipairs(slots) do
		local action = Action(wheel, i)
		slot.label:SetText(LABELS[(wheel - 1) * SLOTS + i])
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
end

-- The snippet's own rule: where the stick points now, or else the kept pick.
local function Pick()
	local ok, state = pcall(C_GamePad.GetDeviceMappedState)
	local stick = ok and state and state.sticks and state.sticks[1]
	if stick and stick.x and stick.y and stick.x * stick.x + stick.y * stick.y >= PUSHED then
		local pick = math.floor(math.deg(math.atan2(stick.x, stick.y)) / 60 + 0.5) % SLOTS + 1
		if not InCombatLockdown() and header:GetAttribute("pick") ~= pick then header:SetAttribute("pick", pick) end
		return pick
	end
	return header:GetAttribute("pick")
end

function ns.ShowWheel(elapsed, page)
	pendingFor = header:GetAttribute("pending") == 1 and pendingFor + elapsed or 0
	KeepCarries()
	local holdStyle = header:GetAttribute("state-style") == "hold"
	local wheel = ns.WheelOpen()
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
		DrawSlots(wheel)
	end
	local pick, button = Pick(), wheel == 1 and "Y" or ns.SecondName()
	if pick ~= shownPick then
		shownPick = pick
		for i, slot in ipairs(slots) do
			slot.highlight:SetShown(i == pick)
		end
		local idle = holdStyle and ("On %s now:\n%s"):format(button, ActionName(Carried(wheel))) or "Point with the stick"
		window.name:SetText(pick == 0 and idle or ActionName(Action(wheel, pick)))
	end
	local press = button .. " or A: use"
	if holdStyle then press = ("%s or A: put it on %s"):format(button, button) end
	if pick == 0 then
		local menu = wheel == 1 and header:GetAttribute("state-combat") ~= "yes"
		press = button .. (menu and ": menu" or ": close")
	end
	window.hint:SetText(("%s\nB: close\nX: D-pad page %d"):format(press, page))
end
