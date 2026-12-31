local function eq(a, b, what) if a ~= b then error(("%s: got %s, wanted %s"):format(what, tostring(a), tostring(b)), 2) end end
local slash = SlashCmdList.LOCKEDCAM
-- login
fire("ADDON_LOADED", "Other") fire("ADDON_LOADED", "LockedCam") fire("PLAYER_ENTERING_WORLD")
eq(temp.cameraYawMoveSpeed, "0", "mouse stopped") eq(temp.GamePadCameraYawSpeed, "0", "stick stopped")
eq(temp.cameraSmoothStyle, "2", "always follow") eq(temp.GamePadTankTurnSpeed, "1", "stick turns")
eq(temp.CameraKeepCharacterCentered, nil, "no offset: untouched") eq(#console, 0, "no ActionCam")
eq(saved.cameraYawMoveSpeed, "180", "saved untouched") eq(LockedCamWindow.shown, true, "first login shows window")
eq(LockedCamDB.seenWindow, true, "only once")
-- keys
eq(overrides.MOUSEWHEELUP, "LockedCamKeySink", "wheel") eq(overrides.HOME, "LockedCamKeySink", "view key") eq(overrides.W, nil, "W free")
local n = bindCalls fire("UPDATE_BINDINGS") eq(bindCalls, n, "no rebinding loop")
bindings.END = "CAMERAZOOMOUT" combat = true fire("UPDATE_BINDINGS") eq(overrides.END, nil, "not in combat")
combat = false fire("PLAYER_REGEN_ENABLED") eq(overrides.END, "LockedCamKeySink", "after combat")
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
local w = LockedCamWindow local down, up = w.scripts.OnGamePadButtonDown, w.scripts.OnGamePadButtonUp
slash("reset") down(w, "PADDDOWN") eq(w.propagate, false, "ours") down(w, "PADDRIGHT") eq(ns.Get("distance"), 16, "D-pad changes")
tick(1) assert(ns.Get("distance") > 18, "holding repeats") up(w, "PADDRIGHT") local d = ns.Get("distance") tick(1) eq(ns.Get("distance"), d, "stops")
down(w, "PAD3") eq(w.propagate, true, "other buttons pass") down(w, "PAD2") eq(w.shown, false, "B closes")
combat = true slash("") eq(w.shown, false, "not in combat") combat = false slash("") eq(w.shown, true, "opens") fire("PLAYER_REGEN_DISABLED") eq(w.shown, false, "combat closes")
-- unlock
slash("off") eq(temp.cameraYawMoveSpeed, nil, "mouse back") eq(temp.GamePadTankTurnSpeed, nil, "stick back") eq(temp.CameraFollowPitchSpeed, "0.5", "controller UI value back") eq(next(overrides), nil, "keys back")
zoom = 5 tick(2) eq(zoom, 5, "free zoom") for name in pairs(temp) do assert(name:find("^Camera"), name) end
LockedCam_ToggleLock() eq(temp.cameraYawMoveSpeed, "1", "locked again")
