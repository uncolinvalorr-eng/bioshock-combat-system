# Water

How to make water look real: pools, flooded rooms, puddles, and the sea outside a window. Read it
before adding water. Property meanings are in Roblox's
[terrain water](https://create.roblox.com/docs/parts/terrain#water-appearance) section.

The advice comes from one tutorial, with its settings read off the screen. Items marked **(ours)** are
this guide's own, for this game. Only the flooded room and the puddle have been tried in Studio (2026-12-29, one PC).

## Parts in their own files

Read only the ones the task needs.

| File | Read it when |
|---|---|
| `water/caustics.md` | Adding the moving light that water throws on ceilings, walls, and floors |

## What makes water look real

1. **Finish the bottom first.** Shallow water is clear, so players see the floor, walls, and anything
   sunk in it. Texture and dress them before adding any water.
2. **Water is rarely blue.** Take the color from what's in it, from a photo of the same kind of place:

| Water | Color |
|---|---|
| City river, runoff | Brown or gray |
| Pond with algae | Dark green, close to black |
| Moving river | Clear with a little brown, from the dirt it carries |
| Open water at night | Black |
| Clean pool, deep sea by day | Blue or teal |
| Flooded rusty room **(ours)** | Clear, with a little brown or green |

3. **Depth hides the bottom.** Shallow edges are clear and deep parts fade into the water's color. A
   small pool that's solid blue looks fake.
4. **Turn reflections down outdoors.** At full strength, water mirrors the sky and hides the bottom.
   Strong reflections suit closed rooms, such as an indoor pool.
5. **Match the movement to the place.** Still indoor water barely moves. Flowing water needs something
   that shows the flow, such as foam where an object blocks it.
6. **The surroundings tell the same story.** Grime, stains, and growth sit where the water would leave
   them. **(ours)** In a flooded room, add a dark wet band and a stain line just above the surface.

## Pick the kind of water

| Use | Make it with |
|---|---|
| Water players swim or wade in | Terrain water |
| Buckets, sinks, fountains, small basins | A part with the `Glass` material, high `Transparency`, tinted brown or gray |
| Large water nobody enters, on a tight budget | A flat part with the `Foil` material |
| Waterfalls, leaks, splashes | Particles or beams (`vfx.md`). Keep them dim: bright ones look pasted on |
| Puddles and wet floors **(ours)** | A floor material with low roughness, or a thin smooth part, not terrain |

- **All terrain water in a place shares one color, clarity, and wave setting.** Set it for the main body
  of water and build the odd ones out from parts.
- **`Glass` hides other see-through things behind it**, including particles and decals on see-through
  parts. Don't use it over water with bubbles or fake shadows in it.
- **Terrain works in 4-stud blocks**, so the water's edge won't follow thin walls or small shapes. The
  tutorial's pond overflowed until the whole build was moved up to meet it. Plan the water level first,
  and make walls around water thick.
- **Avoid flicker:** keep a flat water part a little above the floor and off the walls' faces, never level
  with another surface.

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

**Puddle (ours, tested):** a part 0.05 studs thick, its top 0.03 studs above the floor, with a `SpecialMesh` whose
`MeshType` is `Sphere` for a round edge. `Material` SmoothPlastic, `Transparency` 0.6, `Color` 22, 26, 26, `CanCollide` and
`CastShadow` off. It looks dark and damp, but not like a mirror. Don't use Glass: it showed as a solid white slab in a dark room. For a painted puddle in a texture,
use roughness 0.05 to 0.15 for the water and 0.6 or more for the dry floor.

## Finishing the surface

- Float things on it: large groups first, then medium, then small, unevenly spread. The pond used lily
  pads. **(ours)** Here it would be paper, planks, bottles, or an oil film.
- Check scale by standing a character next to it.
- To calm a prop's color, tint it with the opposite color. This shifts its other colors too: it turned
  blue flowers purple. If the result is wrong, use another prop.

## Underwater views (ours)

For the sea through a window. In the tutorial's gallery, the best underwater scenes had these:

- Fog in the water's color that swallows everything past the middle distance. Start with `Atmosphere.Density`
  0.45, `Color` 60, 110, 115, and `Decay` 10, 35, 45.
- Very few lights, each with a visible glow, so buildings show as dark shapes.
- A moving pattern of light on the surface or walls (`water/caustics.md`).
- Seaweed or coral close to the glass, for depth.

Players can't go there, so build it from cheap shapes and fog instead of real water.

## Phone and PC

- The water, its color, and its clarity stay the same on both, because players and enemies can be in it.
- Tag floating litter, extra splashes, and moving light patterns `FullGraphicsOnly` (see `lighting.md`).
- Large see-through surfaces stacked over each other are costly. Avoid looking through a window,
  fog, and water at once.

## In this project

Terrain made in Studio isn't saved to Git, since Rojo leaves the place's own `Workspace` content alone.
Before building with terrain water, agree with the person how it will be kept.
