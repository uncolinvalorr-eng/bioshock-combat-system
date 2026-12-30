# Building maps

How to lay out and dress a map. Read it before building an area, a lobby, or scenery. The steps come
from two Roblox creators' tutorials in a bright, low-poly style. The layout order works for any style;
pick materials, colors, and props from this game's references.

This game's world is realistic, with classic Roblox avatars in it. Use the layout steps here, but take
materials from `materials.md` and shapes from `modeling.md` instead of the low-poly kit's flat colors.
Size everything to an avatar.

## Parts in their own files

Read only the ones the task needs.

| File | Read it when |
|---|---|
| `maps/planning.md` | Starting a new map, or deciding what it is, before drawing it |
| `maps/real-places.md` | Looking for layouts or references in real cities and buildings |
| `maps/top-down-drawing.md` | Sketching a layout, or turning someone's drawing into a map |
| `maps/team-layout.md` | Planning or changing the routes of a map two teams fight on |
| `maps/combat-areas.md` | Deciding what kind of fight each room holds, on a team map or against enemies |
| `maps/choke-points.md` | Placing or changing the spots where two teams meet |
| `maps/guiding-players.md` | Placing spawns, lights, or side ways, or when players get lost |
| `maps/pacing.md` | Deciding what each room is for, adding a hazard, or when a map feels the same all over |
| `maps/lobby.md` | Building a lobby or hub, a simple open-air map, or a fake doorway at a map's edge |
| `maps/blockout.md` | Building or changing the plain-box version of a map |
| `maps/finishing-order.md` | Deciding what to work on next between a plain-box map and a release |
| `maps/boxes-to-art.md` | Replacing a tested box map with real walls, floors, and doors |
| `maps/color.md` | Choosing colors for walls, floors, lamps, signs, or a team's area |
| `maps/tension.md` | Making a place eerie or scary, or changing the mood between rooms |
| `maps/story.md` | Giving a map a history, planning a story level, or teaching a new player through a level |
| `maps/set-dressing.md` | Filling a finished room with stains, props, and debris so it tells a story |

## Order of work

1. **Reference and scale.** Study a map in the same style, without copying it. Keep a character model
   in the scene to judge doors, ledges, and paths.
2. **Layout with plain parts.** Place the spawn near an edge or corner, so players discover the map as
   they cross it. Mark each point of interest.
3. **Ground and height.** Build it up in layers, and playtest the walk before decorating.
4. **Paths.** Link the spawn to every point of interest. A loop around the map with short inner
   links works well. Make the most important route the widest.
5. **Border.** Close the map with walls or cliffs. A second, taller row behind the first adds depth.
6. **Large props, then medium, then small.** Big trees and rocks first, pebbles and grass last. This
   avoids overfilling.
7. **Fences and lamps**, where someone would really put them: ledges, corners, doorways.
8. **Leave room** for shops, characters, and other game features. Empty spots there are intended.

## Sizes in studs

**The game is first person.** The eye is about 4.5 studs up, and players look at walls and props from 1 to 3 studs away.
Judge every room from that height in Studio, not from a high camera, and give the closest surfaces the most detail.

Roblox's defaults for a player: walks 16 studs a second and jumps 7.2 studs high. A classic avatar is about 5 studs
tall. The rest are our starting points, so check them with an avatar in Studio:

| Thing | Size |
|---|---|
| Doorway | 6 wide, 8 high |
| Corridor, no fighting | 10 wide, 12 high |
| Corridor or room for a fight | 20 wide or more, 14 high |
| Large hall | 60 x 80, 30 high |
| Wall thickness | 2, or 4 next to terrain water |
| Stair step | 1 high, 2 deep |
| Way out of a pit or pool where enemies fight | Steps the full width of the pit (`enemies/moving.md`) |
| Railing | 3.5 high |
| Low cover | 3.5 high. Full cover: 7 or more |
| Table, seat | 3 high, 2 high |
| Ledge a player must not jump onto | 9 or higher |
| Gap between points of interest | 5 to 10 seconds of walking, so 80 to 160 |

Set the Studio snap to 1 stud for walls and floors, 0.25 for props, and 15 degrees for rotation. Build wall and floor
pieces in multiples of 4, so a kit always lines up. `modeling/modular-kit.md` has the pieces and how corners fit.

## A small kit goes a long way

- **Ground pieces:** about eight flat, uneven eight-sided shapes. Scaled, rotated, and recolored, they
  make grass, paths, and platforms.
- **Rocks:** cut a sphere with Blender's Bisect tool (Fill on) until every side is flat. Six are
  enough. Squashed and shrunk, they become pebbles.
- **Trees:** three or four kinds. Rotate and resize copies so they don't look repeated.
  `modeling/trees.md` has the steps for making one.
- **Fences:** a few versions with slightly crooked rails. Don't mix kinds in one row.
- Export as FBX with each piece as its own object, or they arrive as one mesh. Recalculate normals first.

## Making it look good

- Use two or three shades of each material (grass, path, stone), and overlap shapes of each shade.
- Hide path edges and seams under grass pieces, rocks, and bushes. Put rocks where a cliff meets the
  ground.
- Sink props slightly into the ground, and check that none float.
- Break up any large area of one color with water, flowers, or a landmark.
- Small story details help: a fallen fence, a stump, a quiet corner.

## Ramps and winding paths

Keep slopes between 15 and 25 degrees; 30 still works. For a rounded corner or pillar, turn each copy by 45
degrees. Duplicate one part along the route and turn it on only one axis
at each step, then close the gaps with a resize-align plugin. Cover both sides with rocks.

## Roblox notes

- Anchor everything.
- Turn off `CanCollide` on bushes and grass, and keep them out of walking routes. Turn off
  `CastShadow` on small props.
- Don't union mesh pieces. In the tutorial, a path made that way looked fine in Studio and broke in the
  running game. Overlap the pieces at slightly different heights instead, so they don't flicker.
- Avoid z-fighting (see `modeling.md`). Walls, sills, and pillars that overlap must not share a
  face: make one slightly thinner, or end it where the other begins. Raise carpets and paths clearly
  above the floor, and give each layer its own height: 0.05 studs apart is enough (ours).
  For a map built from code, the playtest's `tools/map/check.luau` finds same-plane faces at any angle, closer than 0.015 studs.
- **Keep pools players fight in 1.5 studs deep.** At 4 studs they swim, and stay stuck on the way out until they jump (tested, 2026-12-29).
- `tools/map/measure.luau` prints walking times and the longest view, and fails when a spawn can be seen from outside.
- Reuse the same meshes instead of making near-duplicates. Trees built from many parts add up, so make
  one mesh for a tree that is copied often.
- For a lamp, use a Neon part plus a `PointLight` with a short range. No script is needed. `lighting/indoors.md` has exact
  values for a corridor lamp.
- The tutorial uses the older built-in textures by turning off `Use2022Materials` in
  `MaterialService`. It changes every built-in material in the place, so it is a style decision for
  the person. Roblox recommends the 2022 materials.
- Toolbox models can contain scripts. Check for them and remove them, and check the license.
- Things built in Studio aren't in Git until they are saved as files. See the `Workspace` note in
  `CLAUDE.md`.
