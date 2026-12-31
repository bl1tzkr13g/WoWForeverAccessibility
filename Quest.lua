-- Quest.lua: A accepts, continues or completes and B declines as soon as a quest
-- window opens, and A turns on controller mode when it's off.
--
-- In controller mode the game's quest windows do this themselves. Outside it they
-- only listen to a mouse, so here the buttons are pressed for the player. That's
-- also done in controller mode if the window opened without getting the buttons.
-- What's missing in controller mode is scrolling, which needs a second stick there:
-- LB and RB do it. Key changes are refused in combat, so all this rests then.
local _, ns = ...

local PRESSER = "WoWForeverAccessibilityAnswer"
local owner = CreateFrame("Frame")
local bound = ""       -- the keys taken now, as one string
local actions = {}     -- key -> what it does
local offer            -- the "controller mode is off" box

---------------------------------------------------------------------------
-- What's open
---------------------------------------------------------------------------

local function Visible(frame) return frame and frame:IsVisible() and frame or nil end

-- The game's yes/no question on top of a quest window (a PvP quest, money to pay).
local function Question()
	for _, which in ipairs({ "CONFIRM_ACCEPT_PVP_QUEST", "CONFIRM_COMPLETE_EXPENSIVE_QUEST", "GOSSIP_CONFIRM" }) do
		local dialog = StaticPopup_FindVisible(which)
		if dialog then return { id = which, yes = dialog:GetButton1(), no = dialog:GetButton2() } end
	end
end

