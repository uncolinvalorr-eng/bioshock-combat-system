# Guns

How to build guns: firing, recoil, effects, and checking shots on the server. Read it before making or changing
anything that shoots, including powers that hit along a line. The arms are in `first-person.md`, and damage, stun,
and knockback are in `combat.md`.

It comes from Ampro's FPS tutorial part 2 (January 2023), which covers instant shots, recoil, and basic server checks.
Its numbers are listed here, but some of its code is unsafe or outdated, so the design and code are our own, marked
"(ours)". The recoil and server code were run outside Roblox: recoil at 30 to 240 frames a second, and the shot checks
against honest and cheating shots with a stand-in for the raycast. Firing and
reloading together were run through 17 checks. On 2026-12-29 firing, recoil, `tryFire`, reloading, `checkHit`, and headshots
also worked in a Studio playtest against a moving dummy, without a second player or added network delay. Ammo pickups and bullets with travel time are
not covered yet. The reload animation is in `first-person.md`.

## How an instant shot works

The game draws an invisible line from the camera and hits the first thing on it. This is called **hitscan**. The
glowing trail is only decoration, drawn afterwards.

1. The client checks that the gun is ready, then plays the kick, the flash, and the sound at once.
2. It raycasts from the **camera**, so the shot lands where the middle of the screen points.
3. It draws the trail from the **barrel** to that point.
4. It tells the server where the shot started, its direction, and which part it hit, if any.
5. The server checks the claim, applies the damage, and tells the other clients to draw the shot.

## Recoil

Two separate movements happen on every shot: the **view** tilts up, and the **gun** kicks back toward you.

**Don't copy the tutorial's recoil.** It adds the whole tilt to the camera every frame. Roblox's camera script starts
each frame from the last camera direction, so the tilts add up, and faster computers get more recoil. Calculated for
one shot with its numbers:

| Frames a second | Tutorial | Ours |
|---|---|---|
| 30 | 0.22 degrees | 1.50 |
| 60 | 0.46 | 1.50 |
| 144 | 1.11 | 1.50 |
| 240 | 1.84 | 1.50 |

The fix is to add only the **change** since the last frame. Those changes sum to zero, so the view returns to where the
spray began, and any aiming the player did in between is kept.

```lua
-- Higher returns to rest sooner. At 14, most of the kick is gone after 0.3 seconds.
const RECOIL_SPEED = 14

type Recoil = { Position: Vector2, Velocity: Vector2 }

-- `peak` is how far one shot tilts the view, in degrees: X is up, Y is to the left.
local function addRecoil(recoil: Recoil, peak: Vector2)
	recoil.Velocity += peak * math.rad(1) * RECOIL_SPEED * math.exp(1)
end

-- Call once a frame, after the camera moves and before the view model does.
local function applyRecoil(recoil: Recoil, camera: Camera, deltaTime: number)
	const before = recoil.Position
	const decay = math.exp(-RECOIL_SPEED * deltaTime)
	const drift = recoil.Velocity + before * RECOIL_SPEED
	recoil.Position = (before + drift * deltaTime) * decay
	recoil.Velocity = (recoil.Velocity - drift * RECOIL_SPEED * deltaTime) * decay

	const change = recoil.Position - before
	camera.CFrame *= CFrame.Angles(change.X, change.Y, 0)
end
```

Start with both values at `Vector2.zero`, and call `applyRecoil` at the top of the `"ViewModel"` render step in
`first-person.md`. Shots 0.1 seconds apart stack: eight of them reach about 2.1 times one shot's tilt.

- **Pattern:** the tutorial keeps the first shots accurate and widens the randomness with each shot, then adds a
  side-to-side sway after 1 second of firing and a stronger one after 2. This rewards short bursts.
- **Gun kick (ours):** move the view model back 0.15 studs and tilt it up 4 degrees, returning in 0.15 seconds. It's
  what sells the shot, and it can be strong without spoiling the aim.
- With `GuiService.ReducedMotionEnabled`, halve the view tilt and keep the gun's kick.

