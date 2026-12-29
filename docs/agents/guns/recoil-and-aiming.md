# Recoil and aiming

Part of `guns.md`. Read that first for what applies to every part.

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
