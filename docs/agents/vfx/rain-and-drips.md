# Rain and drips

Part of `vfx.md`. Read that first for what applies to every part.

Rain seen outside, and water dripping from pipes and ceilings inside. The rain settings are from SuperCatHeroes' "Great RAIN Particles in 5
Minutes or Less!" (December 2023), read off the screen. The drips and all code are ours. The drips
work in a Studio playtest (one player, one PC, 2026-12-29). The rain has not been tried here.

## Rain

Put a `ParticleEmitter` in an anchored, invisible part, 25 x 1 x 25 studs, above the area:

| Property | Video | Why |
|---|---|---|
| `EmissionDirection` | Bottom | |
| `Lifetime`, `Speed` | 1, 25 | Falls 25 studs, so the part belongs 20 to 25 above the ground |
| `Rate` | 500 | 0.8 drops a second for each square stud |
| `Size`, `Squash` | 0.2, 3 | Squash above 0 makes a drop thin and tall |
| `Orientation` | `FacingCameraWorldUp` | With `FacingCamera`, drops look like lying lines from above |
| `Color` | 197, 249, 255 | |
| `Transparency` | 1 at 0, about 0.45 from 0.2 to 0.8, 1 at 1 | Fades in and out instead of popping |
| `LightInfluence`, `LightEmission` | 0, 0.5 | Keeps an even brightness under any light |
| `LockedToPart` | On | Rain keeps up with a part that follows the player |
| `Texture` | `rbxasset://textures/particles/sparkles_main.dds`, the default | No upload needed |

**Changes for this game (ours):**

- **In dark places, set `LightInfluence` to 1 and `LightEmission` to 0.** The video's values make drops glow in a dark street.
- **Faster looks heavier.** For a storm, try `Speed` 60 and `Lifetime` 0.4, at the same height.
- **Rain is mostly heard.** Add a loop and roof sounds with `sound/ambience.md`.

### Following the player

The video moves the part above the player each frame. Two lessons from it:

- Set only the position: `CFrame.new(root.Position + Vector3.new(0, 20, 0))`. Copying the player's whole `CFrame` makes the rain spin as they turn.
- A large part with many emitters fills the map but was too costly. A small part that follows costs the same anywhere.

Its script has two problems. It stops for good when the character dies, since it never waits for the next one. Its rain also **falls through
roofs**, because particles don't stop at walls. Our map is mostly indoors, so place fixed rain parts outside windows and holes instead,
and don't use the following part near any roof.

## Drips from a pipe or ceiling (ours)

One falling drop, then a small splash at the moment it lands. A drop falls for `math.sqrt(2 * height / 196.2)` seconds: 0.32 from 10 studs and
0.38 from 14. A ray finds the landing spot before every drop, so it also lands on water, rubble, or a player passing under it.

```lua
const DROP_GRAVITY = 196.2
const DRAW_DISTANCE = 80
const MAX_FALL = 60

local function newDripEmitter(position: Vector3): (ParticleEmitter, Attachment)
	const attachment = Instance.new("Attachment")
	attachment.Parent = workspace.Terrain
	attachment.WorldPosition = position
	const emitter = Instance.new("ParticleEmitter")
	emitter.Enabled = false
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Orientation = Enum.ParticleOrientation.FacingCameraWorldUp
	emitter.Color = ColorSequence.new(Color3.fromRGB(197, 220, 215))
	emitter.LightInfluence = 1
	emitter.LightEmission = 0.2
	emitter.Parent = attachment
	return emitter, attachment
end

-- Drips from a point, forever. `onLand` can play a sound where the drop lands.
local function startDrip(from: Vector3, onLand: ((position: Vector3) -> ())?)
	const drop = newDripEmitter(from)
	drop.Speed = NumberRange.new(0)
	drop.Acceleration = Vector3.new(0, -DROP_GRAVITY, 0)
	drop.Size = NumberSequence.new(0.15)
	drop.Squash = NumberSequence.new(0, 2)
	drop.Transparency = NumberSequence.new(0.3)

	const splash, landing = newDripEmitter(from)
	splash.Speed = NumberRange.new(3, 6)
	splash.SpreadAngle = Vector2.new(50, 50)
	splash.Acceleration = Vector3.new(0, -40, 0)
	splash.Lifetime = NumberRange.new(0.12, 0.22)
	splash.Size = NumberSequence.new(0.08)
	splash.Transparency = NumberSequence.new(0.4, 1)

	task.spawn(function()
		while true do
			task.wait(0.8 + math.random() * 2.2)
			const camera = workspace.CurrentCamera
			if not camera or (camera.CFrame.Position - from).Magnitude > DRAW_DISTANCE then
				continue
			end
			const hit = workspace:Raycast(from, Vector3.new(0, -MAX_FALL, 0))
			if not hit or hit.Distance < 0.5 then
				continue
			end
			const fallTime = math.sqrt(2 * hit.Distance / DROP_GRAVITY)
			drop.Lifetime = NumberRange.new(fallTime)
			landing.WorldPosition = hit.Position + Vector3.new(0, 0.05, 0)
			drop:Emit(1)
			task.wait(fallTime)
			splash:Emit(4)
			if onLand then
				onLand(hit.Position)
			end
		end
	end)
end
```

- Run it on the client. Start `from` 0.1 studs under the pipe.
- **Tested:** 4 drips made 6 or 7 drops each in about 15 seconds, over the pool and over dry floor. Drop and splash both show clearly from about
  7 studs. The splash's timing was not checked frame by frame.
- **Sound:** never replay a one-shot for a steady leak. We replayed `impact_water.mp3` every 0.4 seconds at 18 leaks, and the person
  found it unbearable (playtest, 2026-12-29). Give a leak one looped recording that plays only while the camera is near, at a
  `PlaybackSpeed` of 0.9 to 1.1 picked once per leak. Give a drip a short recording, played once per drop. The CC0 recordings are
  in `art/sounds/`, at `Volume` 0.12 (ours, untested). Check: stand still by a leak for a minute, and no repeat stands out.
- The foundation's `Presentation/DripSystem` drips from every part tagged `Drip`.
- Use 1 to 3 drips in a room, each where a stain or puddle explains it (`maps/set-dressing.md`). Vary the gap, so they don't tick like a clock.
- A steady leak is the same drop with `Enabled` on and `Rate` 12 (ours). A burst pipe needs a `Beam` or a flipbook.
- **A spray through cracked glass or a pipe** is the tag `LeakJet`: `Speed` 13, `Rate` 70, `SpreadAngle` 3, 3, `Squash` 1.5, and the same gravity. From 7 to 12.5
  studs up it lands 3 to 5 studs out after 0.24 to 0.33 seconds (calculated against the map). Not seen in Studio yet.
- Don't tag these emitters `FullGraphicsOnly`: that would switch them on for good (`vfx.md`).

## Check it worked

- Rain: look straight down and straight up. Drops stay upright, and none stop in the air above the ground.
- Stand inside, next to a window. No drop may cross the glass or the roof.
- Drip: record it and step through frames. The splash starts within 1 or 2 frames of the drop reaching the floor, and no drop passes below it.
- In a dark corner, a drop must not glow.
