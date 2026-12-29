# The view model

Part of `first-person.md`. Read that first for what applies to every part.

## Design (ours)

A `ViewModelSystem` in `Systems/Presentation`, running only on the client.

1. **Lock the camera:** set `StarterPlayer.CameraMode` to `LockFirstPerson` in the project file. Let the camera out
   for menus with a visible `GuiButton` whose `Modal` is on.
2. **Model:** two blocky arms and the weapon, in one `Model`. Its `PrimaryPart` is an invisible, anchored part called
   `Root`. The arms join it with `Motor6D`s, and an `AnimationController` with an `Animator` plays their animations.
3. **Every part:** `CanCollide`, `CanQuery`, `CanTouch`, and `CastShadow` off, `Massless` on, and `Anchored` off for all
   but `Root`. The video's pickaxe left a floating shadow because its shadow was still on.
4. **Use the player's own R15 arms**, copied from the character: `first-person/r15-arms.md`. This replaces the plain blocky arms in step 2.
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
