# Lighting indoors

Part of `lighting.md`. Read that first for what applies to every part.

## Indoors

From two tutorials: one lit a hallway as day, sunset, and night, the other lit a living room and a
horror corridor. Not tested here yet.

1. **Take the default fill light away first.** `EnvironmentDiffuseScale` near 0 (the video used 0.1)
   did the most: the hallway went from evenly gray to dark, with the window light standing out.
2. **Tint `Ambient` to the mood**, dark and only slightly colored: warm for day or sunset, blue or
   purple for night. It fills every corner no lamp reaches. `OutdoorAmbient` hardly shows inside.
3. **Aim the sun through the windows** with `ClockTime` and `GeographicLatitude`, until the window's
   shape lands on a wall or floor. With no windows, skip this and use lamps.
4. **Match the window view.** Tint `Atmosphere` the same way, with a little `Glare` and `Haze`, and add
   weak `SunRaysEffect`. A smaller `SunAngularSize` on the `Sky` (about 5) keeps the sun from looking huge.
5. **Place lamps.** Use a Neon part for the bulb, holding an `Attachment` with a `PointLight` inside.
   The attachment lets you move the light's center off the bulb, so the fixture doesn't block it.
   Start at `Brightness` 0.5 to 1 with a faint warm color.
6. **Mix two color temperatures.** The night version worked because a warm lit area sat beside a
   cold blue dark one. A single color everywhere looks like a filter.
7. **Add light shafts, dust, and soft shadows** (below), then props. The empty hallway looked
   unfinished until it had a table, a plant, and pictures.

| Setting | Day hallway in the video |
|---|---|
| `Lighting` | `Brightness` 3, `Ambient` 56, 53, 43, `OutdoorAmbient` 52, 48, 41, `EnvironmentDiffuseScale` 0.1, `EnvironmentSpecularScale` 0, `ShadowSoftness` 0.2 |
| `SunRaysEffect` | `Intensity` about 0.5 while being adjusted, `Spread` 0.1 |
| `ColorCorrectionEffect` | `Contrast` 0.1, `TintColor` orange for sunset |

Where this game should differ from the video:

- **Keep `EnvironmentSpecularScale` up** (0.5 or more) in rooms with metal or wet floors. At 0 they lose
  their reflections and look like plastic.
- **Skip the `BlurEffect`** of 3 to 5. It softens enemies and text too.
- **Don't turn on `Shadows` for every light.** Give them to the main light in each lamp, and tag it
  `FullGraphicsShadows` unless phones need the shadow too.
- **Don't let lamps wash out the walls.** In the video, the lamps turned the near walls flat yellow.
  Lower the brightness or range until the wall's texture shows.

### Rooms lit only by lamps

For a dark corridor with no daylight. The horror corridor used `EnvironmentDiffuseScale` 0.2,
`EnvironmentSpecularScale` 0.9 so metal still reflects, a very dark `Ambient`, and `LightingStyle`
Realistic.

**Pick the light by the shape of the lamp:**

| Lamp | Light |
|---|---|
| Bare bulb, candle, fire | `PointLight` |
| Shaded lamp, flashlight, downlight | `SpotLight` |
| Tube, panel, sign, screen | `SurfaceLight`. It lights from the whole face, as a rectangle whatever the part's shape |

- **Layer two lights in one lamp.** A single `PointLight` ends in an ugly edge. Use one short and
  brighter, one long and dimmer, for a soft fade. The same works for spotlights.
- **A hanging bulb gets both kinds:** a weak `PointLight` for the walls and a stronger `SpotLight`
  pointing down as the main light. Give them separate attachments, and put the point light's lower
  than the bulb, so it doesn't burn a bright spot into the ceiling.
- **Set a spotlight's `Range` to just reach the floor** or wall it points at. A longer range makes a
  hard-edged pool.
- **Keep lamp colors pale.** Room lamps are a very faint yellow. Only fire is a deep orange.
- **Break up the row of ceiling lamps.** Add light at other heights: a table lamp, a dropped
  flashlight, a bright doorway at the end. The corridor's far door, lit white, gave players
  somewhere to look and a shape to see enemies against.
- **Fake bounced light.** Roblox doesn't bounce light, so put a weak, wide `PointLight` with no
  shadows in a corner near a real lamp or window, never where no light could come from.
- **Walls that leak light** are too thin. Make them thicker.
- **Layer freely on Full, sparingly on Phone.** Keep the main light and the one that reaches farthest on both presets. Tag the
  short and decorative ones `FullGraphicsOnly`, and make sure enemies are still visible without them.

### Daylit rooms

From a tutorial that lit a living room with one large window (values read off the screen, not tested
here).

- **Window light from many spots.** The room used about seven invisible parts outside the window, each
  with a shadow-casting `SpotLight`, at slightly different positions and angles. Their shadows overlap
  into soft, rich ones that a single light can't make. Keep one on Phone and tag the others
  `FullGraphicsOnly`.
- **Softer sun shadows:** add `Clouds` under `Terrain` and raise `Cover` and `Density`. This works together
  with `ShadowSoftness`.
- **Light only from where it could come from:** the window, a lamp, a screen.
- **Small props finish the room:** books, plants, vases, a clock, wall sockets, shoes.
- **Shadow decals, in this order:** a line gradient along each crease between wall, ceiling, and floor;
  a round one under each object and each table leg; a blurred square behind pictures and screens. Tint
  a white gradient black, then raise `Transparency` until it's barely there.

