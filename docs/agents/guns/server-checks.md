# Checking shots on the server

Part of `guns.md`. Read that first for what applies to every part.

## Checking shots on the server

### Holes in the tutorial's version

| The tutorial | Problem | Do this |
|---|---|---|
| Two checks, and refuses only when both fail | Hits from anywhere on the map, or through walls | Every check must pass |
| No limit on how often shots arrive | Hundreds of shots a second | Server keeps its own timer and ammo |
| Another tutorial's client sends the damage and headshot values with each shot | A cheater picks the damage | Server looks them up for the gun |
| Uses the message without checking its types | Bad data makes errors | Check every value first |
| Uses the distance the client sends | The range means nothing | Server knows each gun's range |
| Sends other players whatever it received | A cheater can draw junk on every screen | Send only checked values |
| Sets `CanShoot` to false and never reads it | Fast clicking beats the fire rate | Client checks its own timer too |
| Keeps the old root part after a respawn | Walking sway stops after dying | Look the parts up again for each character |

Its good idea is to **refuse the shot, not ban the player**. Lag makes honest shots look wrong. Log repeated failures
for a person to look at.

### Code (ours)

These go in the server service, with `readAim` from `combat.md` for the direction. `tryFire` is under
[Ammo and reloading](#ammo-and-reloading-ours).

```lua
const MAX_ORIGIN_ERROR = 5
const MAX_MISS = 4

-- Returns who was hit, or nil when the claim doesn't hold up. `walls` lists what
-- stops bullets, such as the map folder and workspace.Terrain.
local function checkHit(
	shooter: Model,
	origin: unknown,
	aim: Vector3,
	hitPart: unknown,
	range: number,
	walls: { Instance }
): Humanoid?
	const head = shooter:FindFirstChild("Head")
	if
		typeof(origin) ~= "Vector3"
		or typeof(hitPart) ~= "Instance"
		or not hitPart:IsA("BasePart")
		or not hitPart:IsDescendantOf(workspace)
		or not head
		or not head:IsA("BasePart")
	then
		return nil
	end

	const character = hitPart:FindFirstAncestorOfClass("Model")
	const humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or character == shooter or humanoid.Health <= 0 then
		return nil
	end

	-- These are written as what must be true, so that NaN fails them.
	const toPart = hitPart.Position - origin
	const along = toPart:Dot(aim)
	const isPlausible = (head.Position - origin).Magnitude <= MAX_ORIGIN_ERROR
		and along >= 0
		and along <= range
		and (toPart - aim * along).Magnitude <= MAX_MISS
	if not isPlausible then
		return nil
	end

	const wallCheck = RaycastParams.new()
	wallCheck.IncludeInstances = walls
	wallCheck.IgnoreWater = true
	-- The first ray stops a shot that claims to start on the far side of a wall.
	if
		workspace:Raycast(head.Position, origin - head.Position, wallCheck)
		or workspace:Raycast(origin, toPart, wallCheck)
	then
		return nil
	end
	return humanoid
end
```

- **Why the client names the target:** players see others slightly in the past. If the server ran the shot alone, players
  would have to aim ahead of moving targets. The 4 studs of `MAX_MISS` cover a quarter of a second at walking speed.
- **Never claim a hit on someone already dead.** The client checks `Health > 0` before naming a target. In our test the
  server refused 47 shots fired at bodies, and 1 after this fix, which would bury real problems in the log.
- **What it can't stop:** a cheat that aims perfectly. Damage, fire rate, range, and walls are safe.
- **Call `tryFire` for every shot, hits and misses.** Do nothing else when it returns false.
- **Headshots:** the hit part's `Name` is `"Head"`. Hats and hair belong to an `Accessory`, so count a hit on one
  attached to the head as a headshot too.

### Rules for raycasts

- `Enum.RaycastFilterType.Blacklist` in old tutorials is now `Exclude`. The newest way is setting
  `RaycastParams.ExcludeInstances` or `IncludeInstances` directly.
- **Rays hit terrain water unless `IgnoreWater` is true.** In flooded rooms, bullets would stop at the surface. Cast a
  second ray without it to find where to put the splash.
- The ray's length is the length of the direction, so multiply a unit direction by the range. The most is 15,000 studs.
- The client's own ray excludes the player's character, the view model, and the effects folder.

### Sending it

- The shot goes to the server on a `RemoteEvent`, because losing one would lose a hit.
- The server sends the trail to other clients on an `UnreliableRemoteEvent`. A lost trail doesn't matter. Send the hit
  point only, and start the trail at the barrel of the gun they see.
- A client can send about 500 events a second, so the limit in `tryFire` is what matters.
- For cleanup, `task.delay` and `Debris:AddItem` both work. The tutorial calls `Debris` slow, but Roblox's documentation
  doesn't say so.
