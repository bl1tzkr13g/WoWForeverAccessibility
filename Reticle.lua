-- The reticle: marks whoever the character is facing, and says which button
-- talks to them. No aiming: the game itself picks the nearest thing in front of
-- the character (its "soft interact" target), and this makes that pick visible.
--
-- An addon can't press the interact button for the player, so talking stays on
-- the game's own button. Selecting without talking is WoWForeverAccessibilitySelect, below.
local _, ns = ...

local UNIT = "softinteract"
local GOLD, GREY = { 1, 0.82, 0 }, { 0.65, 0.65, 0.65 }

-- What a game function answers, or nil if it fails or the answer is hidden from addons.
local function Ask(func, ...)
	if not func then return nil end
	local ok, value = pcall(func, ...)
	if not ok or (issecretvalue and issecretvalue(value)) then return nil end
	return value
end

---------------------------------------------------------------------------
-- Selecting: a secure button, because only those may change the target
---------------------------------------------------------------------------

local selectButton = CreateFrame("Button", "WoWForeverAccessibilitySelect", UIParent, "SecureActionButtonTemplate")
selectButton:SetAttribute("type", "target")
selectButton:SetAttribute("unit", UNIT)
selectButton:SetAttribute("useOnKeyDown", false)   -- so "/click WoWForeverAccessibilitySelect" works too
selectButton:RegisterForClicks("AnyUp")
_G["BINDING_NAME_CLICK WoWForeverAccessibilitySelect:LeftButton"] = "Accessibility: select who I'm facing"

---------------------------------------------------------------------------
-- The marker: four corners around the head of whoever is picked
---------------------------------------------------------------------------

local marker = CreateFrame("Frame", "WoWForeverAccessibilityReticle", UIParent)
marker:Hide()
marker:SetFrameStrata("HIGH")

local bars = {}
local function Bar(corner, wide, outline)
	local bar = marker:CreateTexture(nil, outline and "BACKGROUND" or "ARTWORK")
	bar.corner, bar.wide, bar.outline = corner, wide, outline
	bars[#bars + 1] = bar
end
for _, corner in ipairs({ "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT" }) do
	for _, wide in ipairs({ true, false }) do
		Bar(corner, wide, true)
		Bar(corner, wide, false)
	end
end

local drawnSize, drawnColor
local function DrawMarker(size, color)
	if drawnSize == size and drawnColor == color then return end
	drawnSize, drawnColor = size, color
	marker:SetSize(size, size)
	local length, thick = size * 0.32, math.max(4, size * 0.07)
	for _, bar in ipairs(bars) do
		local edge = bar.outline and 2 or 0   -- a dark edge, to show on bright ground
		local x = bar.corner:find("LEFT") and -edge or edge
		local y = bar.corner:find("TOP") and edge or -edge
		bar:ClearAllPoints()
		bar:SetPoint(bar.corner, x, y)
		bar:SetSize((bar.wide and length or thick) + 2 * edge, (bar.wide and thick or length) + 2 * edge)
		if bar.outline then bar:SetColorTexture(0, 0, 0, 0.8) else bar:SetColorTexture(color[1], color[2], color[3], 1) end
	end
end

local function FindNamePlate()
	local plate = Ask(C_NamePlate.GetNamePlateForUnit, UNIT)
	if plate then return plate end
	for _, other in ipairs(Ask(C_NamePlate.GetNamePlates) or {}) do
		local unit = other.GetUnit and Ask(other.GetUnit, other)
		if unit and Ask(UnitIsUnit, unit, UNIT) then return other end
	end
end

---------------------------------------------------------------------------
-- The prompt, near the middle of the screen
---------------------------------------------------------------------------

local prompt = CreateFrame("Frame", "WoWForeverAccessibilityPrompt", UIParent)
prompt:Hide()
prompt:SetSize(600, 70)
prompt:SetPoint("CENTER", 0, -150)
prompt.name = prompt:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
prompt.name:SetPoint("TOP")
prompt.hint = prompt:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
prompt.hint:SetPoint("TOP", prompt.name, "BOTTOM", 0, -6)

-- For what has no nameplate, such as a quest board: the game's icon for it (a
-- hand, a gear, a "?"), in the same brackets, beside its name.
prompt.icon = prompt:CreateTexture(nil, "ARTWORK")
prompt.icon:SetSize(48, 48)
prompt.icon:SetPoint("RIGHT", prompt.name, "LEFT", -28, -14)
prompt.icon:Hide()

local marked
local function PutMarker(plate, onPrompt)   -- under a nameplate, or around the icon on the prompt
	local place = plate or (onPrompt and prompt)
	if place == marked then return end
	marked = place
	marker:Hide()
	marker:ClearAllPoints()
	marker:SetParent(place or UIParent)   -- goes away with it
	if not place then return end
	marker:SetIgnoreParentScale(plate ~= nil)
	marker:SetIgnoreParentAlpha(true)
	if plate then marker:SetPoint("TOP", plate, "BOTTOM", 0, 0) else marker:SetPoint("CENTER", prompt.icon) end
	marker:Show()
end

---------------------------------------------------------------------------
-- What the prompt says: the name, and the button to press
---------------------------------------------------------------------------

local function Hint(near)
	local key = ns.InteractKey()
	if not key then return "Set a button for Interact With Target in the game's Options" end
	local button = GetBindingText(key)
	if not near then return "Walk closer" end
	local verb = "talk"
	if Ask(UnitHasLootInteraction, UNIT) then verb = "loot"
	elseif Ask(UnitIsGameObject, UNIT) then verb = "use" end
	return ("Press %s to %s"):format(button, verb)
end

-- Not on top of a conversation or a shop.
local function Busy()
	for _, name in ipairs({ "GossipFrame", "QuestFrame", "MerchantFrame" }) do
		local frame = _G[name]
		if frame and frame:IsShown() then return true end
	end
	return false
end

local function Update()
	local found = ns.On("reticle") and not Busy() and (Ask(UnitExists, UNIT) or Ask(UnitIsGameObject, UNIT))
	if not found then
		PutMarker(nil)
		prompt:Hide()
		return
	end
	local near = Ask(UnitIsInInteractRange, UNIT)
	local plate = FindNamePlate()
	local icon = not plate and Ask(SetUnitCursorTexture, prompt.icon, UNIT, nil, true, true) or false
	prompt.icon:SetShown(icon)
	DrawMarker(plate and ns.Get("reticleSize") or 72, near and GOLD or GREY)
	PutMarker(plate, icon)
	-- The name may be hidden from addons. It can still be shown, just not read.
	local ok, name = pcall(UnitName, UNIT)
	prompt.name:SetText(ok and name or "")
	prompt.hint:SetText(Hint(near))
	prompt:Show()
end

local timer, wait = CreateFrame("Frame"), 0
timer:SetScript("OnUpdate", function(_, elapsed)
	wait = wait + elapsed
	if wait < 0.1 then return end
	wait = 0
	Update()
end)
