# Animation

How to animate Roblox characters in Blender and bring the result into Studio. Read it before making or
changing a character animation. Rigs and weights are in `characters.md`.

**This game uses R15.** The person ruled out R6 because it doesn't give enough freedom for animation.

The Blender steps come from tutorials, the main two on R6 rigs. The smoothing steps work the same on R15,
but its rig file doesn't fit. Not tested here yet. Points marked
"(ours)" are our own advice. Facial animation is not covered yet.

**The game is first person.** Every attack needs two animations with the same timing: this guide's body animation,
which other players see, and one for the player's own arms, covered in `first-person.md`. Don't reuse the body one
for the arms. A wide body swing looks weak or leaves the screen up close.

## Setup

- **Add-on and plugin:** the tutorial moves animations across with Cautioned's Blender Animations: a
  Blender add-on plus a Studio plugin of the same name. Get the add-on from its
  [GitHub releases](https://github.com/Cautioned/Blender-Animations-Plugin/releases), not from a video's
  file link. The releases page lists the regular zip for Blender 4.2 to 5.0 and later, and a
  tutorial used it in 5.2. Blender's own extensions site marks it as not reviewed yet. Neither is
  installed, so ask the person first. Test one short animation before planning around it.
- **Rig:** use an R15 one whose bones match Roblox's parts. We don't have one yet. It needs IK targets on the
  feet, so they stay planted when the torso moves, and on the hands, for two-handed weapons. Moving the
  torso carries the whole body.
- **Work in Pose Mode** with Auto Keying on, so every change makes a keyframe.
- **Check the scene's frame rate.** The tutorial's rig runs at 60, so 120 frames is 2 seconds.
- **Keep the rig file clean:** save each animation with Save As, never over the original rig.

## From poses to smooth motion

1. **Key the main poses** first, start and end. This looks stiff, which is expected.
2. **Smooth the keys:** select them all, press `V`, and pick Automatic. It helps, but isn't enough alone.
3. **Add an in-between pose** halfway. Take the limb off the straight path, a little outward or up, so it
   travels in an arc. Move the other arm, torso, and legs slightly too.
4. **Set the new keys to Automatic** as well.
5. **Shape the curves** in the Graph Editor (`Shift+F6`). Steep means fast, flat means still.
6. **Add overshoot.** Drag the last key's handle so the curve rises past the final value and comes back.
   The limb goes slightly too far and settles, instead of stopping dead. Keep it subtle.
7. Play it after every change and judge the motion, not the curve.

- Bones here rotate with four linked curves (W, X, Y, Z), so one curve isn't one clean axis. For a big
  change, rotate the bone in the viewport. Use the curves for small timing and overshoot changes (ours).
- The **Cycles** modifier (`N` panel, Modifiers) repeats a movement. It jumps unless the first and last keys
  match. **Noise** adds shaking and is rarely useful.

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

## Combat animations (ours)

- **Three parts:** wind-up, strike, recovery. The strike is the fastest, only a few frames. The wind-up tells
  the opponent what's coming, so its length is a balance decision to agree with the person.
- **Pose with the whole body.** Power starts in the feet and hips, then the waist, shoulder, elbow, and wrist,
  each a few frames after the last. Bend the knees, twist the waist against the hips, and exaggerate more
  than feels natural.
- **Keep elbows and knees slightly bent**, even at full reach, and bend them only the way real ones go.
- **Hold the hit pose** for two or three frames so players can read it.
- **Mark the important moments** with animation events, such as the swing sound or a trail. Code listens with
  [`GetMarkerReachedSignal`](https://create.roblox.com/docs/animation/events). Whether a hit counts is still
  decided on the server, never by a client's marker.
- **Set the priority:** `Action` for attacks, so they play over walking, and `Idle` or `Movement` for the rest.
- Leave the legs without keys on attacks that can be used while running, so the run animation still shows.
- **Real timings to start from:** `combat.md` has the key frames of a three-hit sword combo and a hit reaction.
  In a combo, start each swing from the last pose of the one before.
- Look at it from the game's real camera and distance.

### Attack poses, step by step (ours)

At 30 frames a second, using swing 1 in `combat.md` (keys at 0, 3, 5, and 11). The angles are starting points.

1. **Frame 0, ready:** the last pose of the previous swing, or the idle.
2. **Frame 3, wind-up:** waist turned 30 to 45 degrees away from the target, elbow bent about 90, weight on the back
   foot, hips down 0.2 to 0.3 studs.
3. **Frame 5, strike:** waist turned 30 to 45 degrees past the target, arm out but elbow still bent 10 to 15,
   weight on the front foot. Put the `Hit` marker here.
4. **Frames 5 to 7:** hold, letting the arm drift 5 degrees further.
5. **Frame 11, recovery:** back to the idle, or into the next swing's first pose.

Slow in, fast through: wind-up keys ease out, and the two keys around the strike are close to Linear.

## Blender by script

Tested in Blender 5.3 on a plain bone. **`action.fcurves` no longer exists there**, so older scripts fail. Reach the
curves through the action's layers:

```python
import bpy

def smooth_action(action, cyclic=False):
    """Set every key to smooth handles that don't overshoot, and optionally loop the curves."""
    for curve in action.layers[0].strips[0].channelbags[0].fcurves:
        for key in curve.keyframe_points:
            key.interpolation = 'BEZIER'
            key.handle_left_type = key.handle_right_type = 'AUTO_CLAMPED'
        if cyclic:
            curve.modifiers.new('CYCLES')
```

- Key a bone with `bone.keyframe_insert('rotation_quaternion', frame=5)`, or `'location'`.
- Set `scene.render.fps`, `scene.frame_start`, and `scene.frame_end` before exporting.
- `'AUTO_CLAMPED'` doesn't overshoot. Use `'AUTO'` on the keys that should.
- `action.pose_markers.new('Hit').frame = 5` marks a frame in Blender. It isn't known whether the add-on carries
  it across, so check in Studio and add the event there if it's missing.

## Into Studio

1. **Trim first.** Set the scene's End to the last useful frame. The tutorial's 22-frame move exported as 101
   frames because this was skipped.
2. In Blender's side panel (`N`), open Rbx Animations and use Bake (Clipboard), called Export animation in
   older versions. Bake to File is there too.
3. In Studio, insert a blocky R15 character and select it. An R6 animation doesn't work on R15.
4. In the plugin, import from the clipboard and play it back.
5. Uploading makes a new Roblox asset, so ask the person before doing it. It must belong to the same owner as
   the experience, or it won't play there. Then put the asset id in the code.

6. Set looping and the priority before uploading. The plugin starts on `Action`, which is wrong for a walk:
   use `Movement`.

### Playing it in the game

- **A player's walk, run, idle, and jump:** Roblox adds an `Animate` script to each character. Replace the ids
  in it with ours. One way is a copy in `StarterCharacterScripts`, taken from an R15 character in a playtest.
  This is one of the few scripts allowed outside the Module Loader.
- **Attacks and abilities:** load them on the character's `Animator` from the system that owns them. When a
  player's own client plays one on their own character, the other players see it too.

```lua
-- Client. Load once per character and keep the track; loading again makes a new one each time.
local function loadSwing(animator: Animator, animationId: string): AnimationTrack
	const animation = Instance.new("Animation")
	animation.AnimationId = animationId -- "rbxassetid://<number>"
	const track = animator:LoadAnimation(animation)
	track.Priority = Enum.AnimationPriority.Action
	track.Looped = false
	track:GetMarkerReachedSignal("Hit"):Connect(function()
		-- Looks and sound only. The server decides hits.
	end)
	return track
end
```

  Then `track:Play(0.05)` starts it with a 0.05 second fade, and `track:Stop(0.15)` ends it. `track:AdjustSpeed(1.2)`
  plays it 1.2 times as fast.
- **Priorities, low to high:** `Core`, `Idle`, `Movement`, `Action`, `Action2`, `Action3`, `Action4`. Attacks on
  `Action`, hit reactions on `Action2`, deaths on `Action3` (ours).
- **Foot sliding:** `AdjustSpeed(speed / strideSpeed)`, where `strideSpeed` is the speed the walk was made for. A
  Roblox character walks at 16 studs a second by default.
- **NPCs:** the tutorial puts a client script in each NPC. Don't do that here. Have one client system find them
  by tag and animate them.
- **The avatar type must be R15** in the experience's avatar settings, or these animations won't play.

Moon Animator is optional, for editing further in Studio. It isn't needed for this.
