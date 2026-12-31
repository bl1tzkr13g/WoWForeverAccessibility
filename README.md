# WoW Forever Accessibility

An addon that makes World of Warcraft: Forever playable with one stick and a few buttons, for disabled players who can't use a second joystick, triggers or a mouse.

- **Camera lock**: the camera stays behind the character. Distance, pitch and over-the-shoulder offset are adjustable.
- **Marker**: shows which NPC the character is facing, so one button talks to them with no aiming.
- **Y button**: reaches more abilities in combat, and opens a large menu out of combat.

**Status:** version 0.3.0 has passed simulated tests only. It has not been tried in the game yet.

To install, download this repository and copy the `WoWForeverAccessibility` folder into `World of Warcraft\_forever_\Interface\AddOns\`. If you have the older `LockedCam` or `OneStick` folders there, delete them. See the [guide](WoWForeverAccessibility/README.md) for the buttons, setup and settings.

## Running the tests

```
pip install lupa
python3 tests/run.py
```
