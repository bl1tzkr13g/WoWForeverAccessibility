# WoW Forever Accessibility

Addons that make World of Warcraft: Forever easier to play for disabled players.

## LockedCam

Locks the camera behind your character, for players who can't work a second joystick or the mouse to keep the view in place. Distance, pitch and over-the-shoulder offset are adjustable. It also puts a marker on whoever you're facing, so you can talk to quest NPCs with one button and no aiming.

**Status:** version 0.2.0 has passed simulated tests only. It has not been tried in the game yet.

To install, download this repository and copy the `LockedCam` folder into `World of Warcraft\_forever_\Interface\AddOns\`. See [LockedCam/README.md](LockedCam/README.md) for the settings.

## OneStick

Makes the game's controller mode playable with one stick, A, B, X, Y, LB, RB and a D-pad: Y reaches more abilities in combat and opens a large menu out of combat. It has passed simulated tests only. See [OneStick/README.md](OneStick/README.md) for the button guide and setup.

## Running the tests

```
pip install lupa
python3 tests/run.py LockedCam
python3 tests/onestick/run.py
```
