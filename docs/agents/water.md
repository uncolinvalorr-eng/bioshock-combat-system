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
| `water/terrain-water.md` | Filling a room or a pool with water, or changing its color, clarity, or waves |
| `water/underwater.md` | Making the sea seen through a window |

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

## A puddle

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

## Phone and PC

- The water, its color, and its clarity stay the same on both, because players and enemies can be in it.
- Tag floating litter, extra splashes, and moving light patterns `FullGraphicsOnly` (see `lighting.md`).
- Large see-through surfaces stacked over each other are costly. Avoid looking through a window,
  fog, and water at once.

## In this project

Terrain made in Studio isn't saved to Git, since Rojo leaves the place's own `Workspace` content alone.
Before building with terrain water, agree with the person how it will be kept.
