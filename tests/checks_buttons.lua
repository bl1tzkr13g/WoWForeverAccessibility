local function eq(a, b, what) if a ~= b then error(("%s: got %s, wanted %s"):format(what, tostring(a), tostring(b)), 2) end end
local function open() return WoWForeverAccessibilityHeader:GetAttribute("menu") == 1 end
local function last() return ran[#ran] end
local function none(what) for key, action in pairs(overrides) do if key:find("PAD") then error(what .. ": " .. key .. " does " .. action, 2) end end end
local function said(text) return table.concat(printed, "\n"):find(text, 1, true) ~= nil end
-- controller mode off: hands off, and says why. The first login shows the settings.
fire("ADDON_LOADED", "WoWForeverAccessibility") oldAddons.OneStick = true fire("PLAYER_ENTERING_WORLD") ns.Set("wheel", false) tick(2)
none("off") assert(said("no controller found"), "explains") assert(said("old OneStick addon"), "old copy") assert(not said("old LockedCam"), "only the old copy that's there")
eq(WoWForeverAccessibilitySettings.shown, true, "settings") eq(WoWForeverAccessibilityReminder.shown, false, "no reminder yet")
padUI = true tick(2) none("the settings window has the buttons")
WoWForeverAccessibilitySettings.scripts.OnGamePadButtonDown(WoWForeverAccessibilitySettings, "PAD2") tick(0.1) eq(overrides.PADFORWARD, "CLICK WoWForeverAccessibilityMenu:toggle", "Menu taken once it closes")
fire("PLAYER_ENTERING_WORLD") eq(saved.autoLootDefault, "1", "auto loot")
for _, key in ipairs({ "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PAD1", "PAD2", "PAD3", "PADLSHOULDER", "PADRSHOULDER" }) do eq(overrides[key], nil, key .. " is the game's") end
-- menu: the game's own row of small buttons on the left, the rest on the right
local MENU = "CLICK WoWForeverAccessibilityMenu:toggle"
local function choose(...) press("PADFORWARD") for _, key in ipairs({ ... }) do press(key) end press("PAD1") eq(open(), false, "closes after A") return last() end
press("PADFORWARD") eq(open(), true, "opens") local menu = WoWForeverAccessibilityMenuWindow eq(menu.shown, true, "shows") press("PAD2")
local expected = { "TOGGLECHARACTER0", "TOGGLEPROFESSIONBOOK", "TOGGLESPELLBOOK", "TOGGLETALENTS", "TOGGLELEGACYSYSTEM", "TOGGLEQUESTLOG", "TOGGLEGUILDTAB", "TOGGLEGROUPFINDER", "TOGGLECOLLECTIONS", "shop", "TOGGLEGAMEMENU",
	"WFACCESS_SETTINGS", "OPENALLBAGS", "TOGGLEWORLDMAP", "TOGGLEAUTORUN", "WFACCESS_RECENTER", "TARGETSELF", "FOLLOWTARGET", "inspect", "TOGGLEUIFOCUS" }
for i, command in ipairs(expected) do
	press("PADFORWARD") for _ = 2, i do press("PADDDOWN") end
	press("PAD1") eq(last(), command, "row " .. i) eq(open(), false, "closes after A") eq(menu.shown, false, "hidden") if command == "WFACCESS_SETTINGS" then WoWForeverAccessibilitySettings:Hide() tick(0.1) end
	eq(overrides.PAD1, nil, "A given back")
end
eq(choose("PADDUP"), "TOGGLEUIFOCUS", "wraps up") eq(choose("PADDUP", "PADDDOWN"), "TOGGLECHARACTER0", "wraps down")
eq(choose("PADDRIGHT", "PADDDOWN"), "OPENALLBAGS", "across") eq(choose("PADDRIGHT", "PADDDOWN", "PADDLEFT"), "TOGGLEPROFESSIONBOOK", "and back") eq(choose("PADDUP", "PADDLEFT", "PADDRIGHT"), "TOGGLEUIFOCUS", "same height") eq(getPage(), 1, "no pages turned")
eq(choose("PADDUP", "PADDUP", "PADDUP", "PADDUP", "PADDUP", "PADDUP", "PADDUP", "PADDUP", "PADDUP", "PADDUP", "PADDRIGHT"), "TOGGLEUIFOCUS", "the last one if there's none beside it")
press("PADFORWARD") press("PAD2") eq(open(), false, "B closes") press("PADFORWARD") press("PADFORWARD") eq(open(), false, "Menu closes")
press("PADFORWARD") press("PAD3") press("PAD4") eq(open(), true, "X and Y do nothing in the menu") eq(getPage(), 1, "no page") press("PAD2")
-- its pictures and names are the game's, as they look now
local function line(text) for _, f in ipairs(frames) do if f.label and f.icon and f.shown and f.label.text == text then return f end end end
QuestLogMicroButton.new = true LFDMicroButton.disabled = true GuildMicroButton.Emblem = CreateFrame() press("PADFORWARD")
eq(line("Quest Log").icon.atlas, "UI-HUD-MicroMenu-QuestLog-Up", "the game's picture") eq(line("Quest Log").news.shown, true, "something new") eq(line("Shop").news.shown, false, "nothing new") eq(line("Character Info").icon.atlas, "face of player", "face") eq(line("GUILD").emblem.emblem, "player", "guild emblem") eq(line("Bags").icon.atlas, "gamepad-radial-icon-bags", "bags") press("PAD2")
-- a button the game leaves out, or moves
StoreMicroButton:Hide() tick(1.1) press("PADFORWARD") eq(line("Shop"), nil, "no shop") press("PAD2") local ups = {} for i = 1, 10 do ups[i] = "PADDUP" end eq(choose(unpack(ups)), "TOGGLEGAMEMENU", "the rows close up") StoreMicroButton:Show() tick(1.1) eq(choose(unpack(ups)), "TOGGLEGAMEMENU", "still there") ups[11] = "PADDUP" eq(choose(unpack(ups)), "shop", "and back")
-- A held while the menu opens isn't a choice
held.PAD1 = true press("PADFORWARD") held.PAD1 = nil tick(0.1) eq(open(), true, "stale A") press("PAD2")
-- Y turns the page
press("PAD4") eq(getPage(), 2, "next page") press("PAD4") press("PAD4") eq(getPage(), 1, "round")
-- a game window gets every button
press("PADFORWARD") uiFocus = true tick(0.1) none("window: all given back") eq(open(), false, "menu gone") uiFocus = false tick(0.1) eq(overrides.PADFORWARD, MENU, "back")
-- the settings, from the menu
press("PADFORWARD") press("PADDRIGHT") press("PAD1") eq(WoWForeverAccessibilitySettings.shown, true, "settings open") none("settings window")
WoWForeverAccessibilitySettings:Hide() tick(0.1) eq(overrides.PADFORWARD, MENU, "and back")
-- combat, including starting with the menu open
press("PADFORWARD") setCombat(true) eq(open(), false, "combat closes the menu") eq(overrides.PADFORWARD, nil, "the game menu in a fight") eq(overrides.PADDUP, nil, "abilities usable") eq(overrides.PAD4, "CLICK WoWForeverAccessibilityPage:LeftButton", "Y pages")
press("PAD4") eq(getPage(), 2, "page 2") press("PAD4") eq(getPage(), 3, "page 3") press("PAD4") eq(getPage(), 1, "round again")
assert(WoWForeverAccessibilityReminder.text.text:find("next page")) uiFocus = true tick(0.1) uiFocus = false
setCombat(false) eq(overrides.PADFORWARD, MENU, "menu after combat")
-- a window opened in combat takes the buttons when it ends
setCombat(true) uiFocus = true setCombat(false) none("window after combat") uiFocus = false tick(0.1)
ns.Set("reminder", false) tick(0.1) eq(WoWForeverAccessibilityReminder.shown, false, "reminder off") ns.Set("reminder", true)
printed = {} SlashCmdList.WFACCESS("status") assert(said("Buttons ready") and said("PAD4 does: CLICK"), "status")
-- the D-pad: each direction carries one of three places of the main bar
ns.Set("wheel", true) tick(0.2)
local W, catcher = "CLICK WoWForeverAccessibilityWheel:", WoWForeverAccessibilityStickCatcher
local header, name, drawn = WoWForeverAccessibilityHeader, nil, nil
local function wheel() return header:GetAttribute("wheel") end
local function reminder(text) return WoWForeverAccessibilityReminder.text.text:find(text, 1, true) ~= nil end
local KEYS, WORDS = { "PADDUP", "PADDRIGHT", "PADDDOWN", "PADDLEFT" }, { "up", "right", "down", "left" }
local EMULATE = { "GamePadEmulateAlt", "GamePadEmulateShift", "GamePadEmulateCtrl" }
local places = {}
for i = 1, 3 do local a = math.rad((i - 1) * 120) places[i] = { math.sin(a), math.cos(a) } end
for i = 1, 192 do actions[i] = "spell " .. i end
local caught = catcher.scripts.OnGamePadStick
for i, key in ipairs(KEYS) do eq(overrides[key], W .. i, key) end eq(overrides.PADFORWARD, MENU, "menu") eq(overrides.PAD4, W .. "y", "Y opens a wheel") for _, key in ipairs({ "PAD1", "PAD2", "PAD3", "PADLSHOULDER", "PADRSHOULDER" }) do eq(overrides[key], nil, key .. " is the game's") end
eq(overrides["SHIFT-PADDRIGHT"], W .. "2", "also while it counts as Shift")
for i, setting in ipairs(EMULATE) do eq(temp[setting], KEYS[i], "the game tells taps from holds") end eq(temp.GamePadEmulateTapWindowMs, "500", "half a second") assert(reminder("Menu button: menu"))
eq(topBar.Left.alpha, 0, "the game's own D-pad icons make way") eq(WoWForeverAccessibilityPad.shown, true, "for ours")
-- a press uses the first place from the start
for w, key in ipairs(KEYS) do press(key) eq(used[#used], (w - 1) * 3 + 1, "first of its three") eq(wheel(), 0, "no wheel") end eq(#used, 4, "once each")
-- holding, pointing, setting, using
local function openWheel(w, fighting)
	if fighting and w == 4 then press("PAD4") else press(KEYS[w], 0.8) end   -- left can't be timed in a fight: from Y
	eq(wheel(), w, "opens " .. WORDS[w]) eq(WoWForeverAccessibilityWheelWindow.shown, true, "and stays") eq(catcher.shown, true, "stick held") eq(temp.GamePadStickAxisButtons, "1", "direction buttons on")
	name = WoWForeverAccessibilityWheelWindow.name
end
for _, fighting in ipairs({ false, true }) do
	setCombat(fighting) eq(reminder("Y: change an action"), fighting, "reminder")
	for w, own in ipairs(KEYS) do
		for i, place in ipairs(places) do
			local action = (w - 1) * 3 + i
			for _, set in ipairs({ own, "PAD1", "PAD4" }) do   -- the same button, A, or Y
				openWheel(w, fighting) assert(name.text:find("D-pad " .. WORDS[w] .. " now: ", 1, true))
				point(place[1], place[2]) if i % 2 == 0 then point(0, 0) end eq(name.text, "D-pad " .. WORDS[w] .. ": spell " .. action, "names the pick")
				local before = #used press(set, i == 3 and 0.8 or nil) eq(#used, before, "setting doesn't use it") eq(wheel(), 0, "closes") eq(open(), false, "no menu") eq(catcher.shown, false, "stick back") eq(temp.GamePadStickAxisButtons, nil, "setting back") eq(overrides.PADLSTICKUP, nil, "stick keys back") point(0, 0)
				press(own) eq(#used, before + 1, "a press uses it once") eq(used[#used], action, "the new one") eq(wheel(), 0, "no wheel")
			end
		end
		-- B cancels, X and A alone do nothing, and a press with nothing picked closes
		openWheel(w, fighting) point(0, 1) press("PAD3") eq(wheel(), w, "X does nothing") press("PAD2") eq(wheel(), 0, "B cancels") point(0, 0) press(own) eq(used[#used], w * 3, "and changes nothing")
		openWheel(w, fighting) point(0.2, 0.2) press("PAD1") eq(wheel(), w, "A waits for a pick") point(0, 0) press(own) eq(wheel(), 0, "closes") press(own) eq(used[#used], w * 3, "unchanged")
		-- from one wheel to another, with a press or a hold; the pick doesn't come along
		for o, other in ipairs(KEYS) do if o ~= w then
			for _, seconds in ipairs({ 0.1, 0.8 }) do
				local before = #used openWheel(w, fighting) point(0, -1) point(0, 0) press(other, seconds) eq(wheel(), o, "switches to " .. WORDS[o]) press("PAD1") eq(wheel(), o, "nothing picked yet") press("PAD2") eq(#used, before, "nothing used")
			end
		end end
		-- a short press while running: never drawn, never stops the character
		if w < 4 then
			local state = ({ "alt", "shift", "ctrl" })[w]
			stick.y = 1 held[own] = true alt(true, state) tick(0.2) eq(WoWForeverAccessibilityWheelWindow.shown, false, "not drawn yet") eq(caught(catcher, "Movement", 0, 1), true, "still walking")
			tick(0.4) eq(WoWForeverAccessibilityWheelWindow.shown, true, "drawn while held") eq(caught(catcher, "Movement", 0, 1), nil, "stopped") eq(caught(catcher, "Movement", 0, 0), true, "letting go gets through") eq(caught(catcher, "Camera", 1, 0), true, "other sticks") held[own] = nil alt(false, state) tick(0.1) stick.y = 0 press("PAD2")
			-- the keyboard's own keys are not the D-pad
			alt(true, state) tick(1) alt(false, state) eq(wheel(), 0, "keyboard " .. state)
			-- a tap too quick for the game to report the key at all
			local before = #used WoWForeverAccessibilityWheel:Click(tostring(w)) WoWForeverAccessibilityWheel:Click(tostring(w), true) eq(#used, before + 1, "quick tap") eq(wheel(), 0, "no wheel") press(own, 0.8) eq(wheel(), w, "and the next hold is a hold") press("PAD2")
		end
	end
	local mine = WoWForeverAccessibilityDB.dpad["Me-Realm"] eq(table.concat(mine), "3333", "remembered")
	-- the bar the game would show: a form's, a vehicle's, another page
	local function up() press("PADDUP") return used[#used] end
	form = true eq(up(), 75, "form") vehicle = true eq(up(), 183, "vehicle") form, vehicle, barPage = false, false, 2 eq(up(), 15, "page 2") barPage = 1 eq(up(), 3, "page 1")
end
-- left, held in a fight, is used at once
local before = #used press("PADDLEFT", 0.8) eq(#used, before + 1, "used") eq(wheel(), 0, "no wheel") setCombat(false)
-- combat starting while left is held, and combat or a game window with a wheel open
held.PADDLEFT = true WoWForeverAccessibilityWheel:Click("4") tick(0.2) setCombat(true) held.PADDLEFT = nil WoWForeverAccessibilityWheel:Click("4", true) eq(#used, before + 2, "still a press") eq(wheel(), 0, "no wheel") setCombat(false)
press("PADDUP", 0.8) setCombat(true) eq(wheel(), 1, "stays open") setCombat(false) eq(wheel(), 1, "both ways")
uiFocus = true tick(0.2) eq(wheel(), 0, "a game window closes it") none("window: every button given back") eq(catcher.shown, false, "stick back") for _, setting in ipairs(EMULATE) do eq(temp[setting], nil, "window: " .. setting) end uiFocus = false tick(0.2) eq(temp.GamePadEmulateAlt, "PADDUP", "and back")
-- the menu needs the D-pad: plain presses, however slow
press("PADFORWARD") eq(open(), true, "menu") tick(0.1) eq(temp.GamePadEmulateAlt, nil, "plain buttons") press("PADDDOWN", 0.8) press("PADDDOWN", 0.8) press("PAD1") eq(last(), "TOGGLESPELLBOOK", "A selects") press("PADFORWARD") press("PAD2") eq(open(), false, "B closes") tick(0.2) eq(temp.GamePadEmulateAlt, "PADDUP", "taps and holds again")
-- Y opens left's wheel outside a fight too, and Menu goes from a wheel to the menu
press("PAD4") eq(wheel(), 4, "Y: a wheel") press("PADFORWARD") eq(open(), true, "menu instead") eq(wheel(), 0, "wheel gone") eq(catcher.shown, false, "stick back") press("PAD4") eq(wheel(), 0, "Y rests in the menu") press("PADFORWARD") eq(open(), false, "closed") tick(0.2)
-- it follows the bar
actions[3] = "new spell" press("PADDUP", 0.8) assert(name.text:find("new spell")) press("PAD2") actions[3] = nil press("PADDUP", 0.8) assert(name.text:find("Empty")) press("PAD2") actions[3] = "spell 3"
ns.Set("holdTime", 1.2) eq(temp.GamePadEmulateTapWindowMs, "1200", "hold time") for _, key in ipairs(KEYS) do press(key, 0.8) eq(wheel(), 0, "0.8 is a press now") end ns.Set("holdTime", 0.5)
-- the game refuses its settings: the addon times every direction itself
for _, setting in ipairs(EMULATE) do readonly[setting] = true temp[setting] = nil end ns.Apply() tick(0.2)
for w, key in ipairs(KEYS) do before = #used press(key) eq(#used, before + 1, "press") press(key, 0.8) eq(wheel(), w, "hold") press("PAD2") end
for _, setting in ipairs(EMULATE) do readonly[setting] = nil end ns.Apply() tick(0.2) eq(temp.GamePadEmulateCtrl, "PADDDOWN", "taken again")
-- popups that don't take the buttons: A accepts and B declines, after a moment
local A, B = "CLICK WoWForeverAccessibilityAccept:LeftButton", "CLICK WoWForeverAccessibilityDecline:LeftButton"
popupOpen("PARTY_INVITE", "Accept", "Decline") tick(1) eq(overrides.PAD1, nil, "A still jumps at first") tick(1) eq(overrides.PAD1, A, "then accepts") eq(WoWForeverAccessibilityPopupHint.text.text, "A: Accept     B: Decline", "says so") eq(WoWForeverAccessibilityPopupHint.shown, true, "on screen")
press("PAD1") eq(answers[#answers], "PARTY_INVITE Accept", "accepted") eq(overrides.PAD1, nil, "A jumps again") eq(WoWForeverAccessibilityPopupHint.shown, false, "hint gone")
popupOpen("TRADE", "Yes", "No") tick(2) press("PAD2") eq(answers[#answers], "TRADE No", "B declines") eq(overrides.PAD2, nil, "B back")
popupOpen("DEATH", "Release", "Soulstone") tick(2) eq(overrides.PAD1, nil, "longer for this one") tick(1.2) eq(overrides.PAD1, A, "A releases") eq(overrides.PAD2, nil, "B is no answer here") popupClose() tick(0.1)
popupOpen("DUEL_REQUESTED", "Accept", "Decline") held.PAD1 = true tick(3) eq(overrides.PAD1, nil, "not while A is held") held.PAD1 = nil tick(0.1) eq(overrides.PAD1, A, "once let go")
press("PADDUP", 0.8) eq(overrides.PAD1, W .. "a", "a wheel has A") press("PAD2") eq(wheel(), 0, "and B") eq(#answers, 2, "the popup wasn't answered") press("PADFORWARD") press("PAD2") eq(open(), false, "same for the menu") eq(#answers, 2, "nor there")
setCombat(true) eq(overrides.PAD1, nil, "A jumps in a fight") setCombat(false) eq(overrides.PAD1, A, "and is back after") uiFocus = true tick(0.1) none("a window with the buttons") uiFocus = false popupClose() tick(0.1)
popupOpen("ADDON_ACTION_FORBIDDEN", "Disable", "Ignore") tick(4) eq(overrides.PAD1, nil, "not a question to answer by accident") popupClose() tick(0.1)
-- everything off, and the wheels alone
press("PADDUP", 0.8) SlashCmdList.WFACCESS("off") tick(0.2) eq(wheel(), 0, "addon off closes it") eq(catcher.shown, false, "stick back") for _, setting in ipairs({ "GamePadEmulateAlt", "GamePadEmulateShift", "GamePadEmulateCtrl", "GamePadEmulateTapWindowMs", "GamePadStickAxisButtons" }) do eq(temp[setting], nil, "off puts back " .. setting) end eq(next(overrides), nil, "keys back") eq(topBar.Left.alpha, 1, "the game's icons back") eq(WoWForeverAccessibilityPad.shown, false, "ours gone") SlashCmdList.WFACCESS("on") tick(0.2)
ns.Set("wheel", false) tick(0.2) for _, key in ipairs(KEYS) do eq(overrides[key], nil, "wheels off: " .. key) end eq(overrides.PADFORWARD, MENU, "Y stays") eq(temp.GamePadEmulateAlt, nil, "setting back") eq(topBar.Left.alpha, 1, "the game's icons")
-- the LT, RT and LT+RT groups
local unit = GamepadMainActionBarFrame.PageUnit
local function triggers(alpha, what) tick(0.1) for _, name in ipairs({ "LeftCenteredAnchor", "RightCenteredAnchor", "BottomCenteredAnchor" }) do eq(unit[name]:GetAlpha(), alpha, name .. " " .. what) end end
triggers(0, "hidden") ns.Set("triggers", true) triggers(1, "setting") ns.Set("triggers", false) setCombat(true) triggers(0, "in a fight") setCombat(false) SlashCmdList.WFACCESS("off") triggers(1, "addon off") SlashCmdList.WFACCESS("on") triggers(0, "on again")
-- turned off, in and out of combat
ns.Set("yButton", false) tick(0.1) none("Y turned off") setCombat(true) none("nor in combat") setCombat(false) ns.Set("yButton", true) tick(0.1) assert(overrides.PAD4)
eq(overrides.HOME, "WoWForeverAccessibilityKeySink", "camera keys untouched by all this")
-- the game's normal screen, with a controller: everything works there too
padUI = false tick(0.1) none("no controller on the normal screen") pads = { 1 } ns.Set("wheel", true) tick(0.7)
eq(overrides.PADRSHOULDER, "TARGETNEARESTENEMY", "RB") eq(overrides.PADLSHOULDER, "TARGETNEARESTFRIEND", "LB") eq(overrides.PAD1, "JUMP", "A") eq(overrides.PAD2, "CLICK WoWForeverAccessibilityStop:LeftButton", "B") eq(overrides.PAD3, "INTERACTTARGET", "X") eq(overrides.PADFORWARD, MENU, "Menu")
eq(temp.GamePadEmulateCtrl, "PADDDOWN", "LB is not Ctrl") eq(WoWForeverAccessibilityPad.shown, true, "its icons") eq(topBar.Left.alpha, 1, "the game's left alone")
for _, fighting in ipairs({ false, true }) do setCombat(fighting) for w, key in ipairs(KEYS) do local before = #used press(key) eq(#used, before + 1, "press") openWheel(w, fighting) point(0, 1) eq(overrides.PAD1, W .. "a", "A sets") press("PAD1") eq(wheel(), 0, "closes") point(0, 0) press(key) eq(used[#used], (w - 1) * 3 + 1, "set") eq(overrides.PAD1, "JUMP", "A back") end end setCombat(false)
press("PADFORWARD") eq(line("Move to an open window"), nil, "no row for the controller screen") press("PADDUP") press("PAD1") eq(last(), "FOLLOWTARGET", "the last row here") press("PADFORWARD") press("PADDDOWN") press("PAD2") eq(open(), false, "B closes the menu")
for _, place in ipairs({ "left", "bag" }) do somethingOpen[place] = true tick(0.1) eq(overrides.PAD2, "TOGGLEGAMEMENU", "B closes " .. place) setCombat(true) eq(overrides.PAD2, "CLICK WoWForeverAccessibilityStop:LeftButton", "not in a fight") setCombat(false) somethingOpen[place] = nil tick(0.1) eq(overrides.PAD2, "CLICK WoWForeverAccessibilityStop:LeftButton", "B back") end
popupOpen("SOMETHING", "Yes", "No") tick(1) eq(overrides.PAD1, "JUMP", "jumps at first") tick(1) press("PAD1") eq(answers[#answers], "SOMETHING Yes", "any popup") popupOpen("ADDON_ACTION_FORBIDDEN", "Disable", "Ignore") tick(4) eq(overrides.PAD1, "JUMP", "not that one") popupClose() tick(0.1)
ns.Set("wheel", false) tick(0.2) eq(overrides.PADDUP, nil, "no wheels") eq(overrides.PAD4, nil, "no pages to turn") eq(WoWForeverAccessibilityPad.shown, false, "no D-pad") eq(temp.GamePadEmulateCtrl, "none", "LB is still not Ctrl")
ns.Set("controller", false) tick(0.2) none("controller off") eq(WoWForeverAccessibilityReminder.shown, false, "no reminder") ns.Set("controller", true) tick(0.2) eq(overrides.PAD1, "JUMP", "and on")
SlashCmdList.WFACCESS("off") tick(0.2) eq(next(overrides), nil, "off: keys") eq(temp.GamePadEnable, nil, "off: controller") eq(temp.GamePadEmulateCtrl, nil, "off: Ctrl") SlashCmdList.WFACCESS("on") pads = {} tick(0.7) none("unplugged")
-- the whole addon off
WoWForeverAccessibilitySettings:Hide() padUI = true tick(0.1) assert(overrides.PAD4) SlashCmdList.WFACCESS("off") tick(0.1) none("addon off, Menu included") eq(next(overrides), nil, "every key back") eq(WoWForeverAccessibilityReminder.shown, false, "no reminder") eq(padUI, true, "controller mode was the player's own") SlashCmdList.WFACCESS("on") tick(0.1) assert(overrides.PAD4)
