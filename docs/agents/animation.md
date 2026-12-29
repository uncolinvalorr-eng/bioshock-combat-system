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

## Parts in their own files

Read only the ones the task needs.

| File | Read it when |
|---|---|
| `animation/cycles-and-idles.md` | Animating a walk, run, or idle |
| `animation/attacks.md` | Animating an attack other players see |
| `animation/lifting-and-props.md` | A character lifts, carries, throws, or picks up something |
| `animation/blender-to-studio.md` | Scripting an animation in Blender, importing it, or playing it in the game |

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
