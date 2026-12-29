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
| Held with a yaw of -62 | Sideways, showing its flat side as if on display | Rest yaw between -15 and -25, so the jaws point ahead |

## The hold at rest

Positions are in studs from where a gun rests (right, up, back). `Turn` is
`CFrame.fromOrientation(pitch, yaw, roll)` in degrees.

| Part | Value | Why |
|---|---|---|
| Fist | 0, -0.08, 0.15 | |
| Turn | 58, -22, 205 | Jaws point ahead, toothed bar at the near left, head leans a little right |
| Shoulder | 1.5, -0.9, 1 | The forearm rises from the lower right at a slant |
| Grip on the model | z 0.45 | Partway up the handle, so its end shows below the fist |

- **Pitch** 58 stands it up and leans it ahead. 0 points it ahead, and 90 straight up.
- **Yaw** decides which side faces the camera. It does more than it seems to, because the pitch is steep.
- **Roll** spins it about its handle: 180 is edge on with the jaws ahead, 205 turns it a little to show its shape,
  270 is flat side on.

## The two swings

The first goes from right to left. Attacking again within 0.85 seconds plays the second, a backhand from where the
first ended. Each has three tracks: `Hand` (the fist), `Turn` (the weapon), and `Roll` (the view).

| Seconds | First swing: hand | Turn | Backhand: hand | Turn |
|---|---|---|---|---|
| Wind-up, 0.13 to 0.145 | 0.3, 0.2, 0.32 | 64, -112, 205 | -1.05, -0.02, 0.15 | 24, 116, 217 |
| **Hit, 0.2** | 0, 0.22, -0.15 | 16, 58, 215 | -0.45, 0.14, -0.25 | 16, 34, 211 |
| Follow-through, 0.38 and 0.33 | -1.02, -0.36, -0.02 | -14, 106, 221 | 0.26, 0.08, 0.16 | 42, -72, 201 |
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
2. At rest you see the edge and a little of one side. If you see the whole flat side, it is sideways.
3. The weapon stays in the same place in the fist in every picture, and the cut end of the arm never shows.
4. At 0.2 seconds the weapon is at the crosshair.
5. Hold the button. The swings alternate with no jump.
