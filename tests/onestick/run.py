"""Runs OneStick in Lua 5.1 against a small stand-in for the game.
Usage: python3 tests/onestick/run.py [<wow-ui-source checkout, forever branch>]
With the game's UI source, also checks that the names the addon relies on exist there."""
import pathlib, re, sys
import lupa.lua51 as lupa
here = pathlib.Path(__file__).parent
source = (here.parent.parent / "OneStick" / "Core.lua").read_text()
lua = lupa.LuaRuntime()
lua.execute((here / "stub.lua").read_text())
chunk = lua.eval("function(s) return assert(loadstring(s, '@OneStick/Core.lua')) end")(source)
chunk("OneStick")
lua.execute((here / "checks.lua").read_text())
print("simulated game: passed")
if len(sys.argv) > 1:
    ui = pathlib.Path(sys.argv[1]) / "Interface" / "AddOns"
    bindings = (ui / "Blizzard_FrameXML/Bindings_Camelot.xml").read_text() + (ui / "Blizzard_Gamepad/Bindings.xml").read_text()
    commands = re.findall(r'^\t\{ ".*", "([A-Z0-9_]+)" \}', source, re.M)
    assert len(commands) > 10
    missing = [c for c in commands if not c.startswith("LOCKEDCAM") and f'name="{c}"' not in bindings]
    assert not missing, missing
    page = (ui / "Blizzard_GamepadActionBars/PageUnit.lua").read_text()
    main = (ui / "Blizzard_GamepadActionBars/MainActionBarFrame.lua").read_text()
    stack = (ui / "Blizzard_GamepadSharedUtility/InputBindingStack/InputBindingManager.lua").read_text()
    assert 'SetParentKey("ChangePageButton")' in page and "PageUnitMixin:GetCurrentPage()" in page
    assert "PageUnit.actionBars.topBar.Right.ActionButton2" in main
    assert "InputBindingManager:IsOnlyCoreBindingSetActive()" in stack
    print(len(commands), "commands and the action bar parts exist in the game's UI source")
