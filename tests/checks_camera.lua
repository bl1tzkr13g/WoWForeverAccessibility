local function eq(a, b, what) if a ~= b then error(("%s: got %s, wanted %s"):format(what, tostring(a), tostring(b)), 2) end end
local slash = SlashCmdList.WFACCESS
-- login
fire("ADDON_LOADED", "Other") fire("ADDON_LOADED", "WoWForeverAccessibility") fire("PLAYER_ENTERING_WORLD")
eq(temp.cameraYawMoveSpeed, "0", "mouse stopped") eq(temp.GamePadCameraYawSpeed, "0", "stick stopped")
eq(temp.cameraSmoothStyle, "2", "always follow") eq(temp.GamePadTankTurnSpeed, "1", "stick turns")
eq(temp.CameraKeepCharacterCentered, nil, "no offset: untouched") eq(#console, 0, "no ActionCam")
eq(saved.cameraYawMoveSpeed, "180", "saved untouched") eq(WoWForeverAccessibilitySettings.shown, true, "first login shows window")
eq(WoWForeverAccessibilityDB.seenWindow, true, "only once")
-- keys
eq(overrides.MOUSEWHEELUP, "WoWForeverAccessibilityKeySink", "wheel") eq(overrides.HOME, "WoWForeverAccessibilityKeySink", "view key") eq(overrides.W, nil, "W free")
local n = bindCalls fire("UPDATE_BINDINGS") eq(bindCalls, n, "no rebinding loop")
bindings.END = "CAMERAZOOMOUT" combat = true fire("UPDATE_BINDINGS") eq(overrides.END, nil, "not in combat")
combat = false fire("PLAYER_REGEN_ENABLED") eq(overrides.END, "WoWForeverAccessibilityKeySink", "after combat")
bindings.HOME = "JUMP" fire("UPDATE_BINDINGS") eq(overrides.HOME, nil, "rebound key given back")
-- distance
tick(1) eq(zoom, 15, "distance") zoom = 3 tick(1) eq(zoom, 15, "put back") slash("distance 30") tick(1) eq(zoom, 30, "slash")
zoomCap = 20 zoom = 20 tick(10) eq(zoom, 20, "capped") zoomCap = 39 tick(5) eq(zoom, 30, "recovers after cap")
slash("distance 999") eq(ns.Get("distance"), 39, "clamped") slash("distance nan") slash("distance x")
-- the game overwrites values
temp.cameraYawMoveSpeed = nil temp.CameraFollowPitchSpeed = "0.5" tick(0.6)
eq(temp.cameraYawMoveSpeed, "0", "reapplied") eq(temp.CameraFollowPitchSpeed, "2", "reapplied over controller UI")
-- pitch, shoulder
slash("pitch 30") eq(temp.CameraFollowPitchOffset, "30", "pitch") eq(temp.GamepadCameraFollowPitchOffset, "30", "pitch pad")
slash("shoulder -1.5") eq(temp.test_cameraOverShoulder, "-1.5", "shoulder") eq(temp.CameraKeepCharacterCentered, "0", "uncentered") eq(console[1], "ActionCam basic", "ActionCam")
StaticPopup_Show("EXPERIMENTAL_CVAR_WARNING") eq(shownPopup, nil, "warning closed") StaticPopup_Show("OTHER") eq(shownPopup, "OTHER", "others kept")
padUI = true slash("shoulder 0") eq(temp.CameraKeepCharacterCentered, "1", "controller UI value back") eq(temp.test_cameraOverShoulder, nil, "offset gone") eq(console[2], "ActionCam off", "off")
-- outside turns with a controller
tick(2) centers = 0 facing = 1 tick(2) eq(centers, 0, "mouse player: left alone")
fire("GAME_PAD_ACTIVE_CHANGED", true) tick(1) eq(centers, 0, "nothing turned") facing = 2 tick(1) eq(centers, 1, "recentered once") tick(5) eq(centers, 1, "stays")
stick.x = 1 facing = 3 tick(1) stick.x = 0 tick(2) eq(centers, 1, "own turn ignored")
facing = nil tick(1) facing = 3
-- the client refuses zero, or refuses a setting
minimum.cameraYawMoveSpeed = 1 temp.cameraYawMoveSpeed = nil tick(0.6) eq(temp.cameraYawMoveSpeed, "1", "lowest accepted")
readonly.cameraTerrainTilt = true temp.cameraTerrainTilt = nil saved.cameraTerrainTilt = "5" tick(1) slash("status")
local said = table.concat(printed, "\n") assert(said:find("refused these settings: cameraTerrainTilt"), said) readonly.cameraTerrainTilt = nil
-- window from the D-pad
local w = WoWForeverAccessibilitySettings local down, up = w.scripts.OnGamePadButtonDown, w.scripts.OnGamePadButtonUp
slash("reset") down(w, "PADDDOWN") eq(w.propagate, false, "ours") down(w, "PADDDOWN") down(w, "PADDDOWN") down(w, "PADDRIGHT") eq(ns.Get("distance"), 16, "D-pad changes")
tick(1) assert(ns.Get("distance") > 18, "holding repeats") up(w, "PADDRIGHT") local d = ns.Get("distance") tick(1) eq(ns.Get("distance"), d, "stops")
down(w, "PAD3") eq(w.propagate, true, "other buttons pass") down(w, "PAD2") eq(w.shown, false, "B closes")
combat = true slash("") eq(w.shown, false, "not in combat") combat = false slash("") eq(w.shown, true, "opens") fire("PLAYER_REGEN_DISABLED") eq(w.shown, false, "combat closes")
-- unlock
slash("lock") eq(temp.cameraYawMoveSpeed, nil, "mouse back") eq(temp.GamePadTankTurnSpeed, nil, "stick back") eq(temp.CameraFollowPitchSpeed, "0.5", "controller UI value back") eq(overrides.HOME, nil, "keys back") eq(overrides.MOUSEWHEELUP, nil, "wheel back")
zoom = 5 tick(2) eq(zoom, 5, "free zoom") for name in pairs(temp) do assert(name:find("^Camera") or name:find("^SoftTarget") or name:find("^GamePadEmulate") or name == "instantQuestText" or name == "GamePadEnable", name) end
WoWForeverAccessibility_ToggleLock() eq(temp.cameraYawMoveSpeed, "1", "locked again")
-- reticle: settings, with and without the controller UI, and never the protected ones in combat
padUI = false tick(0.6) eq(temp.SoftTargetInteract, "3", "on for keys") eq(temp.SoftTargetNameplateInteract, "1", "nameplate") eq(temp.SoftTargetInteractArc, "1", "arc")
slash("lock") eq(temp.SoftTargetInteract, "3", "works unlocked") slash("lock")
combat = true slash("reticle") eq(temp.SoftTargetInteract, "3", "left alone in combat") eq(temp.SoftTargetNameplateInteract, nil, "released")
combat = false tick(0.6) eq(temp.SoftTargetInteract, nil, "released after combat")
padUI = true slash("reticle") eq(temp.SoftTargetInteract, nil, "the controller UI's own") eq(temp.SoftTargetNameplateInteract, "1", "nameplate again")
-- reticle: what it shows
local mark, say = WoWForeverAccessibilityReticle, WoWForeverAccessibilityPrompt
tick(0.2) eq(say.shown, false, "nobody") eq(mark.shown, false, "nobody")
npc = { name = "Marshal McBride", token = "nameplate2", near = false }
local other, his = { GetUnit = function() return "nameplate1" end }, { GetUnit = function() return "nameplate2" end } plates = { other, his }
tick(0.2) eq(say.shown, true, "prompt") eq(say.name.text, "Marshal McBride", "name") eq(say.hint.text, "Walk closer", "far") eq(mark.parent, his, "on the right one") eq(mark.shown, true, "marked")
npc.near = true tick(0.2) eq(say.hint.text, "Press <PAD3> to talk", "near")
npc.loot = true tick(0.2) eq(say.hint.text, "Press <PAD3> to loot", "loot") npc.loot = nil
npc.object = true tick(0.2) eq(say.hint.text, "Press <PAD3> to use", "object") npc.object = nil
padUI = false tick(0.2) assert(say.hint.text:find("Set a button for Interact"), say.hint.text) bindings.F = "INTERACTTARGET" tick(0.2) eq(say.hint.text, "Press <F> to talk", "key")
plates = {} tick(0.2) eq(mark.parent, say, "no nameplate: on the prompt") eq(say.shown, true, "still the name") plates = { his } tick(0.2) eq(mark.shown, true, "back")
QuestFrame = CreateFrame() tick(0.2) eq(say.shown, false, "quiet while talking") QuestFrame:Hide() tick(0.2) eq(say.shown, true, "after")
issecretvalue = function(v) return v == "hidden" end npc.name = "hidden" tick(0.2) eq(say.name.text, "hidden", "hidden name passed on unread") issecretvalue = nil
npc = nil tick(0.2) eq(say.shown, false, "gone") eq(mark.shown, false, "gone")
npc = { name = "X", token = "nameplate2", near = true } slash("reticle") tick(0.2) eq(say.shown, false, "off") eq(mark.shown, false, "off")
eq(WoWForeverAccessibilitySelect.attributes.type, "target", "select") eq(WoWForeverAccessibilitySelect.attributes.unit, "softinteract", "select who")

-- quest boards: no nameplate, so the game's own icon over them, and ours in brackets on the prompt
slash("reticle") tick(0.6) eq(temp.SoftTargetIconGameObject, "1", "icon over objects") eq(temp.SoftTargetLowPriorityIcons, "1", "also under a quest mark") eq(temp.SoftTargetWorldtextSize, "64", "large")
plates = {} npc = { name = "Wanted!", object = true, near = true } tick(0.2)
eq(say.name.text, "Wanted!", "board") eq(say.hint.text, "Press <F> to use", "board") eq(say.icon.shown, true, "icon") eq(mark.parent, say, "brackets on the prompt") eq(mark.shown, true, "brackets")
npc.noIcon = true tick(0.2) eq(mark.shown, false, "no icon, no brackets") npc.noIcon = nil
npc = { name = "Y", token = "nameplate2", near = true } plates = { his } tick(0.2) eq(mark.parent, his, "back on a person") eq(say.icon.shown, false, "no icon for people")
-- X without controller mode: only with a controller, and only if no key is set
bindings.F = nil tick(0.6) eq(overrides.PAD3, nil, "no controller") pads = { 1 } tick(0.6) eq(overrides.PAD3, "INTERACTTARGET", "X talks") eq(say.hint.text, "Press <PAD3> to talk", "says X")
bindings.F = "INTERACTTARGET" tick(0.6) eq(overrides.PAD3, "INTERACTTARGET", "a keyboard key is no button") bindings.F = nil combat = true bindings.PAD6 = "INTERACTTARGET" tick(0.6) eq(overrides.PAD3, "INTERACTTARGET", "kept in combat") combat = false tick(0.6) eq(overrides.PAD3, nil, "own button wins") eq(say.hint.text, "Press <PAD6> to talk", "says PAD6")
bindings.PAD6 = nil tick(0.6) padUI = true tick(0.6) eq(overrides.PAD3, nil, "controller mode has its own X")
-- the two switches: the controller, and the game's controller screen
padUI = false slash("") if not w.shown then slash("") end ns.Reset() for _ = 1, 30 do down(w, "PADDDOWN") end
local function rowText() for _, f in ipairs(frames) do if f.data and f.highlight.shown then return f.data.text and f.data.text() or f.data.label end end end
local function go(text) for _ = 1, 40 do if rowText():find(text, 1, true) then return end down(w, "PADDDOWN") end error("no row " .. text) end
go("Controller: On") eq(temp.GamePadEnable, "1", "controller on") down(w, "PAD1") eq(temp.GamePadEnable, "1", "asks first") assert(rowText():find("Press again")) down(w, "PADDDOWN") eq(rowText(), "Controller screen: Off", "apart") go("Controller: On")
down(w, "PAD1") down(w, "PAD1") eq(temp.GamePadEnable, "0", "controller off") eq(reloads, 0, "no reload") eq(overrides.PAD3, nil, "no X") eq(WoWForeverAccessibilityNotice ~= nil, true, "notice") eq(padUI, false, "screen untouched") tick(0.2) eq(WoWForeverAccessibilityNotice.shown, true, "says so")
WoWForeverAccessibilityNotice.scripts.OnClick() tick(0.2) eq(temp.GamePadEnable, "1", "back") eq(WoWForeverAccessibilityNotice.shown, false, "line gone") slash("controller off") eq(temp.GamePadEnable, "0", "typed") down(w, "PAD1") eq(temp.GamePadEnable, "1", "one press turns it on")
go("Controller screen: Off") down(w, "PAD1") eq(kept.InputDeviceInterfaceStyle, "1", "mode on") eq(reloads, 1, "reloaded")
eq(ns.ControllerUI(), true, "is on") eq(ns.Get("screenBefore"), false, "remembered") combat = true down(w, "PAD1") eq(reloads, 1, "not in combat") combat = false down(w, "PAD1") eq(padUI, false, "off again") eq(reloads, 2, "reloaded") eq(ns.Get("screenBefore"), nil, "as it was") eq(temp.GamePadEnable, "1", "controller still on") down(w, "PAD1") eq(padUI, true, "on") reloads = 1

-- the whole addon off and on: everything the game had comes back
padUI = true plates, npc = { his }, { name = "Y", token = "nameplate2", near = true } ns.Set("shoulder", 2) zoom = 30 tick(1) eq(saved.autoLootDefault, "1", "auto loot on")
combat = true slash("off") eq(ns.Get("on"), true, "not in combat") combat = false
if not w.shown then slash("") end for _ = 1, 40 do down(w, "PADDDOWN") if rowText():find("whole addon off") then break end end
down(w, "PAD1") eq(ns.Get("on"), true, "asks first") down(w, "PADDUP") down(w, "PADDDOWN") down(w, "PAD1") eq(ns.Get("on"), true, "asks again after moving away")
down(w, "PAD1") eq(ns.Get("on"), false, "off") eq(reloads, 2, "reload, for controller mode") eq(padUI, false, "controller mode back") eq(saved.autoLootDefault, "0", "auto loot back")
eq(next(temp), nil, "no setting held") eq(next(overrides), nil, "no key held") eq(console[#console], "ActionCam off", "ActionCam off") eq(zoom, ns.Get("zoomBefore"), "distance back")
zoom = 9 tick(2) eq(next(temp), nil, "stays off") eq(next(overrides), nil, "stays off") eq(zoom, 9, "free zoom") eq(say.shown, false, "no prompt") eq(saved.autoLootDefault, "0", "stays off")
down(w, "PAD1") eq(ns.Get("on"), true, "on") eq(padUI, true, "controller mode again") eq(reloads, 3, "reload") eq(saved.autoLootDefault, "1", "auto loot again") eq(temp.cameraYawMoveSpeed, "1", "camera again") eq(ns.Get("zoomBefore"), 9, "new distance noted")
-- logging out or reloading leaves nothing either, and a ticked addon keeps controller mode
fire("PLAYER_LOGOUT") eq(saved.autoLootDefault, "0", "logout: auto loot") eq(temp.cameraYawMoveSpeed, nil, "logout: camera") eq(temp.CameraFollowPitchSpeed, "0.5", "logout: the controller UI's own") eq(padUI, true, "logout: mode kept")
tick(2) eq(temp.cameraYawMoveSpeed, nil, "nothing put back after")
fire("PLAYER_ENTERING_WORLD") eq(temp.cameraYawMoveSpeed, "1", "next login") eq(saved.autoLootDefault, "1", "next login")
-- unticked in the AddOns list: controller mode goes too
addonState = 0 fire("PLAYER_LOGOUT") eq(padUI, false, "unticked: mode back") eq(next(temp), nil, "unticked: nothing held") eq(saved.autoLootDefault, "0", "unticked: auto loot") addonState = 2
-- auto loot turned off in the game's options is the player's choice
fire("PLAYER_ENTERING_WORLD") eq(saved.autoLootDefault, "1", "held") saved.autoLootDefault = "0" tick(1) eq(ns.Get("autoLoot"), false, "noticed") tick(1) eq(saved.autoLootDefault, "0", "respected")
fire("PLAYER_LOGOUT") eq(saved.autoLootDefault, "0", "and kept")
-- someone who always had it on keeps it
saved.autoLootDefault = "1" fire("PLAYER_ENTERING_WORLD") ns.Set("autoLoot", true) fire("PLAYER_LOGOUT") eq(saved.autoLootDefault, "1", "was on before")
-- coming from 0.4.0, which didn't note it
WoWForeverAccessibilityDB = { seenButtons = true, seenWindow = true } fire("ADDON_LOADED", "WoWForeverAccessibility") fire("PLAYER_ENTERING_WORLD") fire("PLAYER_LOGOUT") eq(saved.autoLootDefault, "0", "0.4.0 left it on")