local function RewardChoices()
	local choices = {}
	local rewards = QuestInfoFrame and QuestInfoFrame.rewardsFrame
	for _, button in ipairs(rewards and rewards.RewardButtons or {}) do
		if button:IsVisible() and button.type == "choice" then choices[#choices + 1] = button end
	end
	return choices
end

local function QuestTitles()
	local titles = {}
	local pool = QuestFrameGreetingPanel.titleButtonPool
	if pool then
		for button in pool:EnumerateActive() do titles[#titles + 1] = button end
	end
	table.sort(titles, function(a, b) return (a:GetTop() or 0) > (b:GetTop() or 0) end)
	return titles
end

local function Current()
	if Visible(QuestFrame) then
		if Visible(QuestFrameDetailPanel) then
			return { id = "detail" .. GetQuestID(), yes = QuestFrameAcceptButton, no = not QuestGetAutoAccept() and QuestFrameDeclineButton or nil,   -- some quests can't be declined
				 scroll = QuestDetailScrollFrame, frame = QuestFrame }
		elseif Visible(QuestFrameRewardPanel) then
			local choices = RewardChoices()
			return { id = "reward" .. GetQuestID(), yes = QuestFrameCompleteQuestButton, no = QuestFrameCloseButton, scroll = QuestRewardScrollFrame, frame = QuestFrame,
				choices = #choices > 1 and choices or nil }
		elseif Visible(QuestFrameProgressPanel) then
			return { id = "progress" .. GetQuestID(), yes = QuestFrameCompleteButton, no = QuestFrameGoodbyeButton, scroll = QuestProgressScrollFrame, frame = QuestFrame }
		elseif Visible(QuestFrameGreetingPanel) then
			return { id = "greeting", no = QuestFrameGreetingGoodbyeButton, scroll = QuestGreetingScrollFrame, frame = QuestFrame, titles = QuestTitles() }
		end
	elseif Visible(GossipFrame) then
		local panel, lines = GossipFrame.GreetingPanel, 0
		panel.ScrollBox:ForEachElementData(function(data) if data.index then lines = math.max(lines, data.index) end end)
		return { id = "gossip", no = panel.GoodbyeButton, scroll = panel, frame = GossipFrame, box = panel.ScrollBox, lines = lines }
	end
end

---------------------------------------------------------------------------
-- What the keys do
---------------------------------------------------------------------------

local seen, line = nil, 1   -- the window last looked at, and the line picked in it

local function Click(button)
	if button and button:IsEnabled() then button:Click() end
end

local function CanScroll(window)
	local bar = window.scroll and window.scroll.ScrollBar
	return bar and bar:HasScrollableExtent() and bar or nil
end

local function Scroll(window, direction)
	local bar = CanScroll(window)
	if bar then bar:ScrollStepInDirection(direction) end
end

-- Scrolls just enough for a button in the text to be wholly in view.
local function BringIntoView(window, button)
	local bar, range = CanScroll(window), window.scroll:GetVerticalScrollRange()
	local top, bottom, a, b = window.scroll:GetTop(), window.scroll:GetBottom(), button:GetTop(), button:GetBottom()
	if not (bar and range and range > 0 and top and bottom and a and b) then return end
	if b < bottom then
		bar:ScrollInDirection((bottom - b) / range, 1)
	elseif a > top then
		bar:ScrollInDirection((a - top) / range, -1)
	end
end

local function Chosen(window)
	for i, button in ipairs(window.choices) do
		if QuestInfoFrame.itemChoice == button:GetID() then return i end
	end
end

local function LineButton(window)
	if window.titles then return window.titles[line] end
	return window.box and window.box:FindFrameByPredicate(function(_, data) return data.index == line end)
end

local function Move(step)
	local window = Current()
	if not window then return end
	if window.choices then
		-- Nothing is picked until the D-pad picks it.
		local chosen = Chosen(window)
		local button = window.choices[chosen and math.min(math.max(chosen + step, 1), #window.choices) or 1]
		button:Click()
		BringIntoView(window, button)
	elseif window.titles or window.box then
		local count = window.titles and #window.titles or window.lines
		if count == 0 then return Scroll(window, step) end
		line = math.min(math.max(line + step, 1), count)
		if window.box then
			window.box:ScrollToElementDataByPredicate(function(data) return data.index == line end)
		else
			BringIntoView(window, window.titles[line])
		end
	else
		Scroll(window, step)
	end
end

local function Answer(yes)
	local window = Question() or Current()
	if not window then return end
	if not yes then return Click(window.no) end
	if window.titles or window.box then return Click(LineButton(window)) end
	-- With several rewards to choose from, A waits until one is chosen.
	if window.choices and not Chosen(window) then return end
	Click(window.yes)
end

local presser = CreateFrame("Button", PRESSER, UIParent)
presser:RegisterForClicks("AnyDown")   -- so letting go of a button never answers anything
presser:SetScript("OnClick", function(_, key)
	if actions[key] then actions[key]() end
end)

local function Bind(wanted)
	local names = {}
	for key in pairs(wanted) do names[#names + 1] = key end
	table.sort(names)
	local now = table.concat(names, " ")
	actions = wanted
	if now == bound or InCombatLockdown() then return end
	bound = now
	ClearOverrideBindings(owner)
	for _, key in ipairs(names) do SetOverrideBindingClick(owner, true, key, PRESSER, key) end
end

local function Yes() Answer(true) end
local function No() Answer(false) end
local function Back() Move(-1) end
local function Forward() Move(1) end
local QUESTION_KEYS = { PAD1 = Yes, PAD2 = No }
local WINDOW_KEYS = { PAD1 = Yes, PAD2 = No, PADDUP = Back, PADDLEFT = Back, PADDDOWN = Forward, PADDRIGHT = Forward }
local SCROLL_KEYS = {
	PADLSHOULDER = function() local window = Current() if window then Scroll(window, -1) end end,
	PADRSHOULDER = function() local window = Current() if window then Scroll(window, 1) end end,
}

---------------------------------------------------------------------------
-- What the player sees
---------------------------------------------------------------------------

local function Badge(atlas)
	local badge = CreateFrame("Frame", nil, UIParent)
	badge:SetSize(32, 32)
	badge:SetFrameStrata("DIALOG")
	badge.icon = badge:CreateTexture(nil, "OVERLAY")
	badge.icon:SetAllPoints()
	badge.icon:SetAtlas(atlas)
	badge:Hide()
	return badge
end
local badgeA, badgeB = Badge("gamepad-xbox1-buttona-normal"), Badge("gamepad-xbox1-buttonb-normal")

local function PutBadge(badge, button)
	local shown = button and button:IsVisible() and button:IsEnabled()
	if shown then
		badge:ClearAllPoints()
		badge:SetPoint("CENTER", button, "TOPLEFT", 4, 0)
	end
	badge:SetShown(shown and true or false)
end

local marker = CreateFrame("Frame", nil, UIParent)
marker:SetFrameStrata("HIGH")
marker.texture = marker:CreateTexture(nil, "OVERLAY")
marker.texture:SetAllPoints()
marker.texture:SetColorTexture(1, 0.82, 0, 0.3)
marker:Hide()

local hint = CreateFrame("Frame", "WoWForeverAccessibilityQuestHint", UIParent)
hint:SetSize(500, 26)
hint:SetFrameStrata("DIALOG")
hint.text = hint:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
hint.text:SetPoint("CENTER")
hint:Hide()

local function HintFor(window, full)
	if not full then return CanScroll(window) and "LB / RB: scroll" end
	if window.choices then
		return Chosen(window) and "A: take the marked reward     D-pad: change it" or "D-pad: choose a reward first"
	end
	if window.titles or window.box then return "D-pad: choose     A: select     B: close" end
	if window.yes == QuestFrameCompleteButton and not window.yes:IsEnabled() then return "Not finished yet     B: close" end
	return CanScroll(window) and "D-pad: scroll"
end

---------------------------------------------------------------------------
-- Controller mode is off
---------------------------------------------------------------------------

-- Without it there's no menu, no action wheels and no buttons in the game's windows,
-- and nothing on screen would say why. So the addon asks at each login, and after
-- "not now" a line stays on screen. The line can be clicked to ask again.
local later = false
local offerFor = 0

local function BuildOffer()
	offer = CreateFrame("Frame", "WoWForeverAccessibilityOffer", UIParent, "BackdropTemplate")
	offer:SetSize(560, 170)
	offer:SetPoint("TOP", 0, -120)
	offer:SetFrameStrata("DIALOG")
	offer:SetBackdrop({
		bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
		edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
		tile = true, tileSize = 32, edgeSize = 32,
		insets = { left = 11, right = 12, top = 12, bottom = 11 },
	})
	local title = offer:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
	title:SetPoint("TOP", 0, -22)
	title:SetText("Controller mode is off")
	local text = offer:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
	text:SetPoint("TOP", 0, -56)
	text:SetText("The menu and the D-pad actions need it.\nTurning it on reloads the game screen.")
	local keys = offer:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
	keys:SetPoint("BOTTOM", 0, 24)
	keys:SetText("A: turn it on     B: not now")
	offer:Hide()
end
BuildOffer()

local notice = CreateFrame("Button", "WoWForeverAccessibilityNotice", UIParent)
notice:SetSize(520, 28)
notice:SetPoint("TOP", 0, -90)
notice.text = notice:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
notice.text:SetPoint("CENTER")
notice.text:SetText("Controller mode is off: no menu or D-pad actions. Click here or type /access")
notice:SetScript("OnClick", function() later = false end)
notice:Hide()

local OFFER_KEYS = {
	PAD1 = function() ns.TurnOnControllerMode() end,
	PAD2 = function() later = true end,
}

local function ModeIsMissing()
	return ns.On("yButton") and not ns.ControllerUI() and ns.HasController()
end

---------------------------------------------------------------------------
-- Keeping up with the game
---------------------------------------------------------------------------

local unfocused, active = 0, false

-- For Buttons.lua: a quest window has the buttons through us.
function ns.QuestHasButtons() return active end

local function Update(elapsed)
	local combat = InCombatLockdown()
	local on = ns.On("yButton") and not combat
	local window = on and Current() or nil
	local question = window and Question()
	-- In controller mode the game's own handling comes first; it can take a moment.
	local full = window ~= nil
	if window and ns.ControllerUI() then
		unfocused = ns.GameHasButtons() and 0 or unfocused + elapsed
		full = unfocused > 0.3
	else
		unfocused = 0
	end
	active = full
	if window and window.id ~= seen then line = 1 end
	seen = window and window.id

	local settings = WoWForeverAccessibilitySettings and WoWForeverAccessibilitySettings:IsShown()
	local missing = not combat and ModeIsMissing()
	local offering = missing and not later and not window and not settings
	offerFor = offering and offerFor + elapsed or 0
	offer:SetShown(offering and true or false)
	notice:SetShown(missing and later and not settings and ns.Get("reminder") and true or false)

	if full then
		Bind(question and QUESTION_KEYS or WINDOW_KEYS)
	elseif window and CanScroll(window) then
		Bind(SCROLL_KEYS)
	elseif offering and offerFor > 1 then   -- a jump just now shouldn't answer it
		Bind(OFFER_KEYS)
	else
		Bind({})
	end

	local top = full and (question or window)
	local ready = top and not (top.choices and not Chosen(top))
	PutBadge(badgeA, ready and top.yes)
	PutBadge(badgeB, top and top.no)
	local button = full and not question and (window.titles or window.box) and LineButton(window)
	if button then
		marker:ClearAllPoints()
		marker:SetAllPoints(button)
	end
	marker:SetShown(button and true or false)
	local text = window and not question and HintFor(window, full)
	if text then
		hint.text:SetText(text)
		hint:ClearAllPoints()
		hint:SetPoint("BOTTOM", window.frame, "TOP", 0, 4)
	end
	hint:SetShown(text and true or false)
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_REGEN_DISABLED")   -- the last moment keys can be given back
events:SetScript("OnEvent", function() Bind({}) end)
events:SetScript("OnUpdate", function(_, elapsed)
	if ns.Loaded() then Update(elapsed) end
end)
