# A one-handed swing

How the wrench swings in first person. Read `first-person.md` first. The poses are ours, checked in Blender and in a Studio
playtest on 2026-12-29. The code is `_SwingPose.luau`.

## What went wrong first

| Mistake | How it looked | Rule |
|---|---|---|
| The wrench turned around its own middle | It spun loose while the fist slid along it | Pose the **fist**, then hang the weapon from it: `gun = fist * CFrame.new(-rightHand)` |
| The arm kept its gun pose | The wrench and arm moved separately | Bring the shoulder in behind the hand, at (1.1, -1, 1.6), so the forearm points ahead |
| Every second swing was mirrored | A right hand swinging like a left one | Use one direction. A second swing needs its own poses |
| One curve went out and back the same way | It pumped instead of swinging | Come back along a different path, low and out of view |

## The poses

`Hand` is the fist in studs from where a gun rests (right, up, back). `Turn` is `CFrame.fromOrientation(pitch, yaw, roll)` in degrees.
A pitch of 0 points the wrench ahead, and 90 points it up. The roll of about 55 shows the jaws from the side.

| Seconds | Pose | Hand | Turn | Ease into it |
|---|---|---|---|---|
| 0 | Rest | 0.1, -0.14, 0.1 | 60, 12, 55 | |
| 0.11 | Wind-up, over the shoulder | 0.34, 0.14, 0.28 | 100, -15, 50 | Out |
| 0.2 | **Hit**, across the middle | -0.42, 0.26, -0.2 | 8, 38, 60 | In |
| 0.32 | Follow-through, low left | -1.22, -0.42, -0.15 | -35, 75, 60 | Out |
| 0.46 | Passing under the view | -0.42, -1.02, 0.15 | 10, 45, 58 | In |
| 0.62 | Rest | 0.1, -0.14, 0.1 | 60, 12, 55 | Out |

- `In` is `alpha^2` and `Out` is `1 - (1 - alpha)^2`. In then Out around the hit keeps it at full speed as it lands.
- The damage check runs at 0.2 seconds, the same moment as the hit pose. Move both together.
- The whole swing must be shorter than the wait between swings, which is 0.65 seconds.

## Checking it

1. Draw 12 moments of it in Blender with box arms before opening Studio. It takes seconds and shows a bad pose at once.
2. The weapon stays in the same place in the fist in every picture, and the cut end of the arm never shows.
3. At 0.2 seconds the weapon is at the crosshair.
4. Hold the button. Each swing starts from rest with no jump.
