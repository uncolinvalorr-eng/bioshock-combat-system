# Reload animation

Part of `first-person.md`. Read that first for what applies to every part.

## Reload animation

From Infima Games' Blender tutorial on an assault rifle reload (June 2024), made for Unreal Engine. The frame numbers were
read off its playback at 30 frames a second, so they can be 1 or 2 out. The timing worked in our Studio test.

| Frame | Seconds | What happens |
|---|---|---|
| 0 | 0 | Idle pose |
| 3 to 6 | 0.1 to 0.2 | Hand opens and leaves the gun **outward**. The gun starts tipping to show its side |
| 9 to 12 | 0.3 to 0.4 | Hand grips the magazine from underneath |
| 15 | 0.5 | Magazine is out. The gun dips, then bounces back |
| 18 to 36 | 0.6 to 1.2 | Hand and magazine are off screen |
| 39 to 48 | 1.3 to 1.6 | New magazine comes up from the bottom left, as if from a pocket |
| 51 | 1.7 | It touches the edge of the slot, tilted |
| 54 to 57 | 1.8 to 1.9 | Halfway in, held for a moment as if it's stiff |
| 60 | 2.0 | Pushed in. The gun jolts |
| 72 | 2.4 | Hand lets go |
| 78 | 2.6 | Hand is back on the gun |
| 78 to 94 | 2.6 to 3.1 | The gun settles. Frame 94 is the same pose as frame 0 |

The gun's own turn, in degrees in the video's rig, whose axes differ from ours. Use the proportions:

| Pose | X | Y | Z |
|---|---|---|---|
| Magazine out | -25.3 | -24.6 | 9.9 |
| Magazine in | -31.8 | -42.6 | 21.6 |

### Steps

1. Duplicate the idle and make its pose the first and last key. Set the scene to 30 frames a second.
2. Work through the game camera's view, with a free view beside it. **Only what the player sees needs fixing.**
3. Key the gun first: idle, magazine out, magazine in, idle. Keep it to the right and a little low, so the middle of the
   screen stays clear.
4. **Attach the left hand to the magazine** with a `Child Of` constraint on the hand's control, so moving the magazine
   moves the hand. Key its `Influence`: 1 while holding, 0 when the hand is on the gun.
5. Pull the magazine out along its own axis (`G`, `Z`, `Z`), then off screen. Do the insertion **backwards**: key it fully in
   first, then touching the slot, then off screen.
6. Shape the gun in the Graph Editor. After each big move it goes a little too far, then settles with one or two smaller
   bounces. More bounce looks like a cartoon.
7. Move the hand a few frames before the gun reacts. Moving both at once looks stiff.
8. If the arm stretches, move the elbow. Leave this until the gun and hand are done.
9. Take the trigger finger off the trigger for the whole reload.
10. Do the camera last (below), then set the scene's End to the last key.

### Camera

Small shakes when the magazine comes out and when it goes in, and a slight turn at the end. The tutorial's first try was far
too strong, and most of the work was turning it down.

Ours: 0.4 degrees when it comes out, 0.6 when it goes in. Use `addRecoil` from `guns.md` on the `MagOut` and `MagIn`
markers, so the view always returns to where the player aimed. None with `GuiService.ReducedMotionEnabled`.

### In Roblox (ours)

- **Blocky hands have no fingers**, so skip the finger poses. Turn the whole hand to show the grip, and sink the magazine
  0.05 to 0.1 studs into it so it looks held.
- **Put the arms, the gun, and the magazine in one rig**, with a `Motor6D` for the magazine. One animation then moves all
  three. The video needs two files because its gun is a separate rig.
- **Bake before exporting.** Roblox animations hold joint poses, not Blender constraints.
- **Swap the magazine while it's off screen.** For a partly used gun, show bullets in the new one only.
- **Markers:** `MagOut` at frame 13, `MagIn` at 60, `HandBack` at 78. Use `track:GetMarkerReachedSignal(name)` for sounds and
  camera shakes. The server's timer decides the ammo, never a marker.
- **Stop with a fade** when a reload is cancelled: `track:Stop(0.1)`. Put the magazine back, or the gun is left without one.
- **The body needs its own reload** with the same length, for other players. It can be much simpler.
