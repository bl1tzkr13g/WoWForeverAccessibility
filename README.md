# WoW Forever Accessibility

One addon for playing World of Warcraft: Forever with one stick, A, B, X, Y, LB, RB and a D-pad, one press at a time. No right stick, triggers, mouse or held button combinations.

- **Camera lock**: the camera stays behind you, and the stick turns you both.
- **Marker**: brackets show who you're facing, and X talks to them.
- **Action wheels**: Y opens a wheel with places 1 to 6 of your action bar, and D-pad right opens one with 7 to =. Point the stick, then press again. They work in a fight.
- **Menu**: press Y twice outside a fight for bags, quests, map and more.

**Status:** version 0.8.0. It loads in the game and finds what you are facing. The rest has passed simulated tests only.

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
| D-pad up, down, left | Your abilities on this D-pad page | Move around |
| A | Jump | Choose |
| B | Stop casting, or clear the target | Close |
| **Y** | **The first action wheel** (1 to 6) | Depends on the window |
| **D-pad right** | **The second action wheel** (7 to =) | Move right |
| **Y again, out of combat** | **The menu** | |

Only Y and D-pad right are changed, plus other buttons while the wheel or menu is open. The rest are the game's own controls.

## The action wheels
The wheels show the 12 places of the normal action bar, the one with 1 2 3 4 5 6 7 8 9 0 - =. They fill themselves from it and follow every change, so there is nothing to set up. The first place is at the top and the rest go round clockwise. Stealth, forms and vehicles that have a bar of their own show that bar.

1. Press Y (1 to 6) or D-pad right (7 to =). The wheel opens and the stick stops moving you.
2. Point the stick at an action. It lights up and its name shows in the middle. You can let go of the stick: the choice stays.
3. Press the same button or A to use it. The wheel closes and the stick moves you again.

Nothing has to be held. B closes the wheel without using anything. Pressing the other wheel's button switches to that wheel. X changes the D-pad page. If nothing is chosen, a second press closes the wheel, and with Y, outside a fight, it opens the menu.

If you press Y while running, the stick is already pointing at something, so let go of it first if you want the menu.

**If letting go of the stick in a fight loses the choice**, keep pointing while you press the button. That way doesn't depend on a game setting the addon couldn't test.

**To use another button for the second wheel**, change **Second wheel (7 to =)** in the settings: any D-pad direction, LB, RB or none. That button then stops doing what it did before.

### The other way: each button carries one action
Turn on **Press uses one action, hold to change** in the settings, and both wheel buttons work like this instead:

- **Short press:** uses the action the button carries. The screen shows which one that is.
- **Hold:** opens the wheel. It stays open after you let go.
- **Then point and press the button again:** puts that action on the button, without using it. A does the same, and B cancels.

It works in a fight too, and each character keeps its own two actions. With nothing chosen, a second Y opens the menu outside a fight, so the menu is: hold Y, let go, press Y.

**How long to hold** sets where a press ends and a hold begins, from 0.2 to 2 seconds. A short press is used when you let go of the button, not when you push it down.

## The menu

In the menu, up/down chooses, A opens, B or Y closes, and left/right changes the ability page. It has auto-run, put the camera behind me, bags, quest log, map, character, spellbook, talents, professions, collections, target myself, follow my target, my target's options (trade, invite), moving to an open window, these settings, and the game menu.

## Setting up abilities
**The wheels** use the normal action bar. The game hides that bar in controller mode and keeps the D-pad's abilities separate, so to change what's on the wheels:
1. Turn controller mode off (Options > Gameplay > Gamepad).
2. Drag spells and items onto the bar with a mouse, as usual.
3. Turn controller mode on again in `/access`.

**The D-pad** has its own 3 pages, for a few extra abilities:
1. Choose the page: open the menu (Y twice), then left/right, then B.
2. Open the menu again, choose Spellbook, and move to a spell. Press X, then the D-pad direction to put it on. Skip the direction that opens the second wheel.

## Talking to NPCs
1. Turn or walk until the NPC is in front of you. There is nothing to aim: the game picks someone in front of you, up to 20 yards away.
2. Corner brackets appear at their head, and their name appears on screen. Grey means walk closer, gold means close enough.
3. Press the button shown (X). To use a keyboard key instead, set one for the game's "Interact With Target" (Options > Controls).

**Quest boards, mailboxes and other objects** work the same way, but the game doesn't tell addons where objects are on screen, so the brackets can't go around them. Instead, the game's own icon shows large over the object, and the brackets go around an icon beside its name.

If two NPCs stand together, turn a little until the right name shows. Where the game hides nameplates from addons, such as some dungeons, people are shown the way objects are.

To select someone without talking to them, set a key for "Accessibility: select who I'm facing" (Options > Key Bindings > AddOns), or put a macro on your action bar with the text `/click WoWForeverAccessibilitySelect`.

## Settings
Open them from the menu (Y twice), with `/access`, from the addon menu at the minimap, or with a key (Options > Key Bindings > AddOns). Up/down chooses, left/right changes, A presses, B closes.

- **Turn on controller mode**: needed for the Y button. To turn it off again, use the game's Options > Gameplay > Gamepad.
- **Lock camera behind me**: on or off.
- **Distance**: 3 to 39 yards.
- **Pitch**: 0 (level) to 45 degrees (looking down). The camera eases to it as you walk.
- **Shoulder offset**: up to 6 yards left or right. The game uses only a tenth of it while you're mounted. Close up, a large offset can put you off screen.
- **Left stick turns me**: left/right turns you and the camera together. Off, the stick works as the game has it.
- **Turning speed**: how fast that turn is.
- **Mark who I'm facing** and **Marker size**: the brackets and name. They work with the camera lock on or off.
- **Y button and wheels**: off gives Y and the second button back to the game.
- **Action wheels**: off, Y opens the menu at once, and in a fight it goes to the next D-pad page.
- **Second wheel (7 to =)**: which button opens it.
- **Press uses one action, hold to change** and **How long to hold**: the other way to use the wheel, described above.
- **Show what Y does**: the text about Y and the wheels on screen. It can be dragged.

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
- With the hold setting on, the game sees a held Y as the Alt key and the second wheel button as Shift. A macro with `[mod:alt]` or `[mod:shift]` may notice.
- You can't walk with the stick while the wheel is open, because the stick is pointing.
- Typing in chat still needs a keyboard or voice typing.
- If LT and RT buttons are added later, holding them reaches 8 more abilities each on every page.
- `/access status` prints what the game accepted and what the buttons do, for reporting a problem.

## For developers

The `tests` folder isn't loaded by the game. To run the tests:

```
pip install lupa
python3 tests/run.py
```
