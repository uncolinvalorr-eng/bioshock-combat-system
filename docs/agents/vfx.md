# Visual effects

How to make fire, smoke, fog, and explosions with particles. Read it before adding or changing a
`ParticleEmitter`. Property meanings are in Roblox's
[particle emitter](https://create.roblox.com/docs/effects/particle-emitters) page. Lamp glow, dust, and
light shafts are in `lighting.md`. Costs are in the `roblox-dev:roblox-performance` skill.

The methods and numbers come from two tutorials, one for fire and smoke and one for bursts, with their
settings read off the screen. Not tested here yet. Drips and steam are not covered yet. The muzzle flash comes from a
third tutorial, and its code was run outside Roblox.

## Flipbooks

Realistic fire and smoke need a **flipbook**: one texture holding a grid of animation frames. A single
still picture looks fake however it's tuned.

- **Set `FlipbookLayout` to the texture's grid**: `Grid2x2`, `Grid4x4`, `Grid8x8`, or `Custom` with
  `FlipbookSizeX` and `FlipbookSizeY` (the tutorial's flames were 16 by 5). The texture's size must
  divide evenly by the grid.
- **More frames move more smoothly but are blurrier**, since they share one texture. Use 8x8 for big,
  slow smoke and explosions, 4x4 for small flames.
- **Turn on `FlipbookBlendFrames`** to fade between frames.
- **`FlipbookFramerate` equal to the frame count** plays the whole animation in one second. Roblox's
  docs give a maximum of 30, yet the tutorial's Studio showed 64 and 80. Judge the speed by eye.
- **Pick the mode by the animation:**

| Texture | `FlipbookMode` | Also |
|---|---|---|
| Loops cleanly (steady flame) | `Loop` | `FlipbookStartRandom` on, so the flames don't move in step |
| Has a start and an end (explosion, puff) | `OneShot`, which fits the frames to the particle's `Lifetime` | `FlipbookStartRandom` off |
| Doesn't loop cleanly but must repeat | `Loop` | Fade `Transparency` in and out to hide the jump |

The tutorial used `Loop` with a `Lifetime` of 1 for explosions and didn't know what `OneShot` does.
`OneShot` is made for that case.

Don't take textures or models from the Creator Store, or from the tutorial's linked model, without
asking the person.

## Settings that matter most

- **Emit from a part to cover an area**, such as a thin invisible plate under a fire. Emit from an
  `Attachment` for a single point. Turn off `CanCollide`, `CanQuery`, `CanTouch`, and `CastShadow` on
  the plate.
- **Fade in and out.** Start and end `Transparency` at 1, or particles pop in and vanish.
- **Vary everything a little.** Use the envelope on `Size`, and ranges for `Rotation`, `RotSpeed`, `Speed`,
  and `Lifetime`. Repeated identical flames are the first thing players notice.
- **Fire glows, smoke doesn't.** Give pure flames high `LightEmission` (0.7 to 1). Give smoke about 0
  with `LightInfluence` near 1, so nearby lamps light it and it goes dark in the dark.
- **`LightEmission` lights nothing around it.** Put a real light in the fire (below).
- **Slow it down to make it look bigger.** Large fires move slowly: the big explosion used `TimeScale`
  0.35.
- **`Acceleration`** upward makes smoke rise. A little sideways makes it drift. `WindAffectsDrag`
  follows the place's wind instead, and only works with `Drag` above 0.
- **`Orientation`**: `FacingCamera` for smoke and explosions, `FacingCameraWorldUp` for flames, so they
  stay upright when seen from above.
- **`LockedToPart`** makes particles move with the part, for a torch in a hand. Leave it off for smoke, so
  it trails behind.
- **`ZOffset` sets which layer is in front.** It counts in studs toward the camera: smoke 0, flames
  higher. Keep it small. A large value draws the effect through walls and characters in front of it.

## Recipes

### Large fire

Stack thin plates, from the ground up. One emitter alone never looked right.

1. **Small flames** at the bottom, sparse.
2. **Fireball** texture above them, large and dense.
3. **A second, different explosion texture** a little higher, to blend fire into smoke.
4. **Smoke** on top, the most see-through layer, rising and slowly fading out.
5. **A light** at the base. The tutorial used `SurfaceLight`s on an invisible part. It lit the underside
   of the smoke, and the fire looked real because of it.

| Setting | Fireball layer | Smoke layer |
|---|---|---|
| `Rate` | 80 | 60 |
| `Lifetime` | 1 | 1 to 3. Longer trails further but leaves gaps |
| `LightEmission` / `LightInfluence` | 0.2 / 0.9 | about 0 / 0.9 |
| `Brightness` | 1.8 | |
| `Rotation` | -10 to 10 | -10 to 10, `RotSpeed` -5 to 5 |
| `Speed` | | 1 to 10 |
| `SpreadAngle` | 30, 30 | |
| `Acceleration` | 0.2, 2, -5 | Stronger upward |
| `TimeScale` | 0.35 | |
| `ZOffset` | 2 | 0 |

The fireball's `LightEmission` is low because its texture has dark smoke in it, which would glow.

### Burning building or object

- **Along the base:** two flame plates with different textures over each other, then a thin smoke plate.
  Without the smoke the scene looked empty.
- **In a window:** one flat plate the size of the opening with a looping fire texture: `Rate` 20,
  `Lifetime` 1 to 3, `Rotation` -15 to 15, `Speed` 0. Add a light in front of it that shines on the wall.
- **On the roof:** the same, with more smoke.

### Fog and smoke filling an area

A wide, flat, invisible plate with very large, faint particles: `Lifetime` 5, `Rate` 200, `Rotation`
-100 to 100, `RotSpeed` -10 to 10, `Speed` 0.5 to 1.5, `ZOffset` 3, `LightInfluence` 1. Weak `PointLight`s
inside give it depth, best at night.

- **200 a second for 5 seconds is 1,000 huge see-through layers.** That's the costliest effect here.
  Start at a tenth of the rate with larger particles. For fog across a whole map, use `Atmosphere`.
- It takes several seconds to build up after it starts. Call `:Emit()` once at the start to fill it.
- For clouds around a scene, place them around the edge, not over the play area.

### Burst: sparks, explosions, and impacts

A burst is several emitters in one `Attachment`, all with `Enabled` off, fired together once. The tutorial's
version was a stylized red explosion. Its values:

| Setting | Sparks | Glowing debris | Orbiting embers | Smoke | Rings |
|---|---|---|---|---|---|
| Texture | Soft streak | Soft dot | Off-center dot (below) | Soft puff | Thin ring |
| `Orientation` | `VelocityParallel` | `FacingCamera` | `FacingCamera` | `FacingCamera` | `VelocityPerpendicular` |
| `Lifetime` | 0.3 to 0.4 | 0.1 to 0.4 | 0.3 to 0.5 | 1.4 to 2.2 | 0.2 to 0.6 |
| `Speed` | 30 to 40 | 30 to 40 | 30 to 40 | 5 to 25 | 0.1 |
| `SpreadAngle` | 360, 360 | 360, 360 | 360, 360 | 45, 45 | 360, 360 |
| `Drag` | 1 | 1 | 1 | 1 | 0 |
| `Acceleration` | 0, -25, 0 | 0 | 0 | 0 | 0 |
| `Rotation` | 0 | -360 to 360 | -360 to 360 | -360 to 360 | -360 to 360 |
| `RotSpeed` | 0 | 0 | 350 | -50 to 50 | 1000 |
| `Brightness` | 12 | 12 | 12 | 0.1 | 2 |
| `LightEmission` | 1 | 1 | 1 | 0 | 1 |
| Particles per burst | 15 | 15 | 12 | Not shown | 5 |

- **Fast bits, slow smoke.** Sparks are gone in under half a second, while smoke lingers. Smoke that
  vanishes quickly looks fake.
- **Shrink glowing bits instead of fading them.** Raising `Transparency` dulls the glow. Curve `Size` from 0
  up to its peak at about a quarter of the lifetime, then back to 0, with an envelope for variety.
- **Smoke grows as it fades.** `Size` rises steadily. `Transparency` starts at 1, sits near 0.7 for most of
  the life, and returns to 1.
- **Make smoke puffs large.** Small ones that spread out look like separate balls.
- **Smoke that glows** is the usual mistake. `LightEmission` 0 and low `Brightness` fixed it. The tutorial
  left `LightInfluence` at 0. For our realistic world use near 1, so the room lights the smoke.
- **Two smoke layers, no more.** Put the second at `ZOffset` -0.1 so it sits behind. Pure black looked bad,
  so it became gray, and a third, red layer made the burst messy.
- **Rings need a little speed.** `VelocityPerpendicular` takes its direction from movement, so use 0.1 and
  not 0. The ring grows through `Size`, and fades at both ends.
- **Orbiting embers:** draw a small white dot away from the middle of a square black image. The particle
  spins around the image's center, so the dot circles. Further out means a wider orbit. The tutorial used a
  30 px dot on 1200 x 1200. `LightEmission` 1 makes the black disappear.
- **Stretch sparks with `Squash`**, together with `VelocityParallel`, so they read as streaks.

**Fire it from code.** `Rate` does nothing in a burst. The tutorial stores the amount in an `EmitCount`
attribute and previews it with a plugin, but Roblox ignores that attribute: our code has to read it and
call `:Emit()` on each emitter. Play it on each client, not the server, and preload the textures or the
first burst can be blank.

```lua
-- Client only. `template` is an Attachment holding the emitters, each with an EmitCount attribute.
local function playBurst(template: Attachment, parent: BasePart)
	const burst = template:Clone()
	burst.Parent = parent

	local longest = 0
	for _, child in burst:GetChildren() do
		if child:IsA("ParticleEmitter") then
			const count = child:GetAttribute("EmitCount")
			child:Emit(if typeof(count) == "number" then count else 10)
			longest = math.max(longest, child.Lifetime.Max / child.TimeScale)
		end
	end
	Debris:AddItem(burst, longest)
end
```

Preload once, from a spawned thread because it yields: `ContentProvider:PreloadAsync({ template })`.

The curves in numbers. The times are parts of the particle's life, from 0 to 1. Peaks marked "(ours)" are
starting points in studs:

| Curve | Value |
|---|---|
| Glowing bit `Size` | 0 at 0, 0.4 at 0.25 (ours), 0 at 1. Envelope 0.15 on the middle key |
| Smoke `Size` | 2 at 0, 6 at 1 (ours) |
| Smoke `Transparency` | 1 at 0, 0.7 at 0.15, 0.7 at 0.7, 1 at 1 |
| Spark `Squash` | 1.5 all the way (ours). Above 0 makes it taller and thinner |

In code, a curve is `NumberSequence.new({ NumberSequenceKeypoint.new(time, value, envelope), ... })`.

**Fitting it to this game** (our own advice, not tested):

- **Realistic explosion:** use the fireball flipbook for the body, and take only sparks, debris, and smoke
  from here. Color sparks from near white to orange. Leave out the rings and the orbiting embers.
- **Metal impact:** 5 to 10 sparks, one small gray puff, and a light that flashes for about 0.1 seconds.
- **Powers and abilities** can be stylized: this is where rings, orbiting embers, and strong colors belong.
- **A burst needs a light too.** Flash a `PointLight` in the spark color, or the room doesn't react. Start at
  `Brightness` 4, `Range` 12, `Shadows` off, and tween `Brightness` to 0 in 0.1 seconds. For an explosion, use 8,
  30, and 0.4 seconds.

### Muzzle flash

From NightTime Developments' tutorial (October 2024), with its settings read off the screen. Its effect is two emitters,
fire and smoke, in an invisible part at the barrel tip. It never opened the smoke's settings. Our settings and code worked in a
Studio playtest on 2026-12-29.

| Setting | Its fire | Our flash (ours) | Our smoke (ours) |
|---|---|---|---|
| `Lifetime` | 0.25 | 0.04 to 0.06 | 0.4 to 0.7 |
| `Rate` | 500, switched on and off | None. `EmitCount` 1 | None. `EmitCount` 2 |
| `Speed` | 10 | 0 | 2 to 4 |
| `SpreadAngle` | 10, 10 | 0, 0 | 15, 15 |
| `Rotation` | -180 to 180 | -180 to 180 | -180 to 180 |
| `RotSpeed` | -90 to 90 | 0 | -45 to 45 |
| `Color` | 61, 20, 0 | 255, 200, 120 | 120, 120, 120 |
| `Brightness` | 3 | 5 | 1 |
| `LightEmission` | 1 | 1 | 0 |
| `LightInfluence` | 0 | 0 | 1 |
| `Size`, start to end | Not shown | 0.6 to 0.8 | 0.2 to 1 |
| `Transparency`, start to end | Not shown | 0 to 0.3 | 0.7 to 1 |
| `ZOffset` | 1 | 0 | 0 |
| `LockedToPart` | Not shown | **On** | Off |
| `Orientation` | `FacingCamera` | `FacingCamera` | `FacingCamera` |

What its test footage shows, and the fix for each:

| Problem in the video | Cause | Do this |
|---|---|---|
| The flame hangs in the air when the gun moves | Particles live 0.25 seconds and aren't attached | `LockedToPart` on, and 0.06 seconds at most |
| Automatic fire is one steady glow | The emitters stay on while the button is held | One `:Emit()` for each shot |
| Aiming down the sights, fire and smoke cover the target | Too big, too many, and too long | One flash particle, two thin puffs. While aiming, half the size and no smoke |
| Nothing nearby lights up | No light | A `PointLight` for the shot |

Its code has more problems. The automatic version **connects new input listeners on every shot** and never disconnects
them, and it listens only to the mouse, so touch and gamepad get no flash. The single-shot version switches the emitters on
one after the other, waiting 0.1 seconds each, inside the firing function and after its wait between shots.

**Steps (ours):**

1. Put an `Attachment` named `Muzzle` at the barrel tip, in the gun's own part. It then needs no joint, no plugin, and no
   hiding, unlike the video's part. Point its front (-Z) out of the barrel, and set each emitter's `EmissionDirection` to `Front`.
2. Do this on both guns: the view model's, which you see, and the real one, which others see.
3. Add the two emitters, `Enabled` off, each with an `EmitCount` attribute. Add a `PointLight`: `Enabled` off, `Brightness` 2
   (4 washed out the gun beside it in our test), `Range` 12, `Shadows` off, `Color` 255, 200, 120.
4. Create the flash once when the gun is equipped, and play it from the same function that fires the shot and the recoil.
5. For your own shot, play it on the view model only. For someone else's, play it on their real gun.

```lua
type MuzzleFlash = {
	Bursts: { [ParticleEmitter]: number },
	Light: PointLight?,
	LightTime: number,
	Shots: number,
}

-- `interval` is the gun's time between shots.
local function newMuzzleFlash(muzzle: Attachment, interval: number): MuzzleFlash
	const bursts: { [ParticleEmitter]: number } = {}
	for _, child in muzzle:GetChildren() do
		if child:IsA("ParticleEmitter") then
			const count = child:GetAttribute("EmitCount")
			bursts[child] = if typeof(count) == "number" then count else 1
		end
	end
	return {
		Bursts = bursts,
		Light = muzzle:FindFirstChildWhichIsA("PointLight"),
		-- A fast gun keeps its light on between shots, so the room doesn't strobe.
		LightTime = if interval < 0.2 then interval + 0.05 else 0.05,
		Shots = 0,
	}
end

local function playMuzzleFlash(flash: MuzzleFlash)
	for emitter, count in flash.Bursts do
		emitter:Emit(count)
	end

	const light = flash.Light
	if not light or GuiService.ReducedMotionEnabled then
		return
	end
	flash.Shots += 1
	const shot = flash.Shots
	light.Enabled = true
	task.delay(flash.LightTime, function()
		-- A newer shot has its own timer.
		if flash.Shots == shot then
			light.Enabled = false
		end
	end)
end
```

- **Flashing light can trigger seizures.** The usual limit is 3 flashes a second over a large part of the screen, and a
  machine gun fires 10. That's why its light stays on, and why the flash itself must stay small.
- **Use a star or cone texture for the flash**, with four different shapes in a `Grid2x2` flipbook. Turn on
  `FlipbookStartRandom`, set `FlipbookFramerate` to 0 and `FlipbookMode` to `Loop`. Each shot then shows one random shape.
  Make our own texture, and preload it.
- **By weapon:** pistol 1 times the size, machine gun 0.8, shotgun 1.8 with 4 smoke puffs.
- **On Phone,** remove the smoke emitter before calling `newMuzzleFlash`. Keep the flash and the light.
- **Underwater,** use bubbles in place of the flash.
- **Ejected casings:** the video's pistol throws a bright yellow one across the view. Use dull brass, keep it out of the
  middle, show it on the client only, and keep 20 at most.

### Sword hit

From the combat tutorial: 1 slash mark and 8 of each other particle, in one `Attachment` on the target's
`HumanoidRootPart`, removed after 2 seconds. The slash mark is a single flat texture with a random `Rotation`.

## Cost and the two graphics presets

- **Every switched-on emitter is one draw call, whatever its rate.** Use fewer emitters with higher
  rates. The burning house, with dozens of parts for fire and light, slowed down the tutorial's Studio.
- **Particles alive = `Rate` x `Lifetime`.** What costs the graphics card is how much screen they cover
  and how deeply they overlap, so large smoke near the camera is the worst case.
- **Reuse flipbook textures.** They cost memory, and phones low on memory switch flipbooks off, so an
  effect must still read as a still picture.
- **On Phone, a fire keeps** one flame layer, one thin smoke layer, and its light without shadows. Tag
  the other emitters `FullGraphicsOnly` (see `lighting.md`).
- **Never tag a burst emitter**, one that is off and fired with `:Emit()`. The preset would switch it on
  permanently on PC. Have the code that fires it check `GraphicsClientService:GetPreset()` instead.

## Combat comes first

- Smoke and fire that hide enemies change the fight. Keep them thin at head height, and the same on
  both presets: don't tag smoke that a player could hide in.
- If fire deals damage, show the edge of the danger area with something besides particles. Roblox
  emits fewer of them on low graphics.
- Keep explosions short, and clear the view quickly.
