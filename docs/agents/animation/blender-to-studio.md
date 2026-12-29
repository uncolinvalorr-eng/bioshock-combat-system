# Blender scripts and importing to Studio

Part of `animation.md`. Read that first for what applies to every part.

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
