-- Wheel.lua: the action wheel: Y opens it and the stick points at one of 8
-- actions. It works in one of two styles, in and out of combat:
--   press: Y opens it, Y or A uses the action.
--   hold:  Y carries one action. A short press uses that one; a hold opens the
--          wheel, which stays open, and the next press puts the new action on Y.
--
-- The 8 actions are pages 2 and 3 of the game's own D-pad action bar, so they are
-- filled the game's own way: page 2 goes up, right, down and left, and page 3 on
-- the diagonals between them.
--
-- The game lets only secure code pick an action in combat. So the stick is read
-- and the action chosen by the snippets here, at the press; the drawing below
-- them follows the same rule but decides nothing.
local _, ns = ...

local header = ns.header
local SLOTS = 8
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
		self:SetAttribute("pick", floor(math.deg(math.atan2(stick.x, stick.y)) / 45 + 0.5) % 8 + 1)
	end
	return self:GetAttribute("pick")
]])
header:SetAttribute("wheel", 0)
header:SetAttribute("pick", 0)

-- Hold style. Snippets have no clock, but the game can tell a tap from a hold by
-- itself: a button that stands in for Alt (GamePadEmulateAlt) also does its own
-- job if it's let go within GamePadEmulateTapWindowMs. So Alt down is Y down, the
-- click on useButton is a tap, and Alt up without that click was a hold. "pending"
-- is the time in between: the wheel is open, but not drawn yet.
header:SetAttribute("pending", 0)
header:SetAttribute("carry", 1)

-- A press while the wheel is open.
header:SetAttribute("settle", [[
	local pick = self:RunAttribute("aim")
	self:SetAttribute("wheel", 0)
	if pick ~= 0 then
		self:SetAttribute("carry", pick)
	elseif self:GetAttribute("state-combat") ~= "yes" then
		self:SetAttribute("row", 1)
		self:SetAttribute("menu", 1)
	end
	self:RunAttribute("update")
]])
header:SetAttribute("_onstate-hold", [[
	if self:GetAttribute("state-style") ~= "hold" then return end
	if newstate == "yes" then
		local state, y = GetGamePadState(), self:GetAttribute("yIndex")
		if y and state and state.buttons and state.buttons[y] == false then return end   -- the keyboard's Alt
		self:SetAttribute("tapped", 0)
		self:SetAttribute("down", 1)
		if self:GetAttribute("wheel") ~= 1 and self:GetAttribute("menu") ~= 1 then
			self:SetAttribute("pick", 0)
			self:SetAttribute("pending", 1)
			self:SetAttribute("wheel", 1)
			self:RunAttribute("update")
		end
	elseif self:GetAttribute("down") == 1 then
		self:SetAttribute("down", 0)
		if self:GetAttribute("pending") == 1 then
			self:SetAttribute("pending", 0)
		elseif self:GetAttribute("wheel") == 1 and self:GetAttribute("tapped") ~= 1 then
			self:RunAttribute("settle")   -- a slow press counts too
		end
	end
]])
header:SetAttribute("_onstate-style", [[
	self:SetAttribute("wheel", 0)
	self:RunAttribute("update")
]])

