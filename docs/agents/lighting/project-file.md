# Keeping the lighting in the project file

Part of `lighting.md`. Read that first for what applies to every part.

## In this project

`Lighting` is not in `places/main/default.project.json`, so changes made in Studio stay out of Git.
When the look is chosen, add `Lighting` to the project and keep its values in files. In JSON, colors go from 0 to
1, so divide each 0 to 255 number by 255. This is the outdoor scene from "Starting values" in `lighting/outdoors.md`, next to `Workspace`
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
- **The look changes by itself after pressing Play.** Studio's graphics quality is on Automatic. With no effects playing, a playtest starts dark and shiny. Between
  about 10 and 25 seconds it turns brighter and more matte, starting at the far end of the room and moving toward the camera. No light and no `Lighting` property
  changes. So check a room in both looks, and wait 30 seconds (ours) before judging, changing, or taking a screenshot of the lighting.
- An earlier note, which may be the same thing: for about the first 10
  seconds our hall (`Realistic`) was black or half lit, with only `Neon` showing. We saw it in two runs in Studio on
  2026-12-29. The cause is unknown, and we haven't checked the Roblox app.
- **Later the same day** we found the likely cause of both dark starts, and what to do: `lighting/low-quality.md`.
- **Seen once:** in one of five starts, all lighting vanished for at least 3 seconds, `Ambient` too, while neon, fire, and UI stayed visible. Then it came
  back. The lights and the `Lighting` properties read normal afterward. Brief lights alone, bolts alone, and two exact repeats didn't bring it back. Don't build a rule on
  this. If it happens again, note the time since Play and what was on screen.
