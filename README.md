# WoW Forever Accessibility

One addon for playing World of Warcraft: Forever with one stick, A, B, X, Y, LB, RB and a D-pad, one press at a time. No right stick, triggers, mouse or held button combinations.

- **Camera lock**: the camera stays behind you, and the stick turns you both.
- **Marker**: brackets show who you're facing, and X talks to them.
- **Y button**: more abilities in a fight, and a big menu outside one.

**Status:** version 0.5.0. It loads in the game and finds what you are facing. The rest has passed simulated tests only.

## Install
1. Close the game.
2. If `World of Warcraft\_forever_\Interface\AddOns\` has a `LockedCam` or `OneStick` folder, delete it. This addon replaces both.
3. Put the addon in that `AddOns` folder in one of these ways:
   - **With git:** run `git clone https://github.com/bl1tzkr13g/WoWForeverAccessibility.git` inside `AddOns`. Later, `git pull` inside the new folder updates it.
   - **With GitHub's Download ZIP:** unzip it into `AddOns` and rename the folder from `WoWForeverAccessibility-main` to `WoWForeverAccessibility`. The game ignores the addon if the name doesn't match.
4. Check that you have `AddOns\WoWForeverAccessibility\WoWForeverAccessibility.toc`, with no second folder in between.
5. Start the game. The settings window opens the first time you log in. B closes it.
6. In that window, choose **Turn on controller mode**. The game reloads. The Y button needs this. It is the same as Options > Gameplay > Gamepad > Enable Gamepad UI.

Settings from the older separate addons aren't carried over.

## What each button does

| Button | Playing | In game windows |
|---|---|---|
| Stick | Move, and turn you and the camera | |
| X | Talk, loot, use, or attack what's in front of you | Depends on the window |
| RB | Target the next enemy | Next tab |
| LB | Target the next friendly player or character | Previous tab |
| D-pad | Your 4 abilities on this page | Move around |
| A | Jump | Choose |
| B | Stop casting, or clear the target | Close |
| **Y, in combat** | **Next ability page** (3 pages, 12 abilities) | |
| **Y, out of combat** | **The menu** | Depends on the window |

Only Y is changed. The rest are the game's own controls.

In the menu, up/down chooses, A opens, B or Y closes, and left/right changes the ability page. It has auto-run, put the camera behind me, bags, quest log, map, character, spellbook, talents, professions, collections, target myself, follow my target, my target's options (trade, invite), moving to an open window, these settings, and the game menu.

## Setting up abilities
1. Choose the page to fill: press Y, then left/right, then B.
2. Press Y, choose Spellbook, and move to a spell. Press X, then the D-pad direction to put it on.
3. Put the abilities used most on page 1. In combat, Y goes 1, 2, 3 and round again.

## Talking to NPCs
1. Turn or walk until the NPC is in front of you. There is nothing to aim: the game picks someone in front of you, up to 20 yards away.
2. Corner brackets appear at their head, and their name appears on screen. Grey means walk closer, gold means close enough.
3. Press the button shown (X). To use a keyboard key instead, set one for the game's "Interact With Target" (Options > Controls).

**Quest boards, mailboxes and other objects** work the same way, but the game doesn't tell addons where objects are on screen, so the brackets can't go around them. Instead, the game's own icon shows large over the object, and the brackets go around an icon beside its name.

If two NPCs stand together, turn a little until the right name shows. Where the game hides nameplates from addons, such as some dungeons, people are shown the way objects are.

To select someone without talking to them, set a key for "Accessibility: select who I'm facing" (Options > Key Bindings > AddOns), or put a macro on your action bar with the text `/click WoWForeverAccessibilitySelect`.

## Settings
Open them from the Y menu, with `/access`, from the addon menu at the minimap, or with a key (Options > Key Bindings > AddOns). Up/down chooses, left/right changes, A presses, B closes.

- **Turn on controller mode**: needed for the Y button. To turn it off again, use the game's Options > Gameplay > Gamepad.
- **Lock camera behind me**: on or off.
- **Distance**: 3 to 39 yards.
- **Pitch**: 0 (level) to 45 degrees (looking down). The camera eases to it as you walk.
- **Shoulder offset**: up to 6 yards left or right. The game uses only a tenth of it while you're mounted. Close up, a large offset can put you off screen.
- **Left stick turns me**: left/right turns you and the camera together. Off, the stick works as the game has it.
- **Turning speed**: how fast that turn is.
- **Mark who I'm facing** and **Marker size**: the brackets and name. They work with the camera lock on or off.
- **Y: menu and ability pages**: off gives Y back to the game.
- **Show what Y does**: the text on screen. It can be dragged.

## Turning it off

**Turn the whole addon off** in the settings (press it twice), or type `/access off`. Everything goes back to how it was: camera, camera distance, stick turning, keys, X and Y, the marker, and Auto Loot. If the addon turned on controller mode, that goes back too, which reloads the game. `/access on` brings it all back.

**Unticking it in the game's AddOns list** also works, because the addon puts settings back every time you log out or reload. Two things can stay:
- **Controller mode**, if you untick the addon on the character select screen, where it can't run. Turn it off in Options > Gameplay > Gamepad, or use `/access off` first.
- **Camera distance**. Scroll the mouse wheel to change it, or use `/access off` first.

If the game crashes, the settings are put back at the next normal logout with the addon on.

## Good to know
- While the addon is on, the game's Auto Loot is on too, so one press of X takes everything. **Auto Loot** in the settings turns that off.
- With the camera lock on, dragging with a mouse button no longer turns the camera or your character. Clicking still works.
- With "Left stick turns me" on, the stick doesn't sidestep.
- The camera still moves in when a wall is behind you.
- The menu and settings don't open in combat. `/access distance 20`, `pitch 20`, `shoulder 1.5` and `turn 0.8` do work.
- A window opened during combat may not get Y until the fight ends.
- `/access lock` turns only the camera lock on or off.
- A shoulder offset uses the game's experimental camera, so the addon closes the game's warning window about it.
- Typing in chat still needs a keyboard or voice typing.
- If LT and RT buttons are added later, holding them reaches 8 more abilities each on every page.
- `/access status` prints what the game accepted and what the buttons do, for reporting a problem.

## For developers

The `tests` folder isn't loaded by the game. To run the tests:

```
pip install lupa
python3 tests/run.py
```
