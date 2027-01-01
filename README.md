# WoW Forever Accessibility

One addon for playing World of Warcraft: Forever with one stick, A, B, X, Y, LB, RB, the Menu button and a D-pad, one press at a time. No right stick, triggers, mouse or held button combinations.

- **Camera lock**: the camera stays behind you, and the stick turns you both.
- **Marker**: brackets show who you're facing, and X talks to them.
- **D-pad**: four action buttons filled from your action bar. A press uses the action, a hold opens a wheel to change it. They work in a fight.
- **Menu**: press the Menu button (three lines) outside a fight for the game's own row of buttons, bags, map, these settings and more.
- **A selects, B closes**: in the menu, the wheels, the settings and the game's windows and popups.

**Status:** version 0.13.0. It loads in the game and finds what you are facing. The rest has passed simulated tests only.

## Install
1. Close the game.
2. If `World of Warcraft\_forever_\Interface\AddOns\` has a `LockedCam` or `OneStick` folder, delete it. This addon replaces both.
3. Put the addon in that `AddOns` folder in one of these ways:
   - **With git:** run `git clone https://github.com/bl1tzkr13g/WoWForeverAccessibility.git` inside `AddOns`. Later, `git pull` inside the new folder updates it.
   - **With GitHub's Download ZIP:** unzip it into `AddOns` and rename the folder from `WoWForeverAccessibility-main` to `WoWForeverAccessibility`. The game ignores the addon if the name doesn't match.
4. Check that you have `AddOns\WoWForeverAccessibility\WoWForeverAccessibility.toc`, with no second folder in between.
5. Start the game. The settings window opens the first time you log in. B closes it.
6. Connect the controller. The buttons work on the normal screen and on the game's controller screen. To pick one, see [Two switches](#two-switches).

Settings from the older separate addons aren't carried over.

## Two switches
Both are at the top of the settings, and each works without the other.

- **Controller**: whether the game listens to the controller at all. Turning it off takes two presses, because after that only a keyboard or mouse can turn it on again: click the line at the top of the screen, or type `/access controller on`.
- **Controller screen**: whether the game shows its own controller layout (the same as Options > Gameplay > Gamepad > Enable Gamepad UI). Changing it reloads the game. `/access screen` does the same.

| | Controller screen off | Controller screen on |
|---|---|---|
| Normal action bar | Shown | Hidden by the game |
| D-pad wheels, menu, X, Y, LB, RB, A to jump | Work | Work |
| A and B in quests, conversations and popups | Work | Work |
| Moving around in bags, spellbook, map, talents, shops and other windows | **Needs a mouse**. B closes them | D-pad and A |
| Loot window | Needs a mouse, but Auto Loot takes everything | D-pad and A |
| The game's separate D-pad abilities | Not available | With the wheels off |
| "My target's options" and "Move to an open window" in the menu | Not available | Work |

With either one, the four D-pad actions show on a D-pad at the left of the screen, which can be dragged with a mouse.

## What each button does

| Button | Playing | In game windows |
|---|---|---|
| Stick | Move, and turn you and the camera | |
| X | Talk, loot, use, or attack what's in front of you | Depends on the window |
| RB | Target the next enemy | Next tab |
| LB | Target the next friendly player or character | Previous tab |
| **D-pad** | **4 action buttons**: press to use, hold to change | Move around |
| A | Jump | Choose |
| B | Stop casting, or clear the target | Close |
| **Y** | Change an action without holding | Depends on the window |
| **Menu** (three lines) | **The menu**. In a fight: the game menu | Depends on the window |

The "In game windows" column is for the controller screen. With it off, B closes game windows and the rest need a mouse, apart from quests, conversations and popups.

## The D-pad
The 12 places of the normal action bar, 1 2 3 4 5 6 7 8 9 0 - =, are split between the four directions:

| Direction | Places |
|---|---|
| Up | 1, 2, 3 |
| Right | 4, 5, 6 |
| Down | 7, 8, 9 |
| Left | 0, -, = |

