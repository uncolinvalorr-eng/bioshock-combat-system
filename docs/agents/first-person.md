# First person

How the player's own arms and weapons are shown. The person chose first person for this game. Read this before
making a weapon, a power, an attack animation, or anything that moves the camera or the arms. Hits and damage are in
`combat.md`.

It comes from a showcase of EasyFirstPerson (a free script), the settings and bug reports in
[its forum thread](https://devforum.roblox.com/t/easyfirstperson-drag-and-drop-first-person-view-models/1198782),
and Roblox's documentation. The design and code below are our own, marked "(ours)". On 2026-12-29 one player on one PC
tried `followCamera`, its sway and bob, and the reload's frame table in a Studio playtest, and they worked. The test posed the
joints through `Motor6D.C0`, so `Animator` tracks and markers are still untested. Guns, recoil, aiming
down sights, and the ammo rules for reloading are in `guns.md`.

## What a view model is

Roblox hides your body in first person, so normally you see no arms. A **view model** is a pair of arms and a weapon
that follow the camera and exist only on that player's computer. Everyone else sees the full R15 body.

So every attack needs **two animations with the same timing**: one for the view model and one for the body. The
video's sword shows why one isn't enough. In third person it's a wide swing, but the same animation in first person
is a small slash, and the axe stays out of sight until it's swung.

## New joints in R15: read before copying any tutorial

Roblox replaced the `Motor6D` joints in R15 player characters with `AnimationConstraint`. New places already use them, and
[every R15 game will on February 18, 2027](https://devforum.roblox.com/t/action-required-avatar-joint-upgrade-on-february-18/5011479),
with no way to opt out. This broke most older first-person, gun, and ragdoll scripts.

| Old tutorial | Do this |
|---|---|
| `FindFirstChildOfClass("Motor6D")` on a character | `FindFirstChildWhichIsA("AnimationConstraint")` |
| Write `C0` or `C1` to turn an arm, neck, or waist | Multiply into `Transform`, every frame, in `RunService.PreSimulation` |
| Write a rig attachment's `CFrame` instead | Never. It breaks how animations fit different bodies |
| Set the pose on the server so others see it | Send only the aim direction, and pose the joints on each client |
| Turn an arm toward a point by hand | `IKControl` |

- `Transform` is reset every frame, so keep your own numbers elsewhere.
- Skip the frame while `animator.EvaluationThrottled` is true.
- Roblox's newest post uses `RunService:BindToSimulation` for this. It needs `Workspace.UseFixedSimulation`, which we
  don't have on, so use `PreSimulation`.
- `Motor6D` still works in our own models, such as a weapon or a view model.

## Ready-made or our own

**Build our own (ours).** Don't insert either script below without asking the person. They are useful to compare with.

| Script | Good | Problem for us |
|---|---|---|
| EasyFirstPerson, updated October 2026 | Works with any tool and the new joints | Moves the character's **real arms** to the camera, on that player's computer only |
| [R15 First Person View Model](https://devforum.roblox.com/t/r15-first-person-view-model-avatarjointupgrade-enabled/4682991), June 2026 | Made for the new joints, by the maker of a very large game | Works the way third-person animations look, with an offset per tool |

Reported trouble from moving the real arms: the server's `Touched` events don't fire for the arms or the weapon,
ragdolls freeze in the air, swimming breaks, and weapons joined to the torso stay behind. A separate pair of arms
avoids all four.

## Design (ours)

A `ViewModelSystem` in `Systems/Presentation`, running only on the client.

1. **Lock the camera:** set `StarterPlayer.CameraMode` to `LockFirstPerson` in the project file. Let the camera out
   for menus with a visible `GuiButton` whose `Modal` is on.
2. **Model:** two blocky arms and the weapon, in one `Model`. Its `PrimaryPart` is an invisible, anchored part called
   `Root`. The arms join it with `Motor6D`s, and an `AnimationController` with an `Animator` plays their animations.
3. **Every part:** `CanCollide`, `CanQuery`, `CanTouch`, and `CastShadow` off, `Massless` on, and `Anchored` off for all
   but `Root`. The video's pickaxe left a floating shadow because its shadow was still on.
4. **Color the arms** like the player's own, and copy their sleeves.
5. **Move it after the camera**, once per frame (code below).
6. **Hide the real weapon** from its owner with `LocalTransparencyModifier = 1`. Others still see it.
7. **Play both animations** from the same function: the view model's on this client, and the body's on the
   character's `Animator`, which other players see.
8. **Hide the view model** when the player dies, sits, or is in a cutscene.

### Starting numbers

The first five are EasyFirstPerson's defaults. The rest are ours.

| Setting | Value |
|---|---|
| Sway speed and sway size | 1 and 1. Its maker says never above 2 |
| Sway from looking, walking, and jumping | On |
| Sway from strafing | Off |
| Head offset | 0, 0, 0.5 |
| Arm transparency | 0 |
| Field of view | 70, Roblox's default. It's the vertical angle |
| View model offset from the camera | 0, -1.2, -1.5 |
| Look sway | 0.15 of the turn, 5 degrees at most |
| Sway catch-up | 12 a second |
| Walk bob | 0.05 studs up and down, 0.03 sideways, 2 steps a second at 16 studs a second |
| Footsteps | On the bob's lowest point. `sound.md` has a version of the bob that shares its counter with the steps |
| Landing dip | 0.15 studs, back in 0.2 seconds |

- **Move the arms, not the aim.** In the video, landing tilts the camera and leaves it lower than before, and the
  presenter disliked it. Bob and dip the view model. Leave the camera's direction to the player.
- With `GuiService.ReducedMotionEnabled`, turn off the bob, the dip, and any camera shake.
- **Frame it like the video's pistol:** the weapon in the lower right quarter, pointing at the middle of the screen, with
  only the hands and forearms showing. The middle belongs to the enemy.
- **Keep the thick blocky arm off the target.** Halfway through the video's sword swing, the arm covers the dummy being
  hit. Check the strike frame of every attack: the target and the weapon's edge must both be visible.
- **Check the resting pose too.** One of the video's swords sits off screen, so only an arm shows.
- A shield can cover most of the view if it has a window at eye height, as the video's riot shield does.

### Code

```lua
const SWAY_AMOUNT = 0.15
const SWAY_LIMIT = math.rad(5)
const SWAY_CATCH_UP = 12
const OFFSET = CFrame.new(0, -1.2, -1.5)

-- Keeps `viewModel` in front of the camera. Returns a function that stops it.
local function followCamera(viewModel: Model, humanoid: Humanoid): () -> ()
	local lastLook = workspace.CurrentCamera.CFrame
	local sway = Vector2.zero
	local stepTime = 0

	RunService:BindToRenderStep(
		"ViewModel",
		Enum.RenderPriority.Camera.Value + 1,
		function(deltaTime: number)
			const look = workspace.CurrentCamera.CFrame
			const pitch, yaw = lastLook:ToObjectSpace(look):ToOrientation()
			lastLook = look

			-- The arms lag behind the turn, then catch up at the same rate on any frame rate.
			sway -= Vector2.new(pitch, yaw) * SWAY_AMOUNT
			sway *= math.exp(-SWAY_CATCH_UP * deltaTime)
			sway = sway:Max(-Vector2.one * SWAY_LIMIT):Min(Vector2.one * SWAY_LIMIT)

			local bob = Vector3.zero
			const speed = humanoid.MoveDirection.Magnitude * humanoid.WalkSpeed
			if
				speed > 0.1
				and humanoid.FloorMaterial ~= Enum.Material.Air
				and not GuiService.ReducedMotionEnabled
			then
				stepTime += deltaTime * speed / 16
				const angle = stepTime * 2 * math.pi
				bob = Vector3.new(math.sin(angle) * 0.03, math.sin(angle * 2) * 0.05, 0)
			end

			viewModel:PivotTo(look * CFrame.Angles(sway.X, sway.Y, 0) * OFFSET * CFrame.new(bob))
		end
	)

	return function()
		RunService:UnbindFromRenderStep("ViewModel")
	end
end
```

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

## Weapons going through walls

The video's pickaxe pokes through a wall when you walk up to it. Two ways to stop it:

- **Shrink it to 0.2 (ours, tested):** `viewModel:ScaleTo(0.2)`, and multiply `OFFSET` and every joint position you set by
  0.2 too. It looks the same size but sits too close to reach the wall: standing against one, the eye was 1.09 studs
  away and the muzzle 0.65 ahead. The video's 0.1 is too small. The camera draws nothing closer than 0.1 studs
  (`Camera.NearPlaneZ` is -0.1), which cut off the back of a long gun.
- **Start the trail further out when it's shrunk (tested):** at `origin + (muzzle.WorldPosition - origin) / SCALE`, where
  `origin` is the camera's position. From the real muzzle, a 0.05-stud trail filled the screen.
- **Pull it back (ours):** raycast 3 studs forward, and slide the weapon back and down as the wall gets closer.

Try the first one first.

## What first person changes elsewhere (ours)

- **Aim:** attacks go where the camera looks, not only where the body faces. `combat.md` has the check.
- **Feedback:** you can't see your own body, so a hit on you needs a sound, a short arm jolt, and a mark around
  the middle of the screen pointing to where it came from ("Hurt mark" in `ui-design.md`). When you land a hit, stop the swing animation for 0.05 seconds.
- **Hurt roll:** when you're hurt, tilt the camera 3 degrees around its Z axis and multiply the tilt by `math.exp(-10 * deltaTime)` each
  frame. A sampled run peaked at 1.8 degrees, at about 20 FPS (our playtest, 2026-12-29). Skip it when
  `GuiService.ReducedMotionEnabled` is on.
- **Muzzle flashes and hand effects** start from the view model for you, and from the real weapon for others.
- **Shots** are checked from the camera, but drawn from the barrel.
- **Detail:** weapons and hands fill the screen. Give a view model weapon a 1024 texture and most of its triangles on the
  side you see. The one others see can be simpler.
- **World:** the eye is about 4.5 studs up, and players stand against walls. Check textures, edges, and z-fighting from
  1 to 3 studs away.
- **Spawning:** set `SpawnLocation.Duration` to 0. The default is 10 seconds of `ForceField`, which draws red stars across a
  first-person view. To protect a new player, ignore damage on the server, or set the `ForceField`'s `Visible` to false.
- **Smoke, flashes, and blood** can cover the whole view. Keep them short and off the middle.