### The tutorial's numbers

Its spring's units are its own, so use these for proportions only.

| Setting | Value |
|---|---|
| Time between shots | 60/600, so 0.1 seconds |
| Range | 500 studs |
| Gun kick | 4, -4, 4 |
| View recoil per shot | 5 up, 10 roll |
| Random extra, shots 1 to 6 and later | 1, 2, 4, 6, 10, 20 each way, and upward from 0 to double that |
| Sway after 1 second, after 2 seconds | `cos(5t) * 12`, `sin(10t) * 25` |
| Recoil taken back after | 0.2 seconds |
| Recoil spring speed, damping | 25, 1 |
| Gun kick spring speed, damping | 20, 0.4 |
| Body damage, head damage | 10, 20 |

## Aiming down sights

Put an invisible `AimPart` on the gun where the eye should be, and blend the view model until that part sits on the
camera. The tutorial moves 30% of the way every frame, which also depends on the frame rate. Use
`1 - math.exp(-21 * deltaTime)`, which matches it at 60 frames a second. While aiming, divide the sway by 3.

Ours: narrow `Camera.FieldOfView` from 70 to 55, and use 0.6 of the recoil.

## The effects of one shot

| Effect | Tutorial's value |
|---|---|
| Trail | `Beam` between two attachments, on for 0.1 seconds, removed 0.5 later |
| Muzzle flash | `ParticleEmitter:Emit(3)` at the barrel |
| Light | `SpotLight` at the barrel, `Brightness` to 0 over 0.3 seconds |
| Bullet hole | Faces along the surface normal, removed after 1 second. Not drawn on characters |

- **Raise bullet holes 0.05 studs** off the wall along the normal, or they flicker against it (z-fighting). Offset each new
  one by another 0.005, so holes on top of each other don't flicker either (ours).
- **Keep holes for 10 seconds, 30 at most**, and remove the oldest first (ours). One second looks like the wall healed.
- **Muzzle flash:** settings and code are in `vfx.md`.
- **Keep the flash small and brief.** The video's flash and thick trail cover the target. Show the flash for 0.05
  seconds, and make the trail 0.05 to 0.1 studs wide (ours).
- Set `CanCollide`, `CanQuery`, `CanTouch`, and `CastShadow` off on every effect part, so shots don't hit them.
- **Show a hit marker and play a hit sound** only when the server confirms the hit (ours).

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

## Ammo and reloading (ours)

The server owns the ammo and the timer. The animation only shows what the server already decided.

1. The player presses reload. The client tells the server, sending nothing else, and plays the animation once the last
   shot's wait is over.
2. The server calls `startReload`. If it returns false, it tells the client to stop the animation.
3. **The bullets count when the new magazine is in**, not when the animation ends (`MagazineInAt`).
4. **The gun can fire when the hand is back** (`ReloadLength`).
5. If the player dies, swaps weapons, or is stunned, call `cancelReload` and stop the animation on the client. A magazine
   that was already in stays in. Before that, nothing changes.
6. The server sends the new ammo and reserve to the client after each change, and the screen shows those numbers.
7. **Watch for the end of the reload.** `updateReload` runs only when something reads the ammo, so the screen kept the old
   number in our test. In one `RunService.Heartbeat` connection, call it for each gun whose `FillsAt` has passed, then send
   the ammo.

