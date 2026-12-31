local function eq(a, b, what) if a ~= b then error(("%s: got %s, wanted %s"):format(what, tostring(a), tostring(b)), 2) end end
local function open() return OneStickHeader:GetAttribute("menu") == 1 end
local function last() return ran[#ran] end
LockedCam_ToggleWindow = function() end
-- controller mode off: hands off, and says why
padUI = false fire("ADDON_LOADED", "OneStick") fire("PLAYER_ENTERING_WORLD") tick() tick()
eq(next(overrides), nil, "off: no keys taken") assert(printed[1]:find("Enable Gamepad UI"), "explains")
padUI = true tick() tick() eq(overrides.PAD4, "CLICK OneStickMenu:toggle", "Y taken once it's on")
fire("PLAYER_ENTERING_WORLD") eq(cvars.autoLootDefault, "1", "auto loot") cvars = {} fire("PLAYER_ENTERING_WORLD") eq(next(cvars), nil, "only once")
for _, key in ipairs({ "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PAD1", "PAD2", "PAD3", "PADLSHOULDER", "PADRSHOULDER" }) do eq(overrides[key], nil, key .. " is the game's") end
-- menu
press("PAD4") eq(open(), true, "opens") eq(OneStickWindow.shown, true, "shows")
press("PAD1") eq(last(), "TOGGLEAUTORUN", "first row") eq(open(), false, "closes after A") eq(OneStickWindow.shown, false, "hidden") eq(overrides.PAD1, nil, "A given back")
press("PAD4") press("PADDDOWN") press("PAD1") eq(last(), "LOCKEDCAM_RECENTER", "camera rows")
press("PAD4") press("PADDDOWN") press("PADDDOWN") press("PADDDOWN") press("PAD1") eq(last(), "OPENALLBAGS", "bags")
press("PAD4") press("PADDUP") press("PAD1") eq(last(), "TOGGLEGAMEMENU", "wraps up") press("PAD4") press("PADDUP") press("PADDDOWN") press("PAD1") eq(last(), "TOGGLEAUTORUN", "wraps down")
press("PAD4") press("PADDUP") press("PADDUP") press("PADDUP") press("PAD1") eq(last(), "inspect", "target options click the game's button") eq(open(), false, "closes too")
press("PAD4") press("PAD2") eq(open(), false, "B closes") press("PAD4") press("PAD4") eq(open(), false, "Y closes")
press("PAD4") press("PAD3") eq(open(), true, "X does nothing in the menu") press("PAD2")
-- A held while the menu opens isn't a choice
held.PAD1 = true press("PAD4") held.PAD1 = nil tick() eq(open(), true, "stale A") press("PAD2")
-- pages
press("PAD4") press("PADDRIGHT") eq(getPage(), 2, "right: next page") eq(open(), true, "stays open") assert(OneStickWindow.page.text:find("2 of 3"))
press("PADDLEFT") eq(getPage(), 1, "left: back") press("PAD2")
-- a game window gets every button
press("PAD4") uiFocus = true tick() eq(next(overrides), nil, "window: all given back") eq(open(), false, "menu gone") uiFocus = false tick() eq(overrides.PAD4, "CLICK OneStickMenu:toggle", "back")
LockedCamWindow = { IsShown = function() return true end } tick() eq(next(overrides), nil, "camera window too") LockedCamWindow = nil tick()
-- combat, including starting with the menu open
press("PAD4") setCombat(true) eq(open(), false, "combat closes the menu") eq(overrides.PADDUP, nil, "abilities usable") eq(overrides.PAD4, "CLICK OneStickPage:LeftButton", "Y pages")
press("PAD4") eq(getPage(), 2, "page 2") press("PAD4") eq(getPage(), 3, "page 3") press("PAD4") eq(getPage(), 1, "round again")
assert(OneStickReminder.text.text:find("next page")) uiFocus = true tick() uiFocus = false
setCombat(false) eq(overrides.PAD4, "CLICK OneStickMenu:toggle", "menu after combat")
-- a window opened in combat takes the buttons when it ends
setCombat(true) uiFocus = true setCombat(false) eq(next(overrides), nil, "window after combat") uiFocus = false tick()
SlashCmdList.ONESTICK("reminder") tick() eq(OneStickReminder.shown, false, "reminder hides") SlashCmdList.ONESTICK("status") SlashCmdList.ONESTICK("")
padUI = false tick() eq(next(overrides), nil, "controller mode off later")
