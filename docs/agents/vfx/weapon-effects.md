# Weapon effects

Part of `vfx.md`. Read that first for what applies to every part.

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
