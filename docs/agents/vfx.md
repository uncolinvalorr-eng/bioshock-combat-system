# Visual effects

How to make fire, smoke, fog, and explosions with particles. Read it before adding or changing a
`ParticleEmitter`. Property meanings are in Roblox's
[particle emitter](https://create.roblox.com/docs/effects/particle-emitters) page. Lamp glow, dust, and
light shafts are in `lighting.md`. Costs are in the `roblox-dev:roblox-performance` skill.

The methods and numbers come from two tutorials, one for fire and smoke and one for bursts, with their
settings read off the screen. Not tested here yet. Steam is not covered yet. The muzzle flash comes from a
third tutorial, and its code was run outside Roblox.

## Parts in their own files

Read only the ones the task needs.

| File | Read it when |
|---|---|
| `vfx/small-fire.md` | Adding a fire up to 4 studs high: a barrel, a torch, a flame in a hand. Also lists textures that come with Roblox |
| `vfx/fire-and-fog.md` | Adding a large fire, a burning object, or smoke in a room |
| `vfx/bursts.md` | Adding sparks, an explosion, or an impact |
| `vfx/lightning.md` | Adding lightning, an electric arc, or an electric power. Also has the limit on flashing lights |
| `vfx/rain-and-drips.md` | Adding rain outside, or water dripping from a pipe or ceiling |
| `vfx/weapon-effects.md` | Adding a muzzle flash or a sword hit |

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
- **`LightEmission` lights nothing around it.** Put a real light in the fire (`vfx/fire-and-fog.md`).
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
