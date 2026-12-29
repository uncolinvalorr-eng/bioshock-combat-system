# Outdoor values, day and night

Part of `lighting.md`. Read that first for what applies to every part.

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
