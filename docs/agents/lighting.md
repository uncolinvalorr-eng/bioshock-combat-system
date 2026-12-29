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
| `FullGraphicsOnly` | Hidden or turned off | Short extra lights in a lamp, window fill spots, beams, lamp glow, dust, fake-shadow decals, `DepthOfFieldEffect`, `SunRaysEffect` |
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

## Starting values

From a tutorial's overcast late-afternoon outdoor scene. They are a starting point for that kind of
scene, not a preset: retune them for each place.

| Object | Values |
|---|---|
| `Lighting` | `Brightness` 4.5, `Ambient` 52, 52, 62, `OutdoorAmbient` 59, 60, 70, `ColorShift_Top` 197, 193, 154, `EnvironmentDiffuseScale` 0.21, `EnvironmentSpecularScale` 0.76, `ShadowSoftness` 0.2, `ClockTime` 16.08 |
| `Atmosphere` | `Density` 0.2 to 0.3, `Offset`, `Haze`, and `Glare` 0 |
| `ColorCorrectionEffect` | `Contrast` 0.1, `Saturation` -0.1, `TintColor` 255, 254, 246 |
| `BloomEffect` | `Intensity` 0.1, `Size` 7, `Threshold` 0.4 |
| `DepthOfFieldEffect` | `FarIntensity` 0.26, `FocusDistance` 275, `InFocusRadius` 50, `NearIntensity` 0 |

## Night outside

Day settings with `ClockTime` moved past 18 come out far too dark to play. Raise `Ambient` and make it
bluer, change `ColorShift_Top` from warm to pale blue, and raise `EnvironmentDiffuseScale` a little.
Hide the distance with more `Atmosphere` `Density`, not with blackness, and ease the contrast back.

Starting values (ours, not tested): `ClockTime` 0, `Brightness` 2, `Ambient` 60, 70, 95, `OutdoorAmbient`
70, 82, 110, `ColorShift_Top` 170, 190, 225, `EnvironmentDiffuseScale` 0.35, `Atmosphere.Density` 0.38, and
`ColorCorrectionEffect.Contrast` 0.05.

## Combat comes first

- Players must see enemies and attacks in the darkest corner and against the brightest sky. Raise
  `Ambient` before accepting unreadable shadows.
- Test both presets, and Studio's graphics quality low as well as high. Roblox lowers effects by itself
  on weak devices, PCs included, so the scene has to hold up without them.
- Indoors the sun does little. The mood comes from `Ambient` and local lights. For shadows, prefer
  narrow `SpotLight`s: shadow-casting `PointLight`s cost the most.
- For smoke and fog, use a few emitters with higher rates, not many small ones.

## In this project

`Lighting` is not in `places/main/default.project.json`, so changes made in Studio stay out of Git.
When the look is chosen, add `Lighting` to the project and keep its values in files. In JSON, colors go from 0 to
1, so divide each 0 to 255 number by 255. This is the outdoor scene from "Starting values", next to `Workspace`
in `tree`:

```json
"Lighting": {
  "$className": "Lighting",
  "$properties": {
    "Technology": "Future",
    "LightingStyle": "Realistic",
    "PrioritizeLightingQuality": true,
    "Brightness": 4.5,
    "Ambient": [0.204, 0.204, 0.243],
    "OutdoorAmbient": [0.231, 0.235, 0.275],
    "ColorShift_Top": [0.773, 0.757, 0.604],
    "EnvironmentDiffuseScale": 0.21,
    "EnvironmentSpecularScale": 0.76,
    "ShadowSoftness": 0.2,
    "ClockTime": 16.08
  },
  "Atmosphere": {
    "$className": "Atmosphere",
    "$properties": { "Density": 0.25, "Offset": 0, "Haze": 0, "Glare": 0 }
  },
  "ColorCorrection": {
    "$className": "ColorCorrectionEffect",
    "$properties": { "Contrast": 0.1, "Saturation": -0.1, "TintColor": [1, 0.996, 0.965] }
  },
  "Bloom": {
    "$className": "BloomEffect",
    "$properties": { "Intensity": 0.1, "Size": 7, "Threshold": 0.4 }
  },
  "DepthOfField": {
    "$className": "DepthOfFieldEffect",
    "$properties": {
      "FarIntensity": 0.26,
      "FocusDistance": 275,
      "InFocusRadius": 50,
      "NearIntensity": 0
    }
  }
}
```

Found in a test in Studio (December 2026):

- A place file built by Rojo needs `"Technology": "Future"` under `Lighting`, next to
  `"LightingStyle": "Realistic"`. Without it, the place opened as Soft, and the person got a Studio
  notice about a sunset lighting feature on every play. The likely cause is Roblox's retired
  Compatibility lighting.
- Game scripts can't set `LightingStyle`: it errors. Set it in the project file or in Studio.
- **Wait 15 seconds after pressing Play** before judging, changing, or taking a screenshot of the lighting. For about the first 10
  seconds our hall (`Realistic`) was black or half lit, with only `Neon` showing. We saw it in two runs in Studio on
  2026-12-29. The cause is unknown, and we haven't checked the Roblox app.

Don't insert free models or plugins from the Creator Store without asking the person. Check any free
model for scripts before keeping it.
