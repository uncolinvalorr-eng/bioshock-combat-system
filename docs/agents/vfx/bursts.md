# Bursts

Part of `vfx.md`. Read that first for what applies to every part.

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
