# A one-handed swing

How the wrench is held and swung in first person. Read `first-person.md` first. The poses are ours, checked in Blender
and in a Studio playtest on 2026-12-29. The code is `_SwingPose.luau`, and its key tables are the full numbers.

## What went wrong first

| Mistake | How it looked | Rule |
|---|---|---|
| The wrench turned around its own middle | It spun loose while the fist slid along it | Pose the **fist**, then hang the weapon from it: `gun = fist * CFrame.new(-rightHand)` |
| The arm kept its gun pose | The wrench and arm moved separately | Move the shoulder with the fist (below) |
| Every second swing was the first one mirrored | A right hand swinging like a left one | Give the second swing its own keys |
| Six poses with an ease between each | Rough and stiff: it stopped at every pose | Smooth curves through the keys, with separate keys for hand and turn |
| Held at 62, -62, 205 | Sideways: flat side to the camera, as if on display | Set the hold from a picture, one feature at a time (below) |
| Held at 58, -22, 205, jaws pointing ahead | Backwards: the player saw the back of it | The **front** faces the player, and the toothed bar is behind it |

## The hold at rest

Positions are in studs from where a gun rests (right, up, back). `Turn` is
`CFrame.fromOrientation(pitch, yaw, roll)` in degrees.

| Part | Value | Why |
|---|---|---|
| Fist | 0, -0.08, 0.15 | |
| Turn | 62, -54, 280 | Front toward the player, head leaning right and away |
| Shoulder | 1.5, -0.9, 1 | The forearm rises from the lower right at a slant |
| Grip on the model | z 0.62 | Low on the handle, so only its loop end shows below the fist |

The person's reference picture sets this hold. Match these, in this order:

1. The narrow front edge and one flat side both show, about equally. The rounded nose of the jaw comes toward the player.
2. The toothed bar hangs behind the handle, on the left.
3. The head leans about 20 degrees to the right on screen, and away from the player.
4. The fist is low on the handle, with the loop end just below it. The forearm comes from the lower right.

- **Pitch** stands it up: 0 points it ahead, and 90 straight up. **Yaw** below 0 leans it to the right.
- **Roll** spins it about its handle, at this pitch and yaw. About 280 shows the front and one side, 330 the front edge
  on, and 180 to 205 the back.
- **Changing the hold keeps the swing.** Add the same roll to every `Turn` key. A fist can't let the handle spin, so the
  roll stays nearly the same from start to end.

## The two swings

The first goes from right to left. Attacking again within 0.85 seconds plays the second, a backhand from where the
first ended. Each has three tracks: `Hand` (the fist), `Turn` (the weapon), and `Roll` (the view).

| Seconds | First swing: hand | Turn | Backhand: hand | Turn |
|---|---|---|---|---|
| Wind-up, 0.13 to 0.145 | 0.3, 0.2, 0.32 | 64, -112, 280 | -1.05, -0.02, 0.15 | 24, 116, 292 |
| **Hit, 0.2** | 0, 0.22, -0.15 | 16, 58, 290 | -0.45, 0.14, -0.25 | 16, 34, 286 |
| Follow-through, 0.38 and 0.33 | -1.02, -0.36, -0.02 | -14, 106, 296 | 0.26, 0.08, 0.16 | 42, -72, 276 |
| Back at rest | 1.05 s | | 0.9 s | |

- **Curve:** cubic Hermite. The slope at a key is `(next - previous) / (nextTime - previousTime)`, and 0 at both ends.
- **The weapon lags the fist** on the way back and passes it on the way through. That is why they have separate times.
- **A new swing blends** from the old one over 0.11 seconds.
- **Shoulder:** moves from the rest place to (1.1, -1, 1.6) as the fist goes from x 0 to -0.6. It also drops 7 studs
  for each stud the fist rises, which hides the arm's cut end.
- **View roll:** -0.9° in the wind-up, 1.8° after the hit. The backhand mirrors it, 0.9° and -1.6°.
- **Hit stop:** 0.06 seconds on a body, 0.04 on a wall.
- The damage check runs at 0.2 seconds, the moment of the hit pose. Move both together.

## Checking it

1. Draw the hold at 12 rolls, then both swings at 30 frames a second, in Blender with box arms. It takes 11 seconds
   and shows a bad pose at once.
2. Put the drawing next to the reference picture and check the four points above.
3. The weapon stays in the same place in the fist in every picture, and the cut end of the arm never shows.
4. At 0.2 seconds the weapon is at the crosshair.
5. Hold the button. The swings alternate with no jump.
