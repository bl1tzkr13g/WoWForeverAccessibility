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
-- the wheels: Y has places 1 to 6 of the main bar, D-pad right has 7 to =
ns.Set("wheel", true) tick(0.1)
local W, catcher = "CLICK WoWForeverAccessibilityWheel:", WoWForeverAccessibilityStickCatcher
local function wheel() return WoWForeverAccessibilityHeader:GetAttribute("wheel") end
local function reminder(text) return WoWForeverAccessibilityReminder.text.text:find(text, 1, true) ~= nil end
local places = {}
for i = 1, 6 do local a = math.rad((i - 1) * 60) places[i] = { math.sin(a), math.cos(a) } end
for i = 1, 192 do actions[i] = "spell " .. i end
local KEYS = { "PAD4", "PADDRIGHT" }
eq(overrides.PAD4, W .. "first", "Y opens the first") eq(overrides.PADDRIGHT, W .. "second", "D-pad right the second") for _, key in ipairs({ "PADDUP", "PADDDOWN", "PADDLEFT", "PADLSHOULDER" }) do eq(overrides[key], nil, key .. " is the game's") end
eq(catcher.shown, false, "stick is free") eq(temp.GamePadStickAxisButtons, nil, "stick setting untouched") assert(reminder("Y: wheel 1 to 6") and reminder("D-pad right: wheel 7 to ="))
for _, fighting in ipairs({ false, true }) do
	setCombat(fighting)
	for w, own in ipairs(KEYS) do
		for i, place in ipairs(places) do
			local action = (w - 1) * 6 + i
			for _, key in ipairs({ own, "PAD1" }) do
				-- point, let go, then press: works in combat through the stick's direction buttons
				press(own) eq(wheel(), w, "open") eq(WoWForeverAccessibilityWheelWindow.shown, true, "drawn") eq(catcher.shown, true, "stick held")
				eq(temp.GamePadStickAxisButtons, "1", "direction buttons on")
				point(place[1], place[2]) eq(WoWForeverAccessibilityWheelWindow.name.text, "spell " .. action, "names the pick")
				if i % 2 == 0 then point(0, 0) eq(WoWForeverAccessibilityWheelWindow.name.text, "spell " .. action, "keeps it") end
				local before = #used press(key) eq(#used, before + 1, "used once") eq(used[#used], action, "the one pointed at")
				eq(wheel(), 0, "closes") eq(WoWForeverAccessibilityWheelWindow.shown, false, "gone") eq(catcher.shown, false, "stick back")
				eq(temp.GamePadStickAxisButtons, nil, "setting back") eq(overrides.PAD1, nil, "A back") eq(overrides.PADLSTICKUP, nil, "stick keys back") point(0, 0)
			end
		end
	end
	-- without those buttons (if the game doesn't send them) a stick held at the press still works
	press("PAD4") stick.y = -1 press("PAD1") eq(used[#used], 4, "read at the press") stick.y = 0
	-- from one wheel to the other: the pick doesn't come along
	local before = #used
	press("PAD4") point(0, 1) point(0, 0) press("PADDRIGHT") eq(wheel(), 2, "switches") press("PAD1") eq(wheel(), 2, "nothing picked yet") point(0, -1) press("PAD1") eq(used[#used], 10, "the second wheel's") point(0, 0) eq(#used, before + 1, "once")
	before = #used press("PADDRIGHT") press("PADDRIGHT") eq(wheel(), 0, "closes") eq(open(), false, "the menu is only on Y")
	-- nothing picked, a nudge too small to count, and the last pick is forgotten
	press("PAD4") point(0.2, 0.2) press("PAD1") eq(wheel(), 1, "A waits for a pick") press("PAD2") eq(wheel(), 0, "B closes") point(0, 0)
	press("PAD4") press("PAD3") eq(getPage(), 2, "X: D-pad page") eq(wheel(), 1, "still open") press("PAD3") press("PAD3") press("PAD4")
	eq(wheel(), 0, "second Y closes") eq(open(), not fighting, "and opens the menu, but not in combat") if open() then press("PADDRIGHT") eq(getPage(), 2, "D-pad right is the menu's there") press("PADDLEFT") press("PAD4") eq(open(), false, "Y closes the menu") end
	eq(#used, before, "nothing used")
	-- the bar the game would show: a form's, a vehicle's, another page
	local function up() press("PADDRIGHT") point(0, 1) press("PAD1") point(0, 0) return used[#used] end
	form = true eq(up(), 79, "form") vehicle = true eq(up(), 187, "vehicle") form, vehicle, barPage = false, false, 2 eq(up(), 19, "page 2") barPage = 1 eq(up(), 7, "page 1")
end
-- it follows the bar
actions[1] = "new spell" press("PAD4") point(0, 1) eq(WoWForeverAccessibilityWheelWindow.name.text, "new spell", "current") actions[1] = nil press("PAD2") press("PAD4") tick(0.2) eq(WoWForeverAccessibilityWheelWindow.name.text, "Empty", "empty") press("PAD2") point(0, 0) actions[1] = "spell 1"
-- combat starting or ending, and a game window, with a wheel open
press("PAD4") setCombat(false) eq(wheel(), 1, "stays open") setCombat(true) eq(wheel(), 1, "both ways") setCombat(false)
uiFocus = true tick(0.1) eq(wheel(), 0, "a game window closes it") none("window: wheel keys") eq(catcher.shown, false, "stick back") uiFocus = false tick(0.1)
-- the stick catcher: stops walking, but lets go through
local caught = catcher.scripts.OnGamePadStick
press("PAD4") eq(caught(catcher, "Movement", 0.5, 0), nil, "stops movement") eq(caught(catcher, "Movement", 0, 0), true, "letting go") eq(caught(catcher, "Camera", 1, 0), true, "other sticks") press("PAD2")
-- another second button, or none
ns.Set("secondButton", 5) tick(0.1) eq(overrides.PADLSHOULDER, W .. "second", "LB") eq(overrides.PADDRIGHT, nil, "D-pad right given back") assert(reminder("LB: wheel 7 to ="))
ns.Set("secondButton", 0) tick(0.1) eq(overrides.PADLSHOULDER, nil, "none") eq(overrides.PAD4, W .. "first", "Y still works") eq(reminder("7 to ="), false, "not mentioned") ns.Set("secondButton", 1) tick(0.1)
-- off with it open
press("PAD4") SlashCmdList.WFACCESS("off") tick(0.1) eq(wheel(), 0, "addon off closes it") eq(catcher.shown, false, "stick back") eq(temp.GamePadStickAxisButtons, nil, "setting back") eq(next(overrides), nil, "keys back")
SlashCmdList.WFACCESS("on") tick(0.1)
-- the hold style: a press uses what the button carries, a hold opens the wheel, the next press sets it
eq(temp.GamePadEmulateAlt, nil, "not in the press style") ns.Set("holdStyle", true) tick(0.2)
eq(temp.GamePadEmulateAlt, "PAD4", "the game tells taps from holds") eq(temp.GamePadEmulateShift, "PADDRIGHT", "for both") eq(temp.GamePadEmulateCtrl, nil, "LB left alone") eq(temp.GamePadEmulateTapWindowMs, "500", "half a second")
local name = WoWForeverAccessibilityWheelWindow.name
for _, fighting in ipairs({ false, true }) do
	setCombat(fighting)
	for w, own in ipairs(KEYS) do
		local other = KEYS[3 - w]
		for i, place in ipairs(places) do
			local action = (w - 1) * 6 + i
			press(own, 0.8) eq(wheel(), w, "a hold opens it") eq(WoWForeverAccessibilityWheelWindow.shown, true, "and it stays") assert(name.text:find("now:"))
			point(place[1], place[2]) if i % 2 == 0 then point(0, 0) end eq(name.text, "spell " .. action, "names the pick")
			local before = #used press(i % 3 == 0 and "PAD1" or own, i == 4 and 0.8 or nil) eq(#used, before, "setting doesn't use it") eq(wheel(), 0, "closes") point(0, 0)
			assert(reminder(": |T1:28|t spell " .. action), "shows what it does now")
			press(own) eq(#used, before + 1, "a press uses it once") eq(used[#used], action, "the new one") eq(wheel(), 0, "no wheel") eq(catcher.shown, false, "stick free")
		end
		-- the other button, pressed or held while this wheel is open
		press(own, 0.8) press(other) eq(wheel(), 0, "a press of the other uses its own") press(own, 0.8) press(other, 0.8) eq(wheel(), 3 - w, "a hold of the other switches") press("PAD2")
		-- a short press while running: never drawn, never stops the character
		local state = w == 1 and "alt" or "shift"
		stick.y = 1 held[own] = true alt(true, state) tick(0.2) eq(WoWForeverAccessibilityWheelWindow.shown, false, "not drawn yet") eq(caught(catcher, "Movement", 0, 1), true, "still walking")
		tick(0.4) eq(WoWForeverAccessibilityWheelWindow.shown, true, "drawn while held") eq(caught(catcher, "Movement", 0, 1), nil, "stopped") held[own] = nil alt(false, state) tick(0.1) stick.y = 0
		press("PAD2") eq(wheel(), 0, "B closes") press(own) eq(used[#used], w * 6, "and changes nothing")
		-- the keyboard's Alt and Shift are not the buttons
		alt(true, state) tick(1) alt(false, state) eq(wheel(), 0, "keyboard " .. state)
		-- a tap too quick for the game to report the hold key at all
		local before = #used WoWForeverAccessibilityWheel:Click(w == 1 and "first" or "second") eq(#used, before + 1, "quick tap") eq(wheel(), 0, "no wheel")
		press(own, 0.8) eq(wheel(), w, "and the next hold is a hold") press("PAD2")
		-- nothing picked: the menu, from Y, outside a fight
		press(own, 0.8) press(own) eq(wheel(), 0, "closes") eq(open(), w == 1 and not fighting, "menu") if open() then press("PAD4") eq(open(), false, "Y closes it") end
	end
	local mine = WoWForeverAccessibilityDB.carries["Me-Realm"] eq(mine[1] .. mine[2], "66", "remembered")
end
setCombat(false)
uiFocus = true tick(0.2) eq(temp.GamePadEmulateAlt, nil, "a window has the buttons to itself") eq(temp.GamePadEmulateShift, nil, "both") eq(overrides.PAD4, nil, "given back") uiFocus = false tick(0.2) eq(temp.GamePadEmulateAlt, "PAD4", "and back")
ns.Set("holdTime", 1.2) eq(temp.GamePadEmulateTapWindowMs, "1200", "hold time") press("PAD4", 0.8) eq(wheel(), 0, "0.8 is a press now") ns.Set("holdTime", 0.5)
ns.Set("secondButton", 5) tick(0.2) eq(temp.GamePadEmulateShift, "PADLSHOULDER", "LB") eq(temp.GamePadEmulateCtrl, "none", "not Ctrl as well") press("PADLSHOULDER", 0.8) eq(wheel(), 2, "works") press("PAD2") ns.Set("secondButton", 0) tick(0.2) eq(temp.GamePadEmulateShift, nil, "none") eq(temp.GamePadEmulateCtrl, nil, "Ctrl back") press("PAD4", 0.8) eq(wheel(), 1, "Y alone") press("PAD2") ns.Set("secondButton", 1) tick(0.2)
SlashCmdList.WFACCESS("off") tick(0.2) for _, setting in ipairs({ "GamePadEmulateAlt", "GamePadEmulateShift", "GamePadEmulateTapWindowMs" }) do eq(temp[setting], nil, "off puts back " .. setting) end eq(next(overrides), nil, "keys") SlashCmdList.WFACCESS("on") tick(0.2)
-- the game refuses the setting: the buttons still open the wheels
for _, setting in ipairs({ "GamePadEmulateAlt", "GamePadEmulateShift" }) do
	ns.Set("holdStyle", false) readonly[setting] = true ns.Set("holdStyle", true) tick(0.2) temp[setting] = nil
	WoWForeverAccessibilityWheel:Click("first") eq(wheel(), 1, "press style instead") WoWForeverAccessibilityWheelKeys:Click("close") readonly[setting] = nil
end
ns.Set("holdStyle", false) tick(0.2) eq(temp.GamePadEmulateAlt, nil, "back to the press style") press("PAD4") eq(wheel(), 1, "opens at once") press("PAD2")
ns.Set("wheel", false) tick(0.1) eq(overrides.PAD4, "CLICK WoWForeverAccessibilityMenu:toggle", "wheels off: straight to the menu") eq(overrides.PADDRIGHT, nil, "D-pad back")
-- turned off, in and out of combat
ns.Set("yButton", false) tick(0.1) none("Y turned off") setCombat(true) none("nor in combat") setCombat(false) ns.Set("yButton", true) tick(0.1) assert(overrides.PAD4)
eq(overrides.HOME, "WoWForeverAccessibilityKeySink", "camera keys untouched by all this")
padUI = false tick(0.1) none("controller mode off later")
-- the whole addon off
WoWForeverAccessibilitySettings:Hide() padUI = true tick(0.1) assert(overrides.PAD4) SlashCmdList.WFACCESS("off") tick(0.1) none("addon off") eq(next(overrides), nil, "every key back") eq(WoWForeverAccessibilityReminder.shown, false, "no reminder") eq(padUI, true, "controller mode was the player's own") SlashCmdList.WFACCESS("on") tick(0.1) assert(overrides.PAD4)
