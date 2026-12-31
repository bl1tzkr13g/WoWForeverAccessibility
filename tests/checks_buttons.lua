local function eq(a, b, what) if a ~= b then error(("%s: got %s, wanted %s"):format(what, tostring(a), tostring(b)), 2) end end
local function open() return WoWForeverAccessibilityHeader:GetAttribute("menu") == 1 end
local function last() return ran[#ran] end
local function none(what) for key, action in pairs(overrides) do if key:find("^PAD") then error(what .. ": " .. key .. " does " .. action, 2) end end end
local function said(text) return table.concat(printed, "\n"):find(text, 1, true) ~= nil end
-- controller mode off: hands off, and says why. The first login shows the settings.
fire("ADDON_LOADED", "WoWForeverAccessibility") oldAddons.OneStick = true fire("PLAYER_ENTERING_WORLD") tick(2)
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
-- turned off, in and out of combat
ns.Set("yButton", false) tick(0.1) none("Y turned off") setCombat(true) none("nor in combat") setCombat(false) ns.Set("yButton", true) tick(0.1) assert(overrides.PAD4)
eq(overrides.HOME, "WoWForeverAccessibilityKeySink", "camera keys untouched by all this")
padUI = false tick(0.1) none("controller mode off later")
-- the whole addon off
WoWForeverAccessibilitySettings:Hide() padUI = true tick(0.1) assert(overrides.PAD4) SlashCmdList.WFACCESS("off") tick(0.1) none("addon off") eq(next(overrides), nil, "every key back") eq(WoWForeverAccessibilityReminder.shown, false, "no reminder") eq(padUI, true, "controller mode was the player's own") SlashCmdList.WFACCESS("on") tick(0.1) assert(overrides.PAD4)
