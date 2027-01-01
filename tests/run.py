"""Runs the addon in Lua 5.1 against a small stand-in for the game.
Usage: python3 tests/run.py [<BlizzardInterfaceResources checkout>] [<wow-ui-source checkout>] (both on the forever branch)
With those, also checks that the settings, functions and commands the addon uses exist in the game."""
import pathlib, re, sys
import lupa.lua51 as lupa
here = pathlib.Path(__file__).parent
NAME = "WoWForeverAccessibility"
root = here.parent
files = [l.strip() for l in (root / f"{NAME}.toc").read_text().splitlines() if l.strip().endswith(".lua")]
src = {f: (root / f).read_text() for f in files}
seen = set()
for checks in ("checks_camera.lua", "checks_buttons.lua", "checks_quest.lua"):   # each in a fresh game
    lua = lupa.LuaRuntime()
    g = lua.globals()
    lua.execute((here / "stub.lua").read_text())
    g.ns = lua.table()
    load = lua.eval("function(s, n) return assert(loadstring(s, n)) end")
    for f in files:
        load(src[f], "@" + f)(NAME, g.ns)
    load((here / checks).read_text(), "@" + checks)()
    seen |= {str(k) for k in g.seenCVars.keys()}
    print(checks, "passed")
code = "".join(src.values())
if len(sys.argv) > 1:
    res = pathlib.Path(sys.argv[1]) / "Resources"
    cvars = {c.lower() for c in re.findall(r'\["([^"]+)"\]', (res / "CVars.lua").read_text())}
    api = set(re.findall(r'"([^"]+)"', (res / "GlobalAPI.lua").read_text()))
    missing = [c for c in seen | {"autoLootDefault", "InputDeviceInterfaceStyle", "GamePadEnable", "GamePadEmulateCtrl", "GamePadEmulateShift"} if c.lower() not in cvars]
    assert not missing, missing
    calls = """C_CVar.GetCVar C_CVar.SetCVar C_CVar.SetTempCVar C_CVar.RemoveTempCVar GetBindingAction GetBindingKey GetBindingText
        SetOverrideBindingClick ClearOverrideBindings InCombatLockdown GetCameraZoom CameraZoomIn CameraZoomOut CenterCamera GetPlayerFacing
        C_GamePad.GetDeviceMappedState C_GamePad.GetActiveDeviceID UnitInVehicle ConsoleExec C_Timer.After issecretvalue hooksecurefunc
        C_NamePlate.GetNamePlateForUnit C_NamePlate.GetNamePlates UnitExists UnitName UnitIsUnit UnitIsGameObject UnitIsInInteractRange
        UnitHasLootInteraction IsKeyDown SetUnitCursorTexture SetOverrideBinding C_GamePad.GetAllDeviceIDs C_UI.Reload C_AddOns.IsAddOnLoaded C_AddOns.GetAddOnEnableState
        C_ActionBar.HasAction C_ActionBar.GetActionTexture C_ActionBar.GetActionText C_ActionBar.GetActionDisplayCount C_ActionBar.GetActionCooldownDuration
        GetActionInfo C_Spell.GetSpellName C_Item.GetItemNameByID C_GamePad.ButtonBindingToIndex GetRealmName C_ActionBar.GetActionBarPage
        C_ActionBar.HasBonusActionBar C_ActionBar.GetBonusBarIndex C_ActionBar.HasVehicleActionBar C_ActionBar.GetVehicleBarIndex C_ActionBar.HasOverrideActionBar
        C_ActionBar.GetOverrideBarIndex C_ActionBar.HasTempShapeshiftActionBar C_ActionBar.GetTempShapeshiftBarIndex GetQuestID QuestGetAutoAccept""".split()
    for c in calls: assert c.split(".")[-1] in code, c
    print(len(seen) + 1, "settings exist in the game; functions missing:", sorted(set(calls) - api))
