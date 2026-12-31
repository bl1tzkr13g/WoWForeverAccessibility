"""Runs the addon in Lua 5.1 against a small stand-in for the game's API.
Usage: python3 run.py <addon folder> [<BlizzardInterfaceResources checkout, forever branch>]"""
import pathlib, re, sys
import lupa.lua51 as lupa
root = pathlib.Path(sys.argv[1])
lua = lupa.LuaRuntime()
g = lua.globals()
lua.execute((pathlib.Path(__file__).parent / "stub.lua").read_text())
ns = lua.table()
for f in ("Core.lua", "Window.lua"):
    fn, err = lua.eval("function(s,n) return loadstring(s,n) end")((root / f).read_text(), "@" + f), None
    assert fn and not isinstance(fn, tuple), fn
    fn("LockedCam", ns)
g.ns = ns
lua.execute((pathlib.Path(__file__).parent / "checks.lua").read_text())
src = (root / "Core.lua").read_text() + (root / "Window.lua").read_text()
if len(sys.argv) > 2:
    res = pathlib.Path(sys.argv[2]) / "Resources"
    cvars = {c.lower() for c in re.findall(r'\["([^"]+)"\]', (res / "CVars.lua").read_text())}
    api = set(re.findall(r'"([^"]+)"', (res / "GlobalAPI.lua").read_text()))
    used = {str(k) for k in g.seenCVars.keys()}
    missing = [c for c in used if c.lower() not in cvars]
    assert not missing, missing
    calls = {"C_CVar.GetCVar","C_CVar.SetTempCVar","C_CVar.RemoveTempCVar","GetBindingAction","GetBindingKey","SetOverrideBindingClick","ClearOverrideBindings","InCombatLockdown","GetCameraZoom","CameraZoomIn","CameraZoomOut","CenterCamera","GetPlayerFacing","C_GamePad.GetDeviceMappedState","C_GamePad.GetActiveDeviceID","UnitInVehicle","ConsoleExec","C_Timer.After","issecretvalue","hooksecurefunc"}
    for c in calls: assert c.split(".")[-1] in src, c
    print(len(used), "settings exist on the Forever client; API missing:", sorted(calls - api))