-- Y and A
local useButton = CreateFrame("Button", "WoWForeverAccessibilityWheel", UIParent, "SecureActionButtonTemplate")
useButton:RegisterForClicks("AnyDown")
useButton:SetAttribute("useOnKeyDown", true)
useButton:SetAttribute("type", "action")
SecureHandlerSetFrameRef(useButton, "header", header)
SecureHandlerWrapScript(useButton, "OnClick", header, [[
	local header = self:GetFrameRef("header")
	if header:GetAttribute("state-style") == "hold" then
		local pending = header:GetAttribute("pending") == 1
		if button == "a" then
			if header:GetAttribute("wheel") == 1 and not pending and header:RunAttribute("aim") ~= 0 then
				header:RunAttribute("settle")
			end
			return false
		end
		header:SetAttribute("tapped", 1)
		if header:GetAttribute("wheel") == 1 and not pending then
			header:RunAttribute("settle")
			return false
		end
		self:SetAttribute("action", header:GetAttribute("slot" .. header:GetAttribute("carry")))
		header:SetAttribute("wheel", 0)
		header:RunAttribute("update")
		return "LeftButton"
	end
	if header:GetAttribute("wheel") ~= 1 then
		if button == "y" then
			header:SetAttribute("pick", 0)
			header:SetAttribute("wheel", 1)
			header:RunAttribute("update")
		end
		return false
	end
	local pick = header:RunAttribute("aim")
	if pick == 0 then
		if button == "y" then
			header:SetAttribute("wheel", 0)
			if header:GetAttribute("state-combat") ~= "yes" then
				header:SetAttribute("row", 1)
				header:SetAttribute("menu", 1)
			end
			header:RunAttribute("update")
		end
		return false
	end
	self:SetAttribute("action", header:GetAttribute("slot" .. pick))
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
	if header:GetAttribute("wheel") ~= 1 then return end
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

-- The storage slots of pages 2 and 3 of the D-pad bar. The game numbers a page's
-- D-pad left, up, right, down.
local storage = {}
function ns.SetupWheel()
	local util = GamepadActionBarBindingUtil
	for i = 1, SLOTS do
		local page = i % 2 == 1 and 2 or 3
		local direction = math.floor((i - 1) / 2)   -- up, right, down, left
		storage[i] = util.GetGamepadStorageSlotIndexFromPageAndPageUnitSlotID(page, (direction + 1) % 4 + 1)
		header:SetAttribute("slot" .. i, storage[i])
	end
end

-- Open as the player sees it: in the hold style, only once Y was held long enough.
local pendingFor = 0
function ns.WheelOpen()
	if header:GetAttribute("wheel") ~= 1 then return false end
	return header:GetAttribute("pending") ~= 1 or pendingFor >= ns.Get("holdTime")
end

-- What Y carries is remembered for each character.
local function Me() return UnitName("player") .. "-" .. GetRealmName() end
function ns.LoadCarry()
	local index = C_GamePad.ButtonBindingToIndex("PAD4")
	header:SetAttribute("yIndex", index and index + 1)
	header:SetAttribute("carry", (ns.Get("carry") or {})[Me()] or 1)
end
local function KeepCarry()
	local all, carry = ns.Get("carry") or {}, header:GetAttribute("carry")
	if (all[Me()] or 1) == carry then return end
	all[Me()] = carry
	ns.Keep("carry", all)
end

---------------------------------------------------------------------------
-- What the player sees
---------------------------------------------------------------------------

local CIRCLE = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local RADIUS, ICON = 165, 76
local window, slots
local shownPick, redrawIn = 0, 0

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
		local angle = math.rad((i - 1) * 45)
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

function ns.CarriedAction()
	local action = storage[header:GetAttribute("carry")]
	return ActionName(action), C_ActionBar.HasAction(action) and C_ActionBar.GetActionTexture(action) or nil
end

-- Counts and cooldowns can be hidden from addons in combat. They may still be
-- handed on to be drawn, so nothing here looks at them.
local function DrawSlots()
	for i, slot in ipairs(slots) do
		local action = storage[i]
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
		local pick = math.floor(math.deg(math.atan2(stick.x, stick.y)) / 45 + 0.5) % 8 + 1
		if not InCombatLockdown() and header:GetAttribute("pick") ~= pick then header:SetAttribute("pick", pick) end
		return pick
	end
	return header:GetAttribute("pick")
end

function ns.ShowWheel(elapsed, page)
	pendingFor = header:GetAttribute("pending") == 1 and pendingFor + elapsed or 0
	KeepCarry()
	local holdStyle = header:GetAttribute("state-style") == "hold"
	local open = ns.WheelOpen()
	if not open and not (window and window:IsShown()) then return end
	if not window then
		Build()
		window:Hide()
	end
	if open ~= window:IsShown() then
		window:SetShown(open)
		ns.HoldSettings()   -- the stick's direction buttons are on only while it's open
		shownPick, redrawIn = nil, 0
		if not open then return end
	end
	redrawIn = redrawIn - elapsed
	if redrawIn <= 0 then
		redrawIn = 0.2
		DrawSlots()
	end
	local pick = Pick()
	if pick ~= shownPick then
		shownPick = pick
		for i, slot in ipairs(slots) do
			slot.highlight:SetShown(i == pick)
		end
		local idle = holdStyle and "On Y now:\n" .. ns.CarriedAction() or "Point with the stick"
		window.name:SetText(pick == 0 and idle or ActionName(storage[pick]))
	end
	local y = holdStyle and "Y or A: put it on Y" or "Y or A: use"
	if pick == 0 then y = header:GetAttribute("state-combat") == "yes" and "Y: close" or "Y: menu" end
	window.hint:SetText(("%s\nB: close\nX: D-pad page %d"):format(y, page))
end