Each direction carries one of its three actions, and its icon shows on the matching arm of a D-pad on screen. To begin with that's the first of the three.

- **Press** a direction to use its action. It is used when you let go of the button.
- **Hold** it to open its wheel. The wheel stays open after you let go, and the stick stops moving you.
- **Point** the stick at another action, then press **A** or the same direction. That puts the action on the direction, without using it. You can let go of the stick first: the choice stays lit.
- **B** closes the wheel and changes nothing. Pressing another direction switches to that one's wheel.

Each character keeps its own choices. The actions come from the bar and follow every change to it. Stealth, forms and vehicles that have a bar of their own use that bar.

**In a fight, left is different.** The game can tell a press from a hold for only three buttons at a time, so left is used as soon as you push it and holding it doesn't open its wheel. Press Y instead: that opens left's wheel at once. From there, pressing another direction switches to its wheel, so nothing has to be held.

**If letting go of the stick in a fight loses the choice**, keep pointing while you press the button. That way doesn't depend on a game setting the addon couldn't test.

**Hold time to open a wheel** in the settings sets where a press ends and a hold begins, from 0.2 to 2 seconds.

## A and B
A selects or accepts and B closes, cancels or declines, in the addon's menu, wheels and settings and in the game's quest, conversation, loot and popup windows. With nothing open, A jumps and X talks and uses things.

- **Invites, trades, duels, summons, resurrections and other questions that pop up by themselves** are left without buttons by the game. The addon lets A and B answer them outside a fight, after they have been up for a moment, so that a jump doesn't answer them by accident. Text under the popup says when. When you die, A releases your spirit and B does nothing.
- **Quest windows** work with the controller screen on or off. As soon as one opens, A accepts, continues or completes, and B declines or closes. With the controller screen off, A and B show on the buttons.
- **Choosing a quest reward**: A does nothing until one is chosen. Pick with the D-pad, then press A. With the controller screen on, the game marks the first reward, one press of A chooses it and the next completes the quest.
- **Long quest text**: scroll with LB and RB. With the controller screen off, use the D-pad.
- **During a fight** the game doesn't let addons change buttons, so with the controller screen off A and B don't answer quest windows then.
- **Closing a quest with B** leaves it without accepting it, which is the same as declining.
- **Choosing a role for a dungeon group** is the exception: A picks the role and X accepts. That is the game's own.
- With the controller screen off, A and B also answer the game's other popups, and B closes other windows outside a fight.

## The menu

Press the Menu button, the one with three lines, outside a fight. The D-pad chooses, A opens, and B or Menu closes. Up/down goes through everything, and left/right jumps between the two sides.

- **Left side**: the game's own row of small buttons, with the same pictures, in the same order: character, professions, spellbook, talents, legacy, quest log, guild, group finder, collections, shop and game menu. It shows what the game shows, so one the game leaves out isn't there, and one you can't use yet is grey.
- **Right side**: accessibility settings, bags, world map, auto-run, put the camera behind me, target myself, follow my target, my target's options (trade, invite), and moving to an open window.

**The game menu**, with Options and Log Out, normally opens straight from the Menu button. It's now the last one on the left side. In a fight the Menu button still opens it directly.

## Changing what's on the bar
With the controller screen off, drag spells and items onto the normal action bar with a mouse, as usual. With it on, the game hides that bar, so turn the controller screen off first and on again after.

The game also has 3 pages of separate abilities for the D-pad on its controller screen. The D-pad doesn't use those while the wheels are on. Turn **D-pad action wheels** off to use them instead: then Y goes to the next page.

## Talking to NPCs
1. Turn or walk until the NPC is in front of you. There is nothing to aim: the game picks someone in front of you, up to 20 yards away.
2. Corner brackets appear at their head, and their name appears on screen. Grey means walk closer, gold means close enough.
3. Press the button shown (X). To use a keyboard key instead, set one for the game's "Interact With Target" (Options > Controls).

