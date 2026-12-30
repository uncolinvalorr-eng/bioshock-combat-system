# Touch buttons: arc, press, and cooldown

Part of `ui-design.md`. Read `touch-buttons.md` first: it holds our layout and the rules for reading a finger.

From MrWonderHow's "How to Make Proper Mobile Buttons" (November 2026). The values were read from its screen. Its full code is on
Patreon, so parts of it weren't seen.

## What this game uses (ours)

Built in `TouchControlsClientService` and tested in the device simulator on 2026-12-29, not on a real phone.

| Part | Value |
|---|---|
| Held button | Grows to 1.1 times its size with a 0.12 s spring and no bounce. The person chose growing over the video's shrinking. Off with `ReducedMotionEnabled` |
| Limit on growing | At 1.1, Aim is 0.6 px from the jump button on a 960 x 600 tablet, and Fire is 2.4 px from Dash on an 800 x 360 phone. Move the buttons apart before growing more |
| Dash shade | Black at 0.35 transparency over the whole button, drains in a straight line over 1.1 s. No number and no flash |
| Hidden with the wrench | Aim and Reload, through `IsShown = GunClientService.UsesAmmo` |

- `AddButton` takes `Cooldown` and `LastUsedAt` for a shade, and `IsShown` for hiding.
- `LastDashAt` is set only when a dash really starts, so a refused dash shows no shade.
- **When you hide a button that turns something on, turn that thing off.** Aiming stayed on under the wrench, and the next gun came out zoomed in.

## Placing buttons around the jump button

It measures Roblox's jump button while the game runs, so a phone and a tablet share one rule:

```
size     = floor(jumpSize * 0.75)
distance = jumpSize / 2 + size / 2 + 10
x = jumpCenter.X + cos(angle) * distance * ring
y = jumpCenter.Y - sin(angle) * distance * ring
```

| Button | Angle | Ring | Cooldown | Press |
|---|---|---|---|---|
| Attack | 180 (left of jump) | 1 | 0.4 s | Once |
| Dash | 135 | 1 | 2 s | Once |
| Sprint | 90 (above jump) | 1 | None | Held |
| Interact | 155 | 2 | None | Only near something |

**Its 45 degree steps are too tight.** Worked out from the formula: on a phone (jump button 70) buttons are 52 wide with a gap of 2. On a tablet
(120) they are 90 wide and overlap by 2. For a gap of 10, use steps of at least 52 degrees.

Ours stays at fixed places, because Fire has to be bigger than the rest. Take the measuring idea if Roblox changes the jump button again.

## Press

| Moment | Change | Time |
|---|---|---|
| Finger lands | Button shrinks to 0.88 and its color goes 35% darker | 0.08 s, `Quad` |
| Finger lands | A ring behind it grows from 0.9 to 1.6 times its size, starting at 0.1 transparency | 0.35 s, `Quad` |
| Finger lifts | Back to full size | 0.25 s, `Back` |
| Button appears | Grows from 0 to 1 | 0.2 s, `Back` |
| Button goes away | Shrinks, then `Visible = false` | 0.08 s |

Skip the ring here: `ui-design.md` removes shimmer and extra glow. With `ReducedMotionEnabled`, change only the color.

## Cooldown

1. A dark disc, 0.82 of the button's size, covers it when the action starts.
2. The disc sits in a frame with `ClipsDescendants` on and `AnchorPoint` 0.5, 1. The frame's height goes to 0 at an even speed over the
   cooldown, so the shade drains downward.
3. The seconds left show in the middle with one decimal, only for cooldowns of 1 second or more.
4. When it ends, the outline flashes: transparency 0, then back to 0.7 over 0.35 s.

The power button could use one too.

## Show a button only when it helps

Interact appears within 10 studs of something to use. When it hides, it first releases the finger holding it, or the action would stay on. Do the
same for ours: call its `Released` before hiding a button.

Leave the gap empty, so the other buttons don't move.

## Do differently

- **Start the shade only when the action really happened.** Its code starts the cooldown right after calling the action, whatever the action did. Our Dash
  can refuse (in the air, or too little stamina), and a shade would then be wrong.
- **It uses an `ImageButton`.** Ours are `Frame`s with `Active = false`, so a finger on Fire can still turn the camera.
- **The cooldown on screen is only a picture.** The server still has to check how often an attack happens.
- It connects `UserInputService.InputEnded` once for every button. One connection for all of them is enough, as in `touch-buttons.md`.

## Check it worked

1. On a 780 x 360 phone and a 960 x 600 tablet, no two buttons overlap.
2. Dash on the ground: the shade is gone at the same moment a second dash works.
3. Dash in the air: no shade appears.
4. Hold a button, make it hide, and lift the finger. The action has stopped.
