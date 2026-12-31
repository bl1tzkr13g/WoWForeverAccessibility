# OneStick (WoW: Forever)

Play with one stick, A, B, X, Y, LB, RB and a D-pad, one press at a time. The game's controller mode normally also needs a right stick (for its menu wheel) and LT/RT or held LB+RB (for more abilities). OneStick replaces those with Y.

**Status:** version 0.1.0 has passed simulated tests only. It has not been tried in the game yet.

## What each button does

| Button | Playing | In game windows |
|---|---|---|
| Stick | Move. With LockedCam, left/right turns you and the camera | |
| X | Talk, loot, use, or attack what's in front of you | Depends on the window |
| RB | Target the next enemy | Next tab |
| LB | Target the next friendly player or character | Previous tab |
| D-pad | Your 4 abilities on this page | Move around |
| A | Jump | Choose |
| B | Stop casting, or clear the target | Close |
| **Y, in combat** | **Next ability page** (3 pages, 12 abilities) | |
| **Y, out of combat** | **OneStick menu** | Depends on the window |

Only Y is changed. The rest are the game's own controls.

In the OneStick menu, up/down chooses, A opens, B or Y closes, and left/right changes the ability page. It has auto-run, bags, quest log, map, character, spellbook, talents, professions, collections, target myself, follow my target, my target's options (trade, invite), moving to an open window, and the game menu. With LockedCam installed it also has the camera settings.

## Install
1. Close the game.
2. Copy the `OneStick` folder into `World of Warcraft\_forever_\Interface\AddOns\`, next to `LockedCam`.
3. In the game, turn on Options > Gameplay > Gamepad > Enable Gamepad UI.

## Setting up abilities
1. Choose the page to fill: press Y, then left/right, then B.
2. Press Y, choose Spellbook, and move to a spell. Press X, then the D-pad direction to put it on.
3. Put the abilities used most on page 1. In combat, Y goes 1, 2, 3 and round again.

## Good to know
- The first time it runs, OneStick turns on the game's Auto Loot, so one press of X takes everything. Options > Controls turns it off.
- The menu doesn't open in combat, where Y changes the page instead.
- Y no longer opens your target's options directly. They are in the menu.
- Typing in chat still needs a keyboard or voice typing.
- A window opened during combat may not get Y until the fight ends.
- If LT and RT buttons are added later, holding them reaches 8 more abilities each on every page, with no change to OneStick.
- `/onestick reminder` hides or shows the text on screen, which can be dragged. `/onestick status` prints what the buttons do, for reporting a problem.