if len(sys.argv) > 2:
    ui = pathlib.Path(sys.argv[2]) / "Interface" / "AddOns"
    bindings = "".join(p.read_text() for p in (ui / "Blizzard_FrameXML/Bindings_Camelot.xml", ui / "Blizzard_GroupFinder_VanillaStyle/Bindings.xml", ui / "Blizzard_Gamepad/Bindings.xml", root / "Bindings.xml"))
    commands = re.findall(r'^\t\{ ".*?", (?:"[A-Z_]+", )?"([A-Z0-9_]+)"', src["Buttons.lua"], re.M) + re.findall(r'SetBinding\(true, "\w+", "(\w+)"\)', src["Buttons.lua"])
    commands.remove("BLIZZARD_STORE")   # a label: the shop has no command, so its button is pressed
    missing = [c for c in commands if f'name="{c}"' not in bindings]
    assert len(commands) > 10 and not missing, missing
    micro = (ui / "Blizzard_MicroMenu/Mainline/MainMenuBarMicroButtons.xml").read_text()
    order = (ui / "Blizzard_MicroMenu/Camelot/MicroMenuContainerOverrides.lua").read_text()
    strings = (res / "GlobalStrings/enUS.lua").read_text()
    atlases = (res / "AtlasInfo.lua").read_text().lower()
    small = re.findall(r'^\t\{ "(\w+MicroButton)", "(\w+)", "([^"]+)"', src["Buttons.lua"], re.M)
    assert len(small) == 11
    for button, text, command in small:
        part = micro.split(f'<Button name="{button}"')[1].split("</Button>")[0]
        assert command.startswith("CLICK") or f'"commandName" value="{command}"' in part, button
        assert f"({button}" in order and f"\n{text} = " in strings, button
    for atlas in re.findall(r'"((?:gamepad-radial|gamepad-xbox1|UI-HUD)-[\w-]+)"', src["Buttons.lua"] + src["Quest.lua"]):
        assert f'"{atlas.lower()}"' in atlases, atlas
    quest = (ui / "Blizzard_UIPanels_Game/Mainline/QuestFrame.xml").read_text() + (ui / "Blizzard_UIPanels_Game/Mainline/QuestFrame.lua").read_text()
    for name in set(re.findall(r"\bQuest(?:Frame|Detail|Reward|Progress|Greeting)\w*(?:Button|Panel|ScrollFrame)\b", src["Quest.lua"])):
        assert name in quest, name
    page = (ui / "Blizzard_GamepadActionBars/PageUnit.lua").read_text()
    for name in ("LeftCenteredAnchor", "RightCenteredAnchor", "BottomCenteredAnchor"): assert f"pageUnit.{name}.Bar" in page and name in src["Buttons.lua"]
    assert 'SetParentKey("ChangePageButton")' in page and "PageUnitMixin:GetCurrentPage()" in page
    assert "PageUnit.actionBars.topBar.Right.ActionButton2" in (ui / "Blizzard_GamepadActionBars/MainActionBarFrame.lua").read_text()
    assert "InputBindingManager:IsOnlyCoreBindingSetActive()" in (ui / "Blizzard_GamepadSharedUtility/InputBindingStack/InputBindingManager.lua").read_text()
    env = (ui / "Blizzard_RestrictedAddOnEnvironment/RestrictedEnvironment.lua").read_text()
    for name in "GetGamePadState GetActionBarPage HasBonusActionBar GetBonusBarIndex HasVehicleActionBar GetVehicleBarIndex HasOverrideActionBar GetOverrideBarIndex HasTempShapeshiftActionBar GetTempShapeshiftBarIndex".split():
        assert f"ENV.{name}" in env and f"{name}()" in src["Wheel.lua"], name
    popups = "".join(q.read_text() for q in (ui / "Blizzard_StaticPopup_Game").rglob("GameDialogDefs.lua"))
    for name in re.findall(r"\b([A-Z_]{5,}) = [\d.]+,", src["Buttons.lua"].split("local ANSWERABLE = {")[1].split("}")[0]):
        assert f'StaticPopupDialogs["{name}"]' in popups, name
    assert "self.visiblePopups" in (ui / "Blizzard_StaticPopup/StaticPopupGamepad.lua").read_text() and "GameDialogMixin:GetButton2()" in (ui / "Blizzard_StaticPopup_Game/GameDialog.lua").read_text()
    print(len(commands), "menu commands and the action bar parts exist in the game")