```lua
const LAG_MARGIN = 0.05

type GunStats = {
	Magazine: number,
	Interval: number,
	MagazineInAt: number,
	ReloadLength: number,
}
type GunState = {
	Ammo: number,
	Reserve: number,
	ReadyAt: number,
	-- When the new magazine is in. Nil when not reloading.
	FillsAt: number?,
}

-- Moves the bullets across once the magazine is in. It runs whenever the ammo is
-- about to be read, so no thread waits for the reload.
local function updateReload(gun: GunState, stats: GunStats, now: number)
	if not gun.FillsAt or now < gun.FillsAt then
		return
	end
	const moved = math.min(stats.Magazine - gun.Ammo, gun.Reserve)
	gun.Ammo += moved
	gun.Reserve -= moved
	gun.FillsAt = nil
end

-- Uses up one shot, or returns false when the gun can't fire yet.
local function tryFire(gun: GunState, stats: GunStats, now: number): boolean
	updateReload(gun, stats, now)
	if gun.FillsAt or gun.Ammo <= 0 or now < gun.ReadyAt - LAG_MARGIN then
		return false
	end
	gun.Ammo -= 1
	-- Counting from ReadyAt stops the lag margin from adding up over many shots.
	gun.ReadyAt = math.max(now, gun.ReadyAt) + stats.Interval
	return true
end

local function startReload(gun: GunState, stats: GunStats, now: number): boolean
	updateReload(gun, stats, now)
	if gun.FillsAt or gun.Ammo >= stats.Magazine or gun.Reserve <= 0 then
		return false
	end
	-- A reload pressed right after a shot begins when that shot's wait is over.
	const startsAt = math.max(now, gun.ReadyAt)
	gun.FillsAt = startsAt + stats.MagazineInAt
	gun.ReadyAt = startsAt + stats.ReloadLength
	return true
end

-- For dying, swapping weapons, or being stunned. A magazine already in stays in.
local function cancelReload(gun: GunState, stats: GunStats, now: number)
	updateReload(gun, stats, now)
	if not gun.FillsAt then
		return
	end
	-- Back to when the reload began, so that cancelling can't skip a shot's wait.
	gun.ReadyAt = gun.FillsAt - stats.MagazineInAt
	gun.FillsAt = nil
end
```

- **One table per gun, per player**, kept on the server while the gun is put away. Otherwise swapping refills it.
- **Bullets left in the old magazine return to the reserve.** Players reload early all the time, so losing them feels
  like a punishment.
- **Reload by itself** when the player fires an empty gun and has a reserve. Play a dry click if the reserve is empty.
- Firing never cancels a reload. The client ignores the button until the gun is ready.
- **Match the animation to the numbers:** `track:Play(0.05, 1, track.Length / stats.ReloadLength)`. `Length` is 0 until the
  animation has loaded, so check that first. The body animation others see gets the same speed.

## Starting numbers (ours)

Agree on the final ones with the person.

| | Pistol | Machine gun | Shotgun |
|---|---|---|---|
| Seconds between shots | 0.25 | 0.1 | 0.9 |
| Hold to keep firing | No | Yes | No |
| Damage, body and head | 20, 40 | 10, 20 | 8 a pellet, 8 pellets, no head bonus |
| Recoil up, degrees | 1.5 | 0.6 | 4 |
| Recoil sideways, random each way | 0.3 | 0.4 | 0.5 |
| Spread, degrees | 0 | 0.5 growing to 2 over 6 shots | 4 |
| Range, studs | 300 | 500 | 60 |
| Magazine | 12 | 40 | 6 |
| Most bullets in reserve | 48 | 160 | 24 |
| Seconds until the magazine is in | 1.0 | 2.0 | 1.6 |
| Seconds for the whole reload | 1.6 | 3.1 | 2.5 |

The machine gun's reload times are the ones in the reload video. The rest follow the same proportions.

A shotgun blast is **one** shot for `tryFire` and one message, with a direction and a hit part for each pellet. Refuse a
message with more than 8 pellets. Check each one's direction with `readAim` and its hit with `checkHit`.

## Checking it

- Fire at 30 and at 240 frames a second. The recoil must match, and the view must return to where it started.
- Click as fast as possible with each gun, and hold the button while dying, reloading, and swapping weapons.
- Reload, and swap weapons just before and just after the magazine goes in. Do the same while dying.
- Fire, then reload and swap at once. It must not let the next shot come sooner.
- Shoot moving targets with network delay added in Studio, and shoot from behind cover.
- Shoot into, out of, and across water.
- Stand against a wall and shoot. Look for a trail or flash on the far side, and for flickering bullet holes.
- Watch from a second player's screen: flash, trail, sound, and hit reaction should all show.
