# A small fire

Part of `vfx.md`. Read that first for what applies to every part.

A campfire, a burning barrel, a torch, or a fireball held in a hand: 2 to 4 studs high, built from four emitters on one `Attachment`. From MaskedFaces' "Roblox VFX Basics:
Simple Fire" (September 2024). Large and burning-building fires are in `vfx/fire-and-fog.md`. The video's look is bright and cartoonish, so the version for our world is ours. It ran in
Studio at scale 0.8 on an oil drum (builds Foundation23 and 24). It reads as a fire: a ragged top, separate sparks, and darker orange at the edges.

## The four layers (read from the video)

| Setting | Base | Spread flames | Second flame | Sparks |
|---|---|---|---|---|
| What it does | The body of the fire | Loose bits at the sides | Another shape, so it doesn't look repeated | Dots flying off |
| `Lifetime` | 1 to 1.5 | 1 to 1.5 | 1 to 1.5 | 1.75 |
| `Rate` | 15 | 15 | 20 | 25 |
| `Speed` | 3 | 3 | 3.5 | 8 |
| `SpreadAngle` | 15, -15 | 45, 45 | 15, -15 | 65, -65 |
| `Size` | 2.56 to 0 | 1.8 to 0 (measured from its graph) | Smaller than the base | 0, 0.56 at a fifth of its life, then 0 from halfway |
| Flipbook | 4x4, `OneShot` | 4x4 | 4x4, `OneShot` | None |

All four: `Rotation` -360 to 360, `RotSpeed` -50 to 50, `Brightness` 5, `Color` 255, 64, 0, `LightInfluence` 0. `LightEmission` is 0, except on the second flame, where the video tries 1.

- **`Size` shrinking to 0** makes the pointed top. It's the most important curve here.
- **`Squash`** on the base stays 0 until 90% of the lifetime, then rises to 0.9, so each flame stretches into a wisp before it goes.
- **Each layer needs a different texture.** The same one twice looks like one emitter with a higher rate.

## Why it turns yellow in the middle

The color is a deep orange, 255, 64, 0. `Brightness` 5 multiplies it: red is already full, and green goes from 64 to 320, so it's full too. Full red and green is yellow. Where a flame is thin, the
background shows through and it stays orange. So one color gives both.

