# Walk, run, and idle

Part of `animation.md`. Read that first for what applies to every part.

## Walk and run cycles

A cycle is two mirrored steps. Pose the first step, then paste it flipped for the second. The tutorial's walk
is 40 frames at 60 a second:

| Frame | Pose | Body | Legs |
|---|---|---|---|
| 0 | Contact | Middle height | Furthest apart, front heel and back toes touching the ground |
| 5 | Down | Lowest | Front foot flat, knee bent, taking the weight |
| 10 | Pass | Rising | Back leg bends and swings past the standing leg |
| 15 | Up | Highest | Pushing off the back toes, the other leg reaching forward |
| 20 | Contact, flipped | | |
| 25, 30, 35 | Down, pass, up, flipped | | |
| 40 | Same as frame 0 | | |

1. Pose the contact. Arms swing opposite to the legs, and the chest turns against the hips.
2. Select every bone (`A`), copy the pose (`Ctrl+C`), go to frame 20, and use Paste X-Flipped Pose
   (`Ctrl+Shift+V`). It needs bones named in left and right pairs.
3. Pose down, pass, and up between them.
4. Copy each of those and paste it flipped, 20 frames later. Paste the first contact unflipped at 40.
5. For the loop, stop playback at frame 39, or frame 0 shows twice (ours). Check that the seam doesn't hitch.
6. Clean up the curves. Look for corners and bumps where the line should be a smooth wave, and pull the
   handles until it is. Turn off **Normalize** in the Graph Editor first, or the curves' real sizes are hidden.

**Run:** the same poses and frames in the tutorial, pushed further. Lean the body forward, take longer steps,
lift the back foot high, and swing the arms wide. For more energy, use fewer frames, and lift both feet off the
ground around the up pose (ours).

For R15 (ours): bend the knee clearly in the pass pose, roll each foot from heel to toe, bend the elbows more
in a run, and let the hands trail a few frames behind the arms.

- **Animate in place.** The character walks on the spot, since the game moves it.
- **Match the speed.** Feet slide when the steps don't fit the walk speed. Adjust the playback speed in the
  real game until a planted foot stays put (ours).

## Animating an idle

1. Gather front, side, and back views of a pose with character: weight on one leg, hips and shoulders
   tilted opposite ways. Match the pose before animating anything.
2. Key every bone on the first frame, and copy that key to the frame after the last one so the loop is
   seamless. After changing the first pose, copy it again.
3. In the middle, lower the hips slightly. Add small chest, head, and shoulder movement. Still
   shoulders are a common beginner mistake.
4. **Offset the timing:** move the hand, chest, and hair keys a few frames later than the hips. This
   adds the most life for the least work.
5. Make the curves cyclic (`Shift+E` in the Graph Editor), or the loop slows down at its ends.
6. If it looks overdone, scale the curves down vertically instead of redoing it.
7. For a two-handed weapon, make the second hand follow the first.
8. Give blinks Constant interpolation, and hold them for more than one frame.
9. Check for clothes clipping at the most extreme frame.

IK moves a limb by placing the hand or foot, which suits planted feet and held weapons. FK rotates each
joint, which suits swings.

**The tutorial's numbers:** 30 frames a second, frames 1 to 25 play, and the first key is copied to frame **26**, so
the loop doesn't show the same pose twice. The middle pose is at frame 13 or 14. Trailing parts are moved 3 or 4
frames later, to 16 or 17. That loop lasts 0.83 seconds, which suits a tense stance. For a calm idle use 2 to 3
seconds (ours).

Starting sizes for an R15 idle (ours): hips down 0.05 to 0.1 studs, chest and head 2 to 4 degrees, arms 3 to 5.
