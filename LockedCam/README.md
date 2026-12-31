# LockedCam (WoW: Forever)

Locks the camera behind your character, so you can play without a camera stick or mouse look.

## Install
1. Close the game.
2. Unzip into `World of Warcraft\_forever_\Interface\AddOns\`, so you have `AddOns\LockedCam\LockedCam.toc`.
3. Start the game. The settings window opens the first time you log in.

## Settings
Open them with `/lockcam`, the addon menu at the minimap, or a key (Options > Key Bindings > AddOns).
The window works with the D-pad: up/down chooses, left/right changes, A presses, B closes.

- **Lock camera behind me**: on or off.
- **Distance**: 3 to 39 yards.
- **Pitch**: 0 (level) to 45 degrees (looking down). The camera eases to it as you walk.
- **Shoulder offset**: up to 6 yards left or right. The game uses only a tenth of it while you're mounted. Close up, a large offset can put you off screen.
- **Left stick turns me**: left/right turns you and the camera together. Off, the stick works as the game has it.
- **Turning speed**: how fast that turn is.

- **Mark who I'm facing**: the reticle, below. Works with the camera lock on or off.
- **Marker size**: 40 to 200.

## The reticle: talk to NPCs with one button
1. Turn or walk until the NPC is in front of you. There is nothing to aim: the game picks someone in front of you, up to 20 yards away.
2. Corner brackets appear at their head, and their name appears on screen. Grey means walk closer, gold means close enough.
3. Press the button shown. On a controller that is the game's own interact button (X on Xbox, including the Adaptive Controller; Square on PlayStation). On a keyboard, or buttons that act as keys, first set a key for the game's "Interact With Target" (Options > Controls).

It works the same for objects and loot.

To select someone without talking to them, set a key for "LockedCam: select who I'm facing" (Options > Key Bindings > AddOns), or put a macro on your action bar with the text `/click LockedCamSelect`.

If two NPCs stand together, turn a little until the right name shows. In places where the game hides nameplates from addons, such as some dungeons, you get the name without the brackets.

## Good to know
- With the lock on, holding a mouse button and dragging no longer turns the camera or your character. Clicking still works.
- With "Left stick turns me" on, the left stick doesn't sidestep.
- The camera still moves in when a wall is behind you.
- If the camera is ever off to one side, use the "put the camera behind me" key or `/lockcam center`.
- The window can't open in combat, but `/lockcam distance 20`, `pitch 20`, `shoulder 1.5` and `turn 0.8` work.
- Your own camera settings are not overwritten. They return when you turn the lock off, or restart the game without the addon.
- A shoulder offset uses the game's experimental camera, so the addon closes the game's warning window about it.
- `/lockcam reticle` turns the reticle on or off.
- `/lockcam status` lists any setting the game refused.
