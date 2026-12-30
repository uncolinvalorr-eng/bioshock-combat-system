# Choosing materials that go together

Part of `materials.md`. Read that first for what applies to every part.

Pairs of built-in materials for a wall, its trim, and its floor, and small built details. From the Roblox workshop "Building in Roblox Studio with
Realism" (April 2024, labeled video). Its presenter works by trying things, so these are their choices, not rules. "Ours" is untested unless it
says otherwise.

## Pairs shown

Read from the captions, then corrected against the video's pictures. The colors are as they look on screen.

| Look | Wall | Trim | Floor (video) |
|---|---|---|---|
| Plain hut | `WoodPlanks`, dark brown | `WoodPlanks`, darker still | `Concrete`, pale yellow-green |
| Modern room | White | Light brown, `SmoothPlastic` or `Metal` | `WoodPlanks`, pale brown |
| Darker modern room | `Pebble`, near black | `Wood`, dark blue | `Pavement`, blue-gray, with strips of plain `Fabric` in the same shade |
| Outside of a house | `Limestone`, dusty pink-brown | `Slate`, paler pink | `Cobblestone`, pale yellow, then a near-black `Concrete` road |
| Dark and rich | `Rock`, near black | `Wood`, near white | `Granite`, near black, with a dark green `Fabric` mat |
| Bathroom | White | `Metal`, dark | 4-stud tiles in two shades, `Metal` or `Plastic` |

**What the pairs share** (seen in the pictures): the trim always differs clearly from the wall in brightness, and only one surface in each pair has a
strong pattern. The mat's border is one side made once, copied, and turned.

## Pairs for our map

| Room | Wall | Trim | Floor (ours) |
|---|---|---|---|
| Foyer, atrium | `Marble` rgb(98, 104, 96) | `Foil` rgb(140, 114, 74), the brass that tested best | `Marble` rgb(74, 78, 76), a 4-stud tile of a second shade every other square |
| Arcade | `WoodPlanks` rgb(70, 50, 34) to 6 studs, plaster above | Same brass | `Marble` rgb(98, 78, 66), `Fabric` runner 6 wide |
| Pump rooms | `Concrete` rgb(92, 98, 90) | `Metal` rgb(50, 56, 54) | `Concrete` rgb(66, 80, 72) |

In gray (wall, trim, floor) these are 101, 117, 77, then 54, 117, 83, then 95, 54, 75, so every wall and floor differ by 20 or more (calculated).

## Rules

- **3 materials per room** (ours): wall, trim, floor. A 4th only on props.
- **Neighbors differ in 2 of these 3:** roughness, brightness (by 20 or more out of 255 in gray), and size of pattern (ours). Two busy patterns
  side by side, such as cobblestone against pebble, fight each other.
- **Trim hides the join.** Run it where wall meets floor, 1 stud high and 0.25 out from the wall (ours).
- **Try 3 versions side by side** on a 12 x 12 stud wall and floor before building the room (video: it lines up sample corners first).

## A detailed door from parts

The video's door is about 11 studs tall. Its order: wood slab, darker metal frame, a window of 4 lit `Neon` panes near the top with a metal cross
between them, a letter slot near the bottom, then a round knob on both sides, made of balls and a cylinder in a union.
Set the union's `SmoothingAngle` to 90 or 180, or its round faces look flat-sided (video), and turn on `UsePartColor` to recolor it.
Model doors that repeat in Blender instead (`modeling/modular-kit.md`).

## Workshop advice we don't follow

| It says | We do |
|---|---|
| Use PBR outdoors, not indoors | Use it wherever players look from 1 to 3 studs away. Our whole game is indoors |
| Put a displacement map in the metalness slot (as a trial) | Never. Roblox has no displacement slot, and the surface turns to metal |
| Light shafts from unions of neon parts | A stretched see-through part or a `Beam` (`lighting/indoors.md`) |
| Dust at `Rate` 200, `Lifetime` 10, `Size` 0.05, `Speed` 0.2 | That keeps 2,000 specks alive for one window. Same size and speed, but `Rate` 6, so about 60 |
| `BlurEffect` at 1 or 2 all the time | None. It softens enemies and text |
| Still water (`WaterWaveSize` 0, `WaterWaveSpeed` 0) as a mirror floor | Our water settings are one set for the whole place, and combat pools need to look like water |
| `Technology` Future | Newer Studio uses `LightingStyle` and `PrioritizeLightingQuality` instead |

It does agree with ours on this: `SurfaceAppearance` works only on a `MeshPart`, `ColorMap` and `NormalMap` make the most difference, `ShadowSoftness` stays
between 0 and 0.4, and PBR images need time to load, so give a loading screen 10 to 20 seconds at most.

## Check it worked

- In a gray screenshot, wall, trim, and floor are three different shades.
- From 2 studs away and from 60, the pattern still reads and doesn't shimmer.
- Turn graphics quality down to 1. The room still looks like the same place.
