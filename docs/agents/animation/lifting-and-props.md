# Lifting, carrying, and picking up props

Part of `animation.md`. Read that first for what applies to every part.

How to make an object look heavy, and how to attach it to a hand halfway through an animation. Read it for an enemy that throws furniture, a player who turns a valve or
lifts a crate, or a boss that rips something out of the floor. From 3D Code Academy's "weight lift" lesson in Blender. It stops
at the rough poses: the smoothing is left for another lesson, and the result still jumps between poses. The script is ours, tested in Blender 5.3
on a plain bone. The game side is ours and has not run in Studio.

## Work from a reference

1. Film yourself doing it, or find a clip. **Lift something heavy for real**, or with real care: a person pretending with an empty box moves wrong.
2. In Blender, open a Video Sequencer area, add the movie, and set its view to **Sequencer & Preview**. It then plays in step with the timeline.
3. Set the scene to the clip's frame rate first, or the poses land at the wrong times.
4. Step through the clip and write down the frames where the movement **changes direction or something makes contact**. Those are the key poses.
5. Pose them in order, keying every control each time. Look from the front, side, and top before moving on: a hand that touches in one view can float in another.

## The poses of a heavy lift

Read from the video. It plays at about 24 frames a second, so the whole lift lasts 7 seconds:

| Frame | Time | Pose |
|---|---|---|
| 0 | 0 | Standing over the weight, looking at it |
| 15 | 0.6 | Knees bent, back leaning, both hands touch it. It hasn't moved |
| 40 | 1.7 | Deepest squat, hands under it. **The weight starts to move here** |
| 61 | 2.5 | Rests on the thighs, back still bent |
| 95 | 4.0 | Standing with bent knees, held against the chest |
| 124 | 5.2 | Beside the head, body leaning away from it |
| 130 | 5.4 | One foot steps forward, the weight tips toward the goal |
| 135 | 5.6 | The foot lands, knee bent |
| 145 | 6.0 | Put down, arms reaching, body leaning over it |
| 152 to 159 | 6.3 to 6.6 | The back foot lifts, and lands beside the other |
| 167 | 7.0 | Standing straight |

What makes it look heavy:

- **A second of effort before anything moves.** The hands are on it at 0.6 seconds and it moves at 1.7.
- **It rises in stages with rests:** floor, thighs, chest, head. A light object goes up in one move.
- **The hips go first and the weight follows.** The body gets under it before pushing.
- **The weight stays close to the body**, and the body leans the other way to balance.
- **Each step lands with a bent knee.**
- **After letting go, the body rises.** Give it 0.3 seconds or more to straighten up.

**For a game (ours):** 7 seconds is far too long for an attack. Keep the order and cut the times: for a boss's throw, hands on it 0.2, strain 0.4,
to the chest 0.3, over the head 0.3, throw 0.1, recovery 0.7. That's a 1.2 second warning, enough to run or shoot. Never cut the strain: it's what says heavy.

## Attaching the prop in Blender

Use a `Child Of` constraint on the prop with a hand bone as its target. Key its influence to 0 before the grab and 1 from the grab on.

- **One hand owns the prop.** Pose the other hand to follow it on every key, or it slides.
- **Set the inverse on the grab frame**, or the prop jumps when the constraint turns on. The video uses the Set Inverse button.
- **On letting go, key the prop's own position in the same frame.** Otherwise it returns to where it was picked up.
- **Influence has no in-between.** Use Constant keys, or the prop drifts toward the hand for several frames.

```python
import bpy

def carry(prop, rig, bone_name, grab, release):
    """Attach `prop` to a bone from frame `grab` until `release`, and leave it where it was let go."""
    scene, layer = bpy.context.scene, bpy.context.view_layer
    con = prop.constraints.new('CHILD_OF')
    con.target, con.subtarget = rig, bone_name
    con.influence = 0

    scene.frame_set(grab)
    layer.update()
    start = prop.matrix_world.copy()
    con.inverse_matrix = (rig.matrix_world @ rig.pose.bones[bone_name].matrix).inverted()
    prop.matrix_basis = start
    prop.keyframe_insert('location', frame=grab)
    prop.keyframe_insert('rotation_euler', frame=grab)
    con.influence = 1
    con.keyframe_insert('influence', frame=grab)

    scene.frame_set(release)
    layer.update()
    end = prop.matrix_world.copy()
    prop.matrix_basis = end
    prop.keyframe_insert('location', frame=release)
    prop.keyframe_insert('rotation_euler', frame=release)
    con.influence = 0
    con.keyframe_insert('influence', frame=release)
    con.influence = 0
    con.keyframe_insert('influence', frame=scene.frame_start)

    for curve in prop.animation_data.action.layers[0].strips[0].channelbags[0].fcurves:
        for key in curve.keyframe_points:
            key.interpolation = 'CONSTANT'
```

Run it after the hands are posed: moving the hand afterward moves the grab. The prop must have no parent, and use Euler rotation.

## In Roblox (ours, untested)

The constraint doesn't come along: the animation holds only the character's joints. The game attaches the prop itself.

1. Add two markers to the animation, `Grab` and `Release`.
2. **The server decides and moves the prop**, since everyone must see it in the same place. Time it from the server's own clock, with the same times as the markers.
   Use the markers only for sounds and dust.
3. On the grab: turn off the prop's `CanCollide`, `CanTouch`, and `CanQuery`, unanchor it, set `Massless`, and join it to the hand with a `WeldConstraint`. A `WeldConstraint` keeps
   the prop where it is at that moment, so place the prop first.
4. On the release: destroy the weld, put the properties back, and give it its speed. For a throw that lands on a target,
   velocity = distance / time + 0.5 x gravity x time upward, with `workspace.Gravity`.
5. **If the carrier dies or is stunned while holding it**, release it with no speed. Do this in one function that every ending calls.
6. Pick props of one size for one animation. The hands are posed for a certain width, so a wider crate cuts into them.

## Check it worked

- In Blender, play the grab and the release one frame at a time. The prop doesn't move on either frame.
- Look at the hands at every tenth frame: neither slides on the surface or sinks in by more than 0.1 studs.
- Show it to someone without sound and ask how heavy it is.
- In the game, kill the carrier while it lifts, while it holds, and on the frame it throws. The prop always ends up on the floor.
- Watch from a second player's screen: the prop leaves the hand at the same moment as the arm swings.
