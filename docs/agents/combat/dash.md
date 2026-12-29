# Dash and dodge movement

Part of `combat.md`. Read that first for what applies to every part.

A short burst of speed to get out of the way. What a dodge protects from, and its timing on the server, is in `enemies/bosses.md`. From Dex Dev's "How to make Dash
[R6/R15]" (May 2021), a third-person dash with on-screen text and no speech. The video is old, so the code here is ours. It works
in the playable test (Studio, one player, 2026-12-29). A gamepad, very small or large avatars, other frame rates, and how it feels are untested.

## Numbers

| | Video | Ours |
|---|---|---|
| Key | F | Q, controller `ButtonB`, and a touch button |
| Strength | A force of 14,000 | A speed of 50 studs a second |
| Lasts | 0.15 seconds, then changed to 0.4 because it felt too short | 0.2 seconds. Measured: 9.6 studs on open floor |
| Cooldown | 2 seconds after it ends | 1.1 seconds from the press, the boss video's value |
| Direction | Where the player walks. Standing still, where the body faces | Where the player walks. Standing still, backward |
| In the air | Not allowed | Not allowed |
| Stamina | None | 25 of 100, from the same bar as sprinting |

The boss video uses speed 55 for 0.25 seconds, about 14 studs. In our rooms that ends against a wall, so ours is shorter.

## What to keep from the video

- **Use `Humanoid.MoveDirection`** for the direction. It's in world space and works the same for keys, a stick, and touch.
- **Only from the ground:** `Humanoid.FloorMaterial` isn't `Air`. This also stops a dash in the middle of a jump.
- **Load the animation once**, not on every dash as the video does. Play the dash on the body for other players.

## What to change

| The video | Problem | Do this |
|---|---|---|
| `VectorForce` of 14,000 | The speed depends on the character's weight, so a large avatar goes less far | `LinearVelocity`, which sets the speed itself |
| `BodyGyro` turns the body to the dash | Deprecated, and in first person it fights the camera | Don't turn. Dash sideways while looking at the enemy |
| Stops by deleting the force | The leftover speed keeps the player sliding | Set the flat speed back to walking speed at the end |
| `wait` | Deprecated | `task.wait` |
| Ignores the "handled" flag on input | Typing F in the chat dashes | Return when `isHandled` is true |
| Fails if the player dies during it | The force can stay | `Debris`, and stop on death |

## Code

On the client, because a player's own game moves their character:

```lua
const Debris = game:GetService("Debris")

const SPEED = 50
const DURATION = 0.2
const COOLDOWN = 1.1
-- Reaches full speed in about a thirtieth of a second.
const MAX_ACCELERATION = 1500

local readyAt = 0

-- Returns whether the dash started. The caller then tells the server "dodge".
local function tryDash(humanoid: Humanoid): boolean
	const root = humanoid.RootPart
	const attachment = root and root:FindFirstChild("RootAttachment")
	if not root or not attachment or not attachment:IsA("Attachment") then
		return false
	end
	const now = os.clock()
	const isOnGround = humanoid.FloorMaterial ~= Enum.Material.Air
	if now < readyAt or humanoid.Health <= 0 or not isOnGround then
		return false
	end
	readyAt = now + COOLDOWN

	const wanted = humanoid.MoveDirection
	const back = -root.CFrame.LookVector
	const flat = (if wanted.Magnitude > 0.1 then wanted else back) * Vector3.new(1, 0, 1)
	const direction = flat.Unit

	const push = Instance.new("LinearVelocity")
	push.Attachment0 = attachment
	push.RelativeTo = Enum.ActuatorRelativeTo.World
	push.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	push.PrimaryTangentAxis = Vector3.xAxis
	push.SecondaryTangentAxis = Vector3.zAxis
	push.PlaneVelocity = Vector2.new(direction.X, direction.Z) * SPEED
	-- With no limit it presses into a corner until the wall throws the player.
	push.ForceLimitMode = Enum.ForceLimitMode.Magnitude
	push.MaxForce = root.AssemblyMass * MAX_ACCELERATION
	push.Parent = root
	Debris:AddItem(push, DURATION + 0.1)

	task.delay(DURATION, function()
		push:Destroy()
		const fall = math.min(root.AssemblyLinearVelocity.Y, 0)
		const walk = humanoid.MoveDirection * humanoid.WalkSpeed
		root.AssemblyLinearVelocity = Vector3.new(walk.X, fall, walk.Z)
	end)
	return true
end
```

- **Always limit the force.** With `ForceLimitsEnabled` off, a dash into a corner threw the player 8 studs up at speed 88. With the limit, and no upward speed
  kept at the end, 4 tries into corners gave no rise at all (playtest).
- `Plane` mode leaves up and down alone, so dashing off a ledge falls normally.
- Add a check for the player's other states (reloading, stunned, sitting) before calling it.
- **The enemy's timing decides whether a dash works.** A wind-up of 0.6 seconds checked at its end hit 5 of 5 dashes made after 0.3 seconds. At 0.8 with a
  short delay, 12 of 12 dashes after 0.4 seconds got away, backward and sideways (`combat/building.md`).
- **Our enemies fix their swing direction at the start, so moving away is the protection.** The game has no invulnerable moment, and the server needs no
  dodge message. Add the next step only for attacks that a dodge should pass through, such as a boss's slam.
- **Server, for those attacks:** it keeps its own cooldown with `tryDodge` in `enemies/bosses.md`. A client that dashes without asking moves, but gets no protection.
- If a server check on walking speed is added later, allow 50 studs a second for 0.3 seconds after an accepted dodge.

## In first person (ours)

- **Don't turn or tilt the view up or down.** Roll it 2 degrees toward the dash and let it return with the hurt roll's formula in `first-person.md`.
- Widen `Camera.FieldOfView` from 70 to 76 over 0.05 seconds, and back over 0.2. This is what makes a short dash look fast.
- Skip both with `GuiService.ReducedMotionEnabled`. The dash itself stays.
- Drop the arms 0.2 studs during it, so the player's hands show the movement.
- Play a cloth or air whoosh from the character for everyone.
- **No blur, no copies of the body.** The boss video leaves blue copies behind the player. From inside the body they cover the view. Show them only to others.
- **Touch:** 60 px, at 215 px left and 130 px up from the corner in `ui-design/touch-buttons.md`. On a 780 x 360 phone it works, and no
  button is closer than 10 px to another (playtest, Studio's device simulator).

## Check it worked

- Measure these places. Ours:

| Dash | Studs |
|---|---|
| Open floor | 9.6 |
| Into a wall, into a crate | 2.4, 2.7. Stopped cleanly |
| Into the pool, up its steps | 9.9, 9.2 |
| Into an anchored enemy | 4.9. Stopped in front of it |

- Repeat the open floor at 30 and at 144 frames a second. It stays between 9 and 11.
- Use a very small and a very large avatar. Both go the same distance.
- Dash into a corner 4 times, from close and from 8 studs away. The player's height doesn't change.
- Dash off a ledge, onto a stair, and as you die. Nothing keeps pushing afterward.
- Mash the key for 10 seconds: at most 10 dashes.
- Type the dash letter in the chat. Nothing happens.