| Object | Values |
|---|---|
| `Lighting` | `Brightness` 4.23, `ColorShift_Top` 205, 225, 245, `OutdoorAmbient` 70, 70, 70, `EnvironmentDiffuseScale` 0.3, `EnvironmentSpecularScale` 0.68, `ClockTime` 16.77, `GeographicLatitude` 28.951, Realistic, `PrioritizeLightingQuality` on |
| `Atmosphere` | `Density` 0.3, `Offset` 0.25, `Color` 199, 199, 199, `Decay` 106, 112, 125, `Glare` and `Haze` 0 |
| `BloomEffect` | `Intensity` 0.1, `Size` 11, `Threshold` 0.4 |
| `ColorCorrectionEffect` | `Contrast` 0.1, `Saturation` -0.1, `TintColor` 231, 246, 255 |

### Corridor lamp in exact numbers (ours)

The tutorials showed these setups without reading out every number. These are our starting points, for a ceiling
12 studs high. Tried in Studio on 2026-12-29 with the bulb 12 studs up under a 16-stud ceiling: moody, and still readable.

- **Keep the long `PointLight` on Phone.** Tagging it `FullGraphicsOnly` made Phone far too dark to see enemies, so the short one
  has the tag now. Seen in Studio after the swap: on Phone, enemies 20 to 60 studs away are readable.
- Material colors under about 40 go pure black in this light. Keep dark trim near 60.
- `CorrodedMetal` stays bright orange whatever `Color` it has. Use another material or a texture for dull rust.

| Object | Values |
|---|---|
| Bulb part | `Material` Neon, `Color` 255, 236, 200, `CastShadow` off |
| `PointLight`, short, tag `FullGraphicsOnly` | `Brightness` 0.8, `Range` 10, `Shadows` off |
| `PointLight`, long, on both presets | `Brightness` 0.4, `Range` 22, `Shadows` off |
| `SpotLight`, main | `Brightness` 2, `Range` 14, `Angle` 90, `Face` Bottom, `Shadows` on |
| Fill for bounced light, tag `FullGraphicsOnly` | `PointLight`, `Brightness` 0.25, `Range` 30, `Shadows` off |
| All lamp lights | `Color` 255, 244, 224. Fire: 255, 140, 60 |
| Point light's `Attachment` | 1 stud below the bulb |
| Glow `ParticleEmitter` | `Size` 3, `Transparency` 1 at 0, 0.85 at 0.5, 1 at 1, `Speed` 0, `Lifetime` 2, `Rate` 2, `LightInfluence` 1, `TimeScale` 0.9 |
| Dust `ParticleEmitter` | `Size` 0.05, `Rate` 6, `Lifetime` 6 to 10, `Speed` 0.1 to 0.4, `SpreadAngle` 180, 180, `LightInfluence` 1 |
| Shaft `Beam` | `Width0` 1, `Width1` 12, `FaceCamera` on, `Segments` 10, `Transparency` 0.85 at the lamp to 1 at the floor |
| Fake shadow decal | `Transparency` 0.6 under furniture, 0.8 in corners, on a part 0.02 to 0.05 studs off the surface |
| Room | `Ambient` 22, 26, 32, `EnvironmentDiffuseScale` 0.2, `EnvironmentSpecularScale` 0.9 |

A `Range` can't go above 120 studs. A `SpotLight` aims by the part's `Face`, so turn the part or the
`Attachment` to aim it.

### Light shafts, dust, and fake shadows

- **Light shaft:** a stretched part per window pane or lamp, tilted along the light, with
  `Transparency` about 0.95 and the light's color. It looks like light in dusty air at little cost.
  Its hard edges show up close, so keep shafts out of the player's path.
- **Better shaft for a lamp:** a `Beam` between two attachments, one on the lamp and one on the floor. It
  always turns to face the camera and has soft edges. Set `TextureMode` to Stretch, `TextureLength` 1,
  `LightInfluence` 1, and `LightEmission` 1. Make it slightly see-through at the top and fully
  invisible at the floor, so no seam shows. Match its widths to the spotlight's `Angle`. It needs a
  soft gradient texture.
- **Glow around a lamp:** an `Attachment` holding a `ParticleEmitter` with a soft round texture, facing the
  camera, `Speed` 0, `Lifetime` 2, `Rate` 2, `LightInfluence` 1, and `TimeScale` a little under 1. Fade it from
  invisible to faint and back to invisible, with start and end sizes the same. Otherwise it flickers
  each time a particle appears.
- **Dirty lamps:** a grimy, see-through decal over the Neon part darkens its edges, so it looks like old
  glass instead of a flat white block.
- **Dust:** one invisible part filling the shaft, with a slow, sparse `ParticleEmitter` of tiny specks.
- **Fake contact shadow:** a dark, see-through part or decal under tables, sills, and pipes, where the
  engine leaves it too bright. A blurred square suits boxes and a blurred circle suits round things.
- **Dark corners:** a faint dark-edged (vignette) decal on the floor and ceiling, and a faint gradient up
  the walls. Put each on a thin invisible part just off the surface. If you notice the decal itself,
  it's too strong.
- Shade the places players stop and look, not every prop in a large map.
- Turn off `CanCollide`, `CanQuery`, `CanTouch`, and `CastShadow` on all of these. Otherwise they stop
  players, block attack raycasts, and throw shadows of their own.
- **Watch for flicker.** Don't let a shaft or shadow part share a surface with a wall, a floor, or
  another shaft. Leave a small gap. Keep the number of overlapping see-through layers low, since each
  one is drawn again.
