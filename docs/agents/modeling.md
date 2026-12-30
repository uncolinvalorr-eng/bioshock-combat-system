# 3D modeling

How to make meshes for this game in Blender. Read it before modeling, fixing, or exporting a mesh.
Roblox's rules come from its
[mesh specifications](https://create.roblox.com/docs/art/modeling/specifications) and
[export settings](https://create.roblox.com/docs/art/modeling/export-requirements).

## Parts in their own files

Read only the ones the task needs.

| File | Read it when |
|---|---|
| `modeling/art-deco.md` | Making Art Deco pillars, trim, sunbursts, signs, or lamps |
| `modeling/modular-kit.md` | Making walls, floors, corners, doorways, and windows that snap together |
| `modeling/molding.md` | Running trim along a wall's floor or ceiling, or making arched built-in shelves |
| `modeling/palette.md` | Coloring simple props with one shared image of swatches |
| `modeling/scripted.md` | Running Blender from a script, or exporting a mesh. Has the export code |
| `modeling/trees.md` | Making a tree, bush, cloud, coral, or rounded rock |
| `modeling/uploading.md` | Uploading meshes and textures from a script, or saving uploaded models into the repo |
| `modeling/weapons.md` | Making a sword, gun, or anything held in the hand |
| `modeling/z-fight-check.md` | Every model is finished, before its parts are joined |

## Roblox limits

- 20,000 triangles at most per mesh. That is a limit, not a target: use the fewest that keep the
  outline and shading right, and fewer still for props that repeat.
- Watertight, with no holes or visible backfaces, and no zero-thickness surfaces.
- Quads where possible, no n-gons in the exported mesh.
- At most 4 bones per vertex on a skinned mesh.

## Plan before modeling

1. Get a reference image and set the real-world size first.
2. Find the symmetry. Model the smallest repeating piece, then mirror or array it. Name the count
   (for example 5 ports), and make the cylinder's vertex count a multiple of it.
3. Split the shape into four- and five-sided regions around its holes before adding detail.
4. Match vertex counts where parts meet, so the join needs little cleanup.

## Build

1. Block out with primitives. Keep density even: more loops on large areas, fewer on small ones.
2. Apply rotation and scale before any mirror, array, bevel, or boolean. Skipping this is the usual
   cause of skewed copies and uneven bevels.
3. Add loops near a seam before a boolean, then join or cut.
4. Clean the seam: merge vertices that nearly touch, connect across n-gons, and dissolve edges that
   do nothing. Two triangles side by side usually collapse into one quad.
5. Keep poles (vertices with other than four edges) on flat areas, away from borders, curves, and
   anything that bends.
6. Give hard edges a bevel weight of 1, then use a Bevel modifier limited to Weight. Set Outer Miter to
   Arc if corners show artifacts.
7. Mirror goes first in the modifier stack. Turn on Merge for Mirror and Array, plus First and Last
   for a full ring.
8. If a cut left bumps on a curved surface, Shrinkwrap those vertices to a clean copy of it.
9. Recalculate normals and check Face Orientation: all blue. Red faces look see-through in Roblox.
   Branches extruded from an edge loop often come out red. Check again after joining parts: in one
   tutorial, recalculating the joined tree turned the open-ended trunk red, and it had to be fixed
   on its own.

Meshes that bend need edge loops around each joint and around the mouth and eyes.

| Setting | Value |
|---|---|
| Vertex counts in the tutorials | A ring of 24 outside joined to 12 inside, or 36 and 25 to match the part it meets |
| Copies around a circle | 360 divided by the count, such as 40 degrees for 9, on an Array with Object Offset |
| Bevel | Limit Method Weight, 2 segments in the tutorial, 1 for the game export |
| Bevel width (ours) | 0.02 to 0.05 studs on hand-held props, 0.05 to 0.15 on machines and doors |
| Shade smooth by angle (ours) | 30 degrees, or about 50 on a cylinder with 10 or fewer sides |
| Merge by Distance (ours) | 0.001 |

Triangle budgets to aim for (ours, below Roblox's 20,000 limit): small prop 100 to 500, furniture 500 to 1,500,
weapon 1,500 to 4,000, hero machine 5,000 to 10,000.

## Z-fighting

Two surfaces in the same place flicker as the camera moves. It is worse from far away.

- Never leave two visible faces on the same plane. Layered plates, trim, belts, and decals need a real
  gap, or one piece must clearly sink into the other.
- Overlapping plates cross each other easily. Tuck the top of the lower plate well inside the upper one.
- The person wants this fixed every time. A still picture can hide it, so check by measuring: look for
  faces of different pieces that point the same way less than about 0.01 studs apart, ignoring
  hidden ones. Then look while moving the camera.

**Run the check in `modeling/z-fight-check.md` on every model,** before joining its parts.

## Subdivision is not for the export

The tutorials this came from finish with a level 2 subdivision, which multiplies the faces by
about 16. For the game, export the low version with one-segment bevels and smooth shading by
angle. When a hero prop needs more, bake the subdivided version into a normal map for a
`SurfaceAppearance`.

## In Studio

Export FBX, limited to the selected objects. OBJ handles textures poorly and merges everything into
one object. Import with the 3D Importer. Set `CollisionFidelity` to Box or Hull unless players need to fit
inside the shape, and leave `RenderFidelity` on Automatic so distant copies get simpler.

Take ideas from references, not logos or exact branded products.