**Quest boards, mailboxes and other objects** work the same way, but the game doesn't tell addons where objects are on screen, so the brackets can't go around them. Instead, the game's own icon shows large over the object, and the brackets go around an icon beside its name.

If two NPCs stand together, turn a little until the right name shows. Where the game hides nameplates from addons, such as some dungeons, people are shown the way objects are.

To select someone without talking to them, set a key for "Accessibility: select who I'm facing" (Options > Key Bindings > AddOns), or put a macro on your action bar with the text `/click WoWForeverAccessibilitySelect`.

## Settings
Open them from the menu (Menu button, right, A), with `/access`, from the addon menu at the minimap, or with a key (Options > Key Bindings > AddOns). Up/down chooses, left/right changes, A presses, B closes.

- **Controller** and **Controller screen**: see [Two switches](#two-switches).
- **Lock camera behind me**: on or off.
- **Distance**: 3 to 39 yards.
- **Pitch**: 0 (level) to 45 degrees (looking down). The camera eases to it as you walk.
- **Shoulder offset**: up to 6 yards left or right. The game uses only a tenth of it while you're mounted. Close up, a large offset can put you off screen.
- **Left stick turns me**: left/right turns you and the camera together. Off, the stick works as the game has it.
- **Turning speed**: how fast that turn is.
- **Mark who I'm facing** and **Marker size**: the brackets and name. They work with the camera lock on or off.
- **Menu, Y, D-pad, A and B**: off gives all of them back to the game, in quest windows and popups too.
- **D-pad action wheels**: off, the D-pad uses the game's own D-pad abilities, which only the controller screen has.
- **Hold time to open a wheel**: from 0.2 to 2 seconds.
- **Show LT and RT buttons**: the LT, RT and LT+RT groups of the game's controller screen, which need triggers. They are hidden to begin with. Abilities placed in them are kept.
- **Show what the buttons do**: the text about Menu, Y and the wheels, above the D-pad on screen. It can be dragged.

## Turning it off

**Turn the whole addon off** in the settings (press it twice), or type `/access off`. Everything goes back to how it was: camera, camera distance, stick turning, keys, X, Y and Menu, the marker, and Auto Loot. If the addon changed the controller screen, that goes back too, which reloads the game. `/access on` brings it all back.

**Unticking it in the game's AddOns list** also works, because the addon puts settings back every time you log out or reload. Two things can stay:
- **The controller screen**, if you untick the addon on the character select screen, where it can't run. Change it in Options > Gameplay > Gamepad, or use `/access off` first.
- **Camera distance**. Scroll the mouse wheel to change it, or use `/access off` first.

If the game crashes, the settings are put back at the next normal logout with the addon on.

## Good to know
- While the addon is on, the game's Auto Loot is on too, so one press of X takes everything. **Auto Loot** in the settings turns that off.
- With the camera lock on, dragging with a mouse button no longer turns the camera or your character. Clicking still works.
- With "Left stick turns me" on, the stick doesn't sidestep.
- The camera still moves in when a wall is behind you.
- The menu and settings don't open in combat. `/access distance 20`, `pitch 20`, `shoulder 1.5` and `turn 0.8` do work.
- A window opened during combat may not get Y and Menu until the fight ends.
- `/access lock` turns only the camera lock on or off.
- A shoulder offset uses the game's experimental camera, so the addon closes the game's warning window about it.
- While they are held, the game sees up as the Alt key, right as Shift and down as Ctrl. A macro with `[mod:alt]`, `[mod:shift]` or `[mod:ctrl]` may notice. LB and LT, which normally stand for Ctrl and Shift, don't while the wheels are on.
- You can't walk with the stick while the wheel is open, because the stick is pointing.
- Typing in chat still needs a keyboard or voice typing.
- `/access status` prints what the game accepted and what the buttons do, for reporting a problem.

## For developers

The `tests` folder isn't loaded by the game. To run the tests:

```
pip install lupa
python3 tests/run.py
```