That also means **`Brightness` sets the hue**. For 255, 64, 0 (calculated, before the place's own color effects):

| `Brightness` | Color in the middle |
|---|---|
| 1 | 255, 64, 0, red-orange |
| 2 | 255, 128, 0, orange |
| 3 | 255, 192, 0, amber |
| 4 or more | 255, 255, 0, pure yellow. It looks flat, with no detail inside |

**For our realistic world use 2 to 2.5** with that plain orange on a white texture (ours, untested). Our base layer uses a texture that is already orange, and needs less: **1.3**. In Studio, 2 made the
middle a white-yellow blob, and 1.3 kept detail inside, with `LightEmission` at 0.8 both times.

## Textures we already have

The video's textures come from a paid plugin. Don't buy it or use its texture ids without asking the person. These come with Roblox and need no upload. We looked at each file, and all four load in Studio:

| `Texture` | What it is |
|---|---|
| `rbxasset://textures/particles/explosion01_core_main.dds` | A soft orange fireball, 256 px. The best body for a flame |
| `rbxasset://textures/particles/fire_main.dds` | Thin, wispy flames, 256 px, dark, so it needs more brightness |
| `rbxasset://textures/particles/smoke_main.dds` | A soft white puff, 128 px |
| `rbxasset://textures/particles/sparkles_main.dds` | An eight-pointed star, 128 px. At 0.1 studs it reads as a dot |

None is a flipbook, so the flames turn and shrink but don't change shape. That's enough for a fire seen from 10 studs or more. For one the player stands next to, ask the person about a 4x4 flipbook.

The fireball texture is already orange. Give it a nearly white `Color`, or the two multiply into dark red.

## Code (ours)

```lua
const PARTICLES = "rbxasset://textures/particles/"

local function fadeOut(size: number): NumberSequence
	return NumberSequence.new(size, 0)
end

local function addLayer(attachment: Attachment, name: string, texture: string): ParticleEmitter
	const emitter = Instance.new("ParticleEmitter")
	emitter.Name = name
	emitter.Texture = PARTICLES .. texture
	emitter.Rotation = NumberRange.new(-360, 360)
	emitter.RotSpeed = NumberRange.new(-50, 50)
	emitter.LightInfluence = 0
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.1, 0.2),
		NumberSequenceKeypoint.new(0.7, 0.4),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Parent = attachment
	return emitter
end

-- `scale` 1 is a fire about 3 studs high.
local function addSmallFire(attachment: Attachment, scale: number)
	const base = addLayer(attachment, "Base", "explosion01_core_main.dds")
	base.Color = ColorSequence.new(Color3.fromRGB(255, 220, 180))
	base.Brightness = 1.3
	base.LightEmission = 0.8
	base.Lifetime = NumberRange.new(0.7, 1.1)
	base.Rate = 15
	base.Speed = NumberRange.new(2.5 * scale, 3.5 * scale)
	base.SpreadAngle = Vector2.new(15, 15)
	base.Size = fadeOut(2.5 * scale)

	const wisps = addLayer(attachment, "Wisps", "fire_main.dds")
	wisps.Color = ColorSequence.new(Color3.fromRGB(255, 130, 50))
	wisps.Brightness = 4
	wisps.LightEmission = 1
	wisps.Lifetime = NumberRange.new(0.8, 1.3)
	wisps.Rate = 12
	wisps.Speed = NumberRange.new(3 * scale, 4 * scale)
	wisps.SpreadAngle = Vector2.new(25, 25)
	wisps.Size = fadeOut(2 * scale)
	wisps.ZOffset = 0.2

	const sparks = addLayer(attachment, "Sparks", "sparkles_main.dds")
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 110, 20))
	sparks.Brightness = 4
	sparks.LightEmission = 1
	sparks.Lifetime = NumberRange.new(1, 1.75)
	sparks.Rate = 8
	sparks.Speed = NumberRange.new(4 * scale, 8 * scale)
	sparks.SpreadAngle = Vector2.new(35, 35)
	sparks.Drag = 1
	sparks.Size = fadeOut(0.12)

	const smoke = addLayer(attachment, "Smoke", "smoke_main.dds")
	smoke.Color = ColorSequence.new(Color3.fromRGB(45, 42, 40))
	smoke.LightInfluence = 1
	smoke.Lifetime = NumberRange.new(2, 3)
	smoke.Rate = 5
	smoke.Speed = NumberRange.new(3 * scale, 4 * scale)
	smoke.SpreadAngle = Vector2.new(8, 8)
	smoke.Size = NumberSequence.new(1 * scale, 4 * scale)
	smoke.ZOffset = -0.5

	const light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 140, 60)
	light.Brightness = 2
	light.Range = 14 * scale
	light.Parent = attachment
end
```

- Its four emitters keep about 50 particles alive. The video's four keep about 106.
- The video has no light and no smoke. Without a light, a fire looks pasted onto the room.
- **Flicker the light** on the client: `light.Brightness = 2 + 0.6 * math.noise(os.clock() * 5, 0.5)`. Skip fires more than 80 studs away.
  Measured in Studio: 1.68 to 2.28 over 3 seconds. It looked fine in still pictures.
- **On Phone:** keep `Base`, `Smoke`, and the light. Tag `Wisps` and `Sparks` `FullGraphicsOnly`. In Studio, the Phone preset turned those two off and Full turned them back on.
- **In a hand:** scale 0.3, `LockedToPart` on for the base and off for the rest, and no smoke, which would cover a first-person view.
- To put it out, set `Enabled` to false on each emitter and fade the light over 0.5 seconds. `Clear` makes it vanish at once.

## A burning oil drum (built in Studio)

| Part | Size in studs | Material and color |
|---|---|---|
| Drum, a cylinder | 2.2 wide, 3 high | `CorrodedMetal` |
| Two bands | 2.34 wide, 0.15 high | Not recorded |
| Coals, a disc on top | 1.9 wide, sticking out 0.04 so it doesn't z-fight | `CrackedLava`, 200, 104, 44 |

- Put the fire's attachment 0.3 above the rim, and use scale 0.8.
- Don't use `Neon` for the coals. At 150, 52, 14 it looked like flat red paint.
- There is no crackle sound yet. None of the sounds installed with Roblox fits, so ask the person for one.

## Not tested yet

Scale 0.3 in a hand, an enemy seen through the smoke from 3 studs, graphics quality 1, and the frame rate.

## Check it worked

- Look at it in the dark and in a lit room. It never becomes a flat yellow shape: you can see darker orange inside it.
- Take a screenshot. The top is ragged and pointed, not a round ball.
- Watch for 20 seconds. You can't spot the same flame twice in a row.
- Set the graphics quality to 1. It still reads as a fire.
- Stand 3 studs away in first person. The smoke doesn't hide an enemy behind it.
