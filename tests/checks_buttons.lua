local function eq(a, b, what) if a ~= b then error(("%s: got %s, wanted %s"):format(what, tostring(a), tostring(b)), 2) end end
local function open() return WoWForeverAccessibilityHeader:GetAttribute("menu") == 1 end
local function last() return ran[#ran] end
local function none(what) for key, action in pairs(overrides) do if key:find("^PAD") then error(what .. ": " .. key .. " does " .. action, 2) end end end
local function said(text) return table.concat(printed, "\n"):find(text, 1, true) ~= nil end
-- controller mode off: hands off, and says why. The first login shows the settings.
fire("ADDON_LOADED", "WoWForeverAccessibility") oldAddons.OneStick = true fire("PLAYER_ENTERING_WORLD") ns.Set("wheel", false) tick(2)
none("off") assert(said("Turn on controller mode"), "explains") assert(said("old OneStick addon"), "old copy") assert(not said("old LockedCam"), "only the old copy that's there")
eq(WoWForeverAccessibilitySettings.shown, true, "settings") eq(WoWForeverAccessibilityReminder.shown, false, "no reminder yet")
padUI = true tick(2) none("the settings window has the buttons")
WoWForeverAccessibilitySettings.scripts.OnGamePadButtonDown(WoWForeverAccessibilitySettings, "PAD2") tick(0.1) eq(overrides.PAD4, "CLICK WoWForeverAccessibilityMenu:toggle", "Y taken once it closes")
fire("PLAYER_ENTERING_WORLD") eq(saved.autoLootDefault, "1", "auto loot")
for _, key in ipairs({ "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PAD1", "PAD2", "PAD3", "PADLSHOULDER", "PADRSHOULDER" }) do eq(overrides[key], nil, key .. " is the game's") end
-- menu
press("PAD4") eq(open(), true, "opens") eq(WoWForeverAccessibilityMenuWindow.shown, true, "shows")
press("PAD1") eq(last(), "TOGGLEAUTORUN", "first row") eq(open(), false, "closes after A") eq(WoWForeverAccessibilityMenuWindow.shown, false, "hidden") eq(overrides.PAD1, nil, "A given back")
press("PAD4") press("PADDDOWN") press("PAD1") eq(last(), "WFACCESS_RECENTER", "camera row")
press("PAD4") press("PADDDOWN") press("PADDDOWN") press("PAD1") eq(last(), "OPENALLBAGS", "bags")
press("PAD4") press("PADDUP") press("PAD1") eq(last(), "TOGGLEGAMEMENU", "wraps up") press("PAD4") press("PADDUP") press("PADDDOWN") press("PAD1") eq(last(), "TOGGLEAUTORUN", "wraps down")
press("PAD4") for _ = 1, 4 do press("PADDUP") end press("PAD1") eq(last(), "inspect", "target options click the game's button") eq(open(), false, "closes too")
press("PAD4") press("PAD2") eq(open(), false, "B closes") press("PAD4") press("PAD4") eq(open(), false, "Y closes")
press("PAD4") press("PAD3") eq(open(), true, "X does nothing in the menu") press("PAD2")
-- A held while the menu opens isn't a choice
held.PAD1 = true press("PAD4") held.PAD1 = nil tick(0.1) eq(open(), true, "stale A") press("PAD2")
-- pages
press("PAD4") press("PADDRIGHT") eq(getPage(), 2, "right: next page") eq(open(), true, "stays open") assert(WoWForeverAccessibilityMenuWindow.page.text:find("2 of 3"))
press("PADDLEFT") eq(getPage(), 1, "left: back") press("PAD2")
-- a game window gets every button
press("PAD4") uiFocus = true tick(0.1) none("window: all given back") eq(open(), false, "menu gone") uiFocus = false tick(0.1) eq(overrides.PAD4, "CLICK WoWForeverAccessibilityMenu:toggle", "back")
-- the settings, from the menu
press("PAD4") press("PADDUP") press("PADDUP") press("PAD1") eq(WoWForeverAccessibilitySettings.shown, true, "settings open") none("settings window")
WoWForeverAccessibilitySettings:Hide() tick(0.1) eq(overrides.PAD4, "CLICK WoWForeverAccessibilityMenu:toggle", "and back")
-- combat, including starting with the menu open
press("PAD4") setCombat(true) eq(open(), false, "combat closes the menu") eq(overrides.PADDUP, nil, "abilities usable") eq(overrides.PAD4, "CLICK WoWForeverAccessibilityPage:LeftButton", "Y pages")
press("PAD4") eq(getPage(), 2, "page 2") press("PAD4") eq(getPage(), 3, "page 3") press("PAD4") eq(getPage(), 1, "round again")
assert(WoWForeverAccessibilityReminder.text.text:find("next page")) uiFocus = true tick(0.1) uiFocus = false
setCombat(false) eq(overrides.PAD4, "CLICK WoWForeverAccessibilityMenu:toggle", "menu after combat")
-- a window opened in combat takes the buttons when it ends
setCombat(true) uiFocus = true setCombat(false) none("window after combat") uiFocus = false tick(0.1)
ns.Set("reminder", false) tick(0.1) eq(WoWForeverAccessibilityReminder.shown, false, "reminder off") ns.Set("reminder", true)
printed = {} SlashCmdList.WFACCESS("status") assert(said("Buttons ready") and said("PAD4 does: CLICK"), "status")
-- the wheel
ns.Set("wheel", true) tick(0.1)
local W, catcher = "CLICK WoWForeverAccessibilityWheel:", WoWForeverAccessibilityStickCatcher
local function wheel() return WoWForeverAccessibilityHeader:GetAttribute("wheel") == 1 end
local D = math.sqrt(0.5)
local places = { { 0, 1, 22 }, { D, D, 32 }, { 1, 0, 23 }, { D, -D, 33 }, { 0, -1, 24 }, { -D, -D, 34 }, { -1, 0, 21 }, { -D, D, 31 } }
for _, place in ipairs(places) do actions[place[3]] = "spell " .. place[3] end
eq(overrides.PAD4, W .. "y", "Y opens the wheel") eq(catcher.shown, false, "stick is free") eq(temp.GamePadStickAxisButtons, nil, "stick setting untouched")
eq(WoWForeverAccessibilityReminder.text.text:sub(1, 15), "Y: action wheel", "reminder")
for _, fighting in ipairs({ false, true }) do
	setCombat(fighting)
	for i, place in ipairs(places) do
		for _, key in ipairs({ "PAD4", "PAD1" }) do
			-- point, let go, then press: works in combat through the stick's direction buttons
			press("PAD4") eq(wheel(), true, "open") eq(WoWForeverAccessibilityWheelWindow.shown, true, "drawn") eq(catcher.shown, true, "stick held")
			eq(temp.GamePadStickAxisButtons, "1", "direction buttons on")
			point(place[1], place[2]) eq(WoWForeverAccessibilityWheelWindow.name.text, "spell " .. place[3], "names the pick")
			if i % 2 == 0 then point(0, 0) eq(WoWForeverAccessibilityWheelWindow.name.text, "spell " .. place[3], "keeps it") end
			local before = #used press(key) eq(#used, before + 1, "used once") eq(used[#used], place[3], "the one pointed at")
			eq(wheel(), false, "closes") eq(WoWForeverAccessibilityWheelWindow.shown, false, "gone") eq(catcher.shown, false, "stick back")
			eq(temp.GamePadStickAxisButtons, nil, "setting back") eq(overrides.PAD1, nil, "A back") eq(overrides.PADLSTICKUP, nil, "stick keys back") point(0, 0)
		end
	end
	-- without those buttons (if the game doesn't send them) a stick held at the press still works
	press("PAD4") stick.x = 1 press("PAD1") eq(used[#used], 23, "read at the press") stick.x = 0
	-- nothing picked, a nudge too small to count, and the last pick is forgotten
	local before = #used
	press("PAD4") point(0.2, 0.2) press("PAD1") eq(wheel(), true, "A waits for a pick") press("PAD2") eq(wheel(), false, "B closes") point(0, 0)
	press("PAD4") press("PAD3") eq(getPage(), 2, "X: D-pad page") eq(wheel(), true, "still open") press("PAD3") press("PAD3") press("PAD4")
	eq(wheel(), false, "second Y closes") eq(open(), not fighting, "and opens the menu, but not in combat") if open() then press("PAD4") eq(open(), false, "Y closes the menu") end
	eq(#used, before, "nothing used")
end
-- combat starting or ending, and a game window, with the wheel open
press("PAD4") setCombat(false) eq(wheel(), true, "stays open") setCombat(true) eq(wheel(), true, "both ways") setCombat(false)
uiFocus = true tick(0.1) eq(wheel(), false, "a game window closes it") none("window: wheel keys") eq(catcher.shown, false, "stick back") uiFocus = false tick(0.1)
-- the stick catcher: stops walking, but lets go through
local caught = catcher.scripts.OnGamePadStick
eq(caught(catcher, "Movement", 0.5, 0), nil, "stops movement") eq(caught(catcher, "Movement", 0, 0), true, "letting go") eq(caught(catcher, "Camera", 1, 0), true, "other sticks")
-- off with it open
press("PAD4") SlashCmdList.WFACCESS("off") tick(0.1) eq(wheel(), false, "addon off closes it") eq(catcher.shown, false, "stick back") eq(temp.GamePadStickAxisButtons, nil, "setting back") eq(next(overrides), nil, "keys back")
SlashCmdList.WFACCESS("on") ns.Set("wheel", false) tick(0.1) eq(overrides.PAD4, "CLICK WoWForeverAccessibilityMenu:toggle", "wheel off: straight to the menu")
-- turned off, in and out of combat
ns.Set("yButton", false) tick(0.1) none("Y turned off") setCombat(true) none("nor in combat") setCombat(false) ns.Set("yButton", true) tick(0.1) assert(overrides.PAD4)
eq(overrides.HOME, "WoWForeverAccessibilityKeySink", "camera keys untouched by all this")
padUI = false tick(0.1) none("controller mode off later")
-- the whole addon off
WoWForeverAccessibilitySettings:Hide() padUI = true tick(0.1) assert(overrides.PAD4) SlashCmdList.WFACCESS("off") tick(0.1) none("addon off") eq(next(overrides), nil, "every key back") eq(WoWForeverAccessibilityReminder.shown, false, "no reminder") eq(padUI, true, "controller mode was the player's own") SlashCmdList.WFACCESS("on") tick(0.1) assert(overrides.PAD4)
