# Terrain water and flooded rooms

Part of `water.md`. Read that first for what applies to every part.

## Terrain water settings

Select `Terrain` in the Explorer. The tutorial's green pond, at sunset:

| Property | Default | Pond |
|---|---|---|
| `WaterColor` | 12, 84, 92 | 48, 48, 35 |
| `WaterTransparency` | 0.3 | 0.7 |
| `WaterReflectance` | 1 | 0 |
| `WaterWaveSize` | 0.15 | 0 |
| `WaterWaveSpeed` | | 2 |

- **Set reflectance to 0 while choosing the color**, or the sky's color hides your changes. Then bring it
  back up if the place needs it.
- Even at 0 reflectance, the pond kept a bright glint from the sun.
- **For a flooded room lit by lamps (ours)**, use the tested values in the steps below,
  not the pond's, which look like mud indoors. Reflectance 0.3 lets lamps show on the surface.
- Some water settings show only while playing, or with Studio's Editor Quality Level at its highest.

**A flooded room, step by step (ours):**

1. Agree on the water level and round it to a multiple of 4 studs, since terrain comes in 4-stud blocks.
2. Make the walls around it at least 4 studs thick where players could see the edge.
3. Fill the room with `Terrain:FillBlock`, then set the look:

```lua
const terrain = workspace.Terrain
-- Center and size of the water, in studs.
terrain:FillBlock(CFrame.new(0, 2, 0), Vector3.new(40, 4, 60), Enum.Material.Water)
terrain.WaterColor = Color3.fromRGB(70, 96, 90)
terrain.WaterTransparency = 1
terrain.WaterReflectance = 0.3
terrain.WaterWaveSize = 0.05
terrain.WaterWaveSpeed = 4
```

   Tested in Studio on 2026-12-29: clear green water, with the floor and steps showing through. The first try, color 58, 54, 40
   with transparency 0.7, looked like opaque mud.
   **Extend the block 4 studs into the walls and the floor below.** Filled exactly to the walls, the water sloped down at its edges, to 1.55 studs
   too low beside the wall. Extended by one 4-stud block, all 4 measured points were level, even 0.3 studs from a wall. A player on the floor over the
   hidden water kept running normally (all tested 2026-12-29).
4. **Keep every step and floor off the water's level.** A top level with the surface flickers (z-fighting). Count the
   water as one more surface when checking for overlaps.
5. Add the wet band: a strip 0.5 to 1 stud tall above the surface, darker and smoother than the wall.

Limits: `WaterTransparency` and `WaterReflectance` go from 0 to 1, `WaterWaveSize` from 0 to 1 stud, and
`WaterWaveSpeed` from 0 to 100 waves a minute.
