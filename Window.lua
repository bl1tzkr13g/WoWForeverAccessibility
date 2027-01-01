-- The settings window. Big buttons, and it works from the D-pad alone: up and
-- down pick a row, left and right change it, A presses, B closes. It is a window
-- of its own because an addon page inside the game's Options can break the
-- controller's targeting on this client.
local _, ns = ...

local ROW_HEIGHT, WIDTH = 32, 520
local window, rows, selected
local held, heldFor   -- the D-pad direction held down, and for how long until it repeats

local sure = false   -- "Turn the whole addon off" was pressed once

local function Number(value, unit) return ("%g %s"):format(value, unit) end

local ROWS = {
	{ press = function()
			if ns.Get("controller") and sure ~= "controller" then   -- it also stops the controller in this window
				sure = "controller"
				ns.RefreshWindow()
				return
			end
			sure = false
			ns.Set("controller", not ns.Get("controller"))
			ns.RefreshWindow()
		end,
		text = function()
			if not ns.Get("controller") then return "Controller: Off" end
			return sure == "controller" and "Press again to turn the controller off" or "Controller: On"
		end },
	{ press = function() ns.SwitchControllerScreen() end,
		text = function() return ns.ControllerUI() and "Controller screen: On" or "Controller screen: Off" end },
	{ key = "enabled", label = "Lock camera behind me" },
	{ key = "distance", label = "Distance", show = function(v) return Number(v, "yards") end },
	{ key = "pitch", label = "Pitch (changes as you walk)", show = function(v) return Number(v, "degrees") end },
	{ key = "shoulder", label = "Shoulder offset", show = function(v)
		if v == 0 then return "Centered" end
		return Number(math.abs(v), v > 0 and "right" or "left")
	end },
	{ key = "stickTurns", label = "Left stick turns me" },
	{ key = "turnSpeed", label = "Turning speed", show = function(v) return ("%.1f"):format(v) end },
	{ key = "reticle", label = "Mark who I'm facing" },
	{ key = "reticleSize", label = "Marker size", show = function(v) return ("%d"):format(v) end },
	{ key = "yButton", label = "Menu, Y, D-pad, A and B" },
	{ key = "wheel", label = "D-pad action wheels" },
	{ key = "holdTime", label = "Hold time to open a wheel", show = function(v) return ("%.1f seconds"):format(v) end },
	{ key = "triggers", label = "Show LT and RT buttons" },
	{ key = "reminder", label = "Show what the buttons do" },
	{ key = "autoLoot", label = "Auto Loot" },
	{ press = function()
			if ns.Get("on") and sure ~= "addon" then   -- one stray press mustn't strand the player
				sure = "addon"
				ns.RefreshWindow()
				return
			end
			sure = false
			ns.SetOn(not ns.Get("on"))
		end,
		text = function()
			if not ns.Get("on") then return "Turn the addon on" end
			return sure == "addon" and "Press again to turn everything off" or "Turn the whole addon off"
		end },
	{ label = "Reset to defaults", press = function() ns.Reset() end },
	{ label = "Close", press = function() window:Hide() end },
}

local function Change(row, direction)
	local key = row.data.key
	if not key then return end
	local limit = ns.LIMITS[key]
	if limit then
		ns.Set(key, ns.Get(key) + direction * limit[3])
	else
		ns.Set(key, not ns.Get(key))
	end
end

local function Press(row)
	if row.data.press then row.data.press() elseif not ns.LIMITS[row.data.key] then Change(row, 1) end
end

local function Select(index)
	local before = selected
	selected = (index - 1) % #rows + 1
	if sure and selected ~= before then
		sure = false
		ns.RefreshWindow()
	end
	for i, row in ipairs(rows) do row.highlight:SetShown(i == selected) end
end

function ns.RefreshWindow()
	if not window then return end
	for _, row in ipairs(rows) do
		local data = row.data
		if data.key then
			local value = ns.Get(data.key)
			row.value:SetText(data.show and data.show(value) or (value and "|cff33ff33On|r" or "|cffff5555Off|r"))
		elseif data.text then
			row.button:SetText(data.text())
		end
	end
end

local function MakeButton(row, text, x, width, onClick)
	local button = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
	button:SetSize(width, 30)
	button:SetPoint("LEFT", x, 0)
	button:SetText(text)
	button:SetScript("OnClick", onClick)
	return button
