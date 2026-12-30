# Lighting and visual fidelity

How to light this game. Read it before changing `Lighting`, the sky, post-processing, or local lights.
Property meanings are in Roblox's
[global lighting](https://create.roblox.com/docs/environment/lighting),
[atmosphere](https://create.roblox.com/docs/environment/atmosphere), and
[post-processing](https://create.roblox.com/docs/environment/post-processing-effects) pages.
The `roblox-dev:roblox-performance` skill covers what each effect costs.

## Parts in their own files

Read only the ones the task needs.

| File | Read it when |
|---|---|
| `lighting/indoors.md` | Lighting any room, corridor, or window, or adding light shafts and dust |
| `lighting/outdoors.md` | Lighting an outdoor scene by day or by night. Has starting values for `Lighting` and each effect |
| `lighting/low-quality.md` | A room goes dark by itself, or lamps vanish at low graphics quality |
| `lighting/project-file.md` | Putting `Lighting` in the Rojo project, or the light looks wrong when a place opens |

## Look

The world is realistic, and the people in it are classic-looking Roblox avatars (see `characters.md`).
Judge the light with an avatar standing in the scene.

The mood, colors, and final values aren't chosen yet. Choose them with the person from their references,
together with the style in `ui-design.md`, so the UI and the world match. Then record them here.

## Two graphics presets

Build every scene for PC and console first, then tag what phones should lose. `GraphicsSystem` (in
`Systems/Presentation`) picks the preset on each player's device: **Phone** for a touch screen with no
mouse (phones and tablets), **Full** for everything else.

| Tag | On Phone | Put it on |
|---|---|---|
| `FullGraphicsOnly` | Hidden or turned off | Short extra lights in a lamp, window fill spots, beams, lamp glow, dust, fake-shadow decals, `BloomEffect`, `DepthOfFieldEffect`, `SunRaysEffect`, small scenery outside the map |
| `FullGraphicsShadows` | Stays, casts no shadow | Lights whose shadow is only for looks, small props |

Tag the light, beam, emitter, decal, part, or effect itself, not the folder or model around it. Leave it
switched on in Studio, and don't switch a tagged object from another script: the preset sets it.

| | Phone | Full (PC and console) |
|---|---|---|
| Lights per lamp | One, plus a long weak one where the room needs it | Two or three layered |
| Shadows from local lights | None, or one key `SpotLight` per room | The main light of each lamp, plus several window spots |
| Beams, glow, dust | One or two that matter to the mood | Wherever the look needs them |
| Fake shadows | Room corners only | Corners, furniture, and pictures |
| Depth of field, sun rays | Off | On when the look uses them |

These amounts are starting points, not measurements. Full still has a limit: when a room drops under
60 FPS on an ordinary PC, cut the shadows of `PointLight`s first, then overlapping see-through layers.

**Never tag anything that changes what a player can see in a fight**: a lamp that lights an enemy, or
fog that hides one. Both presets keep the same `Ambient`, fog, and main lights, so neither device has an
advantage. Check each room in both presets.

`GraphicsClientService:SetPreset("Phone" or "Full")` switches while playing, for a future settings menu.

## Order of work

Light a scene that already has its real buildings and materials: good textures and shapes do as much
as the lighting. Go in this order, because each step changes how the next one looks.

1. **Clear out** old skies, atmospheres, and effects, so nothing hidden affects the result.
2. **Sky.** Pick one that fits the mood, then rotate it with `SkyboxOrientation`. This turns only
   the sky images. The sun is separate and moves with `ClockTime` and `GeographicLatitude`, so
   line up a sun painted into the sky with the real one.
3. **`LightingStyle` = Realistic**, before tuning anything else. It changes how shadows look, and
   `ShadowSoftness` works only in this style.
4. **Atmosphere.** Low `Density`, enough to separate near from far. `StartDistance` keeps the space
   around the player clear.
5. **Shadows cool, sun warm.** Give `Ambient` and `OutdoorAmbient` a dark, slightly blue color and
   `ColorShift_Top` a pale warm one. Raise `Brightness` for more contrast between them.
6. **`EnvironmentDiffuseScale` low** for deeper shadows, **`EnvironmentSpecularScale` high** so metal and
   smooth surfaces still reflect. Lowering the first makes the warm tint stronger, so ease
   `ColorShift_Top` back afterward.
7. **Color correction**, in small steps: a little contrast, slightly less saturation, a tint close
   to white. Leave its `Brightness` at 0, since it lifts the shadows too.
8. **Bloom**, barely visible.
9. **Depth of field** only on the far distance, with `NearIntensity` at 0. Never use `BlurEffect` for
   this: it blurs everything equally.

After each step, toggle the effect off and on. If the scene looks better without it, remove it.

## Combat comes first

- Players must see enemies and attacks in the darkest corner and against the brightest sky. Raise
  `Ambient` before accepting unreadable shadows.
- Test both presets, and Studio's graphics quality low as well as high. Roblox lowers effects by itself
  on weak devices, PCs included, so the scene has to hold up without them.
- Indoors the sun does little. The mood comes from `Ambient` and local lights. For shadows, prefer
  narrow `SpotLight`s: shadow-casting `PointLight`s cost the most.
- For smoke and fog, use a few emitters with higher rates, not many small ones.

## In this project

- `Lighting` isn't in the project file yet. `lighting/project-file.md` has what to add, and what we found when testing it.
- **Wait 30 seconds after pressing Play** before judging the lighting (30 is ours). It starts dark and shiny, and becomes brighter and more matte between about 10 and 25 seconds.
- **Check every room in both looks,** the early one and the later one. Details are in `lighting/project-file.md`.

Don't insert free models or plugins from the Creator Store without asking the person. Check any free
model for scripts before keeping it.