end

local function MakeRow(index, data)
	local row = CreateFrame("Frame", nil, window)
	row.data = data
	row:SetSize(WIDTH - 32, ROW_HEIGHT - 4)
	row:SetPoint("TOPLEFT", 16, -52 - (index - 1) * ROW_HEIGHT)
	row.highlight = row:CreateTexture(nil, "BACKGROUND")
	row.highlight:SetAllPoints()
	row.highlight:SetColorTexture(1, 0.82, 0, 0.25)
	local function select() Select(index) end
	if data.press then
		row.button = MakeButton(row, data.label or data.text(), 8, WIDTH - 48, function() select() data.press() end)
		return row
	end
	local label = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
	label:SetPoint("LEFT", 10, 0)
	label:SetText(data.label)
	row.value = row:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
	row.value:SetPoint("CENTER", row, "RIGHT", -104, 0)
	MakeButton(row, "-", WIDTH - 32 - 208, 44, function() select() Change(row, -1) end)
	MakeButton(row, "+", WIDTH - 32 - 48, 44, function() select() Change(row, 1) end)
	return row
end

local function Propagate(on)
	if not InCombatLockdown() then window:SetPropagateKeyboardInput(on) end
end

local PAD = {
	PADDUP = function() Select(selected - 1) end,
	PADDDOWN = function() Select(selected + 1) end,
	PADDLEFT = function() Change(rows[selected], -1) end,
	PADDRIGHT = function() Change(rows[selected], 1) end,
	PAD1 = function() Press(rows[selected]) end,
	PAD2 = function() window:Hide() end,
}

local function Build()
	window = CreateFrame("Frame", "WoWForeverAccessibilitySettings", UIParent, "BackdropTemplate")
	window:Hide()
	window:SetSize(WIDTH, 52 + #ROWS * ROW_HEIGHT + 40)
	window:SetPoint("CENTER")
	window:SetFrameStrata("DIALOG")
	window:SetClampedToScreen(true)
	window:EnableMouse(true)
	window:SetMovable(true)
	window:RegisterForDrag("LeftButton")
	window:SetScript("OnDragStart", window.StartMoving)
	window:SetScript("OnDragStop", window.StopMovingOrSizing)
	window:SetBackdrop({
		bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
		edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
		tile = true, tileSize = 32, edgeSize = 32,
		insets = { left = 11, right = 12, top = 12, bottom = 11 },
	})
	local title = window:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
	title:SetPoint("TOP", 0, -20)
	title:SetText("Accessibility settings")
	local hint = window:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	hint:SetPoint("BOTTOM", 0, 20)
	hint:SetText("D-pad: choose and change     A: press     B: close     /access opens this")

	rows = {}
	for i, data in ipairs(ROWS) do rows[i] = MakeRow(i, data) end
	Select(1)
	tinsert(UISpecialFrames, "WoWForeverAccessibilitySettings")   -- Escape closes it

	window:EnableGamePadButton(true)
	window:SetScript("OnGamePadButtonDown", function(_, key)
		local action = PAD[key]
		Propagate(action == nil)   -- other buttons go on to the game
		if not action then return end
		if key == "PADDLEFT" or key == "PADDRIGHT" then held, heldFor = key, -0.4 end
		action()
	end)
	window:SetScript("OnGamePadButtonUp", function(_, key)
		if key == held then held = nil end
	end)
	window:SetScript("OnUpdate", function(_, elapsed)
		if not held or not ns.LIMITS[rows[selected].data.key or ""] then return end
		heldFor = heldFor + elapsed
		if heldFor >= 0.1 then
			heldFor = 0
			PAD[held]()
		end
	end)
	window:SetScript("OnHide", function() held, sure = nil, false end)
	-- In combat the game won't let a window hand buttons back, so it closes first.
	window:RegisterEvent("PLAYER_REGEN_DISABLED")
	window:SetScript("OnEvent", function() window:Hide() end)
end

-- True if it opened.
function ns.ShowWindow()
	if InCombatLockdown() then
		ns.Print("the settings open once you're out of combat.")
		return false
	end
	if not window then Build() end
	ns.RefreshWindow()
	Propagate(true)
	window:Show()
	return true
end

function ns.ToggleWindow()
	if window and window:IsShown() then window:Hide() else ns.ShowWindow() end
end
