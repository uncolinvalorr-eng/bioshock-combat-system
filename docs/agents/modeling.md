# 3D modeling

How to make meshes for this game in Blender. Read it before modeling, fixing, or exporting a mesh.
Roblox's rules come from its
[mesh specifications](https://create.roblox.com/docs/art/modeling/specifications) and
[export settings](https://create.roblox.com/docs/art/modeling/export-requirements).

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

Checked in Blender 5.3. It compares objects with each other, not faces inside one object, so run it before joining
the parts. An empty list means it's clean. Where it finds something, move or sink one of the two by 0.02 or more:

```python
import bpy
from mathutils.bvhtree import BVHTree

def z_fights(objects, gap=0.01, parallel=0.97):
    """Faces of different objects that point the same way and almost touch."""
    parts = []
    for o in objects:
        m = o.matrix_world; n = m.to_3x3().inverted().transposed()
        points = [m @ v.co for v in o.data.vertices]
        polys = [tuple(p.vertices) for p in o.data.polygons]
        faces = [(m @ p.center, (n @ p.normal).normalized()) for p in o.data.polygons]
        parts.append((o.name, faces, BVHTree.FromPolygons(points, polys)))
    bad = []
    for name, faces, _ in parts:
        for other, _, tree in parts:
            if other == name:
                continue
            for center, normal in faces:
                hit, hit_normal, _, distance = tree.find_nearest(center, gap)
                if hit and normal.dot(hit_normal) > parallel:
                    bad.append((name, other, tuple(center), distance))
    return bad
```

## Trees, bushes, and other soft shapes

This is the simple stylized version. The same steps suit clouds, coral, and rounded rocks.

1. **Trunk:** start with an 8 to 10 sided cylinder. Extrude it up two or three times, scaling each ring
   smaller, so it is wide at the base and thin at the top.
2. **Bend it:** shift and tilt a middle ring or two. Add a very small random offset if it still looks
   too perfect; too much tears the shape apart.
3. **Branches:** duplicate a trunk ring, turn it to face the branch's direction, shrink it, then extrude.
   Extruding straight from the trunk's own ring gives a flattened, lopsided branch.
4. **More branches:** copy the first one, turn it around the trunk, and change its height, tilt, and
   size. Check from above that they spread evenly. One extra ring lets a branch bend.
5. **Leaves:** put a ball on each branch end (icosphere, 2 subdivisions), one clearly larger than the
   rest. Pull a few faces with proportional editing so none is a perfect ball.
6. **Merge them:** join the balls and add a Remesh modifier set to Voxel. A larger voxel size gives
   fewer faces: 0.2 on a ball of radius 1 gave 430. Start large, since a tiny size or a high octree depth can freeze Blender. Apply it,
   triangulate, and merge stray vertices by hand.
7. **Shading:** flat for a faceted look. For a soft look, shade smooth and mark a few edges sharp, or
   smooth by angle (about 50 degrees suited a 10-sided trunk).
8. Sink the branch ends well into the leaves, and delete end caps no one can see. Close any end that
   can be seen.

Judge the height against the leaves: a long bare trunk with a small top looks like a savanna tree.

## Coloring with one palette image

For simple props, use one small image of color swatches in place of a texture per model.

- Give the mesh one material with the palette as its color. Select the faces of one part, unwrap
  them (Project from View is enough), shrink the result to almost a point, and place it in the middle
  of a swatch. Repeat for each part.
- Keep away from swatch edges, where neighboring colors bleed in.
- Swatches with a gradient give a cheap light-to-dark fade: leave the unwrap tall instead of tiny.
- Share the palette between all props. That keeps colors matching and saves memory. Make our own
  palette once the game's style is chosen.
- Join the parts into one mesh for this. Keep them separate only if Studio will color each one.

## Weapons

1. Trace the reference's outline on a flat plane, using few vertices, and mirror it down the middle.
   Fix a crooked reference by eye instead of copying it.
2. Pull the center line or faces out for thickness, then mark the hard edges sharp.
3. For curved guards and handles, keep a Subdivision modifier on while shaping and crease the edges
   that stay hard (`Shift+E`). Apply it at the end and dissolve every loop that doesn't change the shape.
4. Make guards, gems, and straps thicker than the drawing. A blocky arm hides thin parts, so check the
   size in a character's hand.
5. Build a handle wrap by duplicating a loop of the handle, scaling it out, and angling it. Delete
   faces that no one can see.
6. Paint small scratches and engravings into the color or normal map. Model only chips that change
   the outline, and add them after the mirror is applied so the sides differ.
7. Unwrap with the mirror still on to share texture space. Apply the mirror first where the two sides
   need different paint.
8. Give the handle its own mesh and texture only if one texture looks blurry, since each extra one
   costs memory.
9. Before export: apply modifiers, merge by distance, triangulate last, and join parts that share a
   texture.

Metal looks right only with reflections and suitable lighting. Test it in the game's own lighting
before settling on roughness. Painted color looks the same almost anywhere.

## Subdivision is not for the export

The tutorials this came from finish with a level 2 subdivision, which multiplies the faces by
about 16. For the game, export the low version with one-segment bevels and smooth shading by
angle. When a hero prop needs more, bake the subdivided version into a normal map for a
`SurfaceAppearance`.

## Scripted modeling

Blender 5.3 is at `C:/Program Files/Blender Foundation/Blender 5.3/blender.exe`, and runs without
a window: `blender.exe -b --factory-startup -P script.py -- <output folder>`. This suits hard shapes
such as pipes, valves, machines, weapons, and building pieces. Characters, creatures, and cloth
need an artist.

- Select the object and make it active before `shade_smooth_by_angle`, or it silently does
  nothing.
- After exporting, print the triangle count and the number of non-manifold edges (must be 0), and
  render an image and look at it. Clean numbers don't mean it looks right.
- Hard edges and export, tested in Blender 5.3. `o` is the mesh:

```python
import bpy, bmesh, math

def finish_and_export(o, path, width=0.03):
    """Bevel edges sharper than 50 degrees, smooth, triangulate, and export FBX."""
    bpy.ops.object.select_all(action='DESELECT')
    o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)

    o.data.attributes.new('bevel_weight_edge', 'FLOAT', 'EDGE')
    bm = bmesh.new(); bm.from_mesh(o.data)
    weight = bm.edges.layers.float['bevel_weight_edge']
    for e in bm.edges:
        if e.is_manifold and e.calc_face_angle() > math.radians(50):
            e[weight] = 1.0
    bm.to_mesh(o.data); bm.free()

    b = o.modifiers.new('Bevel', 'BEVEL')
    b.limit_method = 'WEIGHT'; b.segments = 1; b.width = width; b.miter_outer = 'MITER_ARC'
    o.modifiers.new('Triangulate', 'TRIANGULATE')
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(30))

    bpy.ops.export_scene.fbx(filepath=path, use_selection=True, object_types={'MESH'},
        apply_scale_options='FBX_SCALE_UNITS', path_mode='COPY', embed_textures=True,
        add_leaf_bones=False, bake_anim=False, mesh_smooth_type='FACE')
```

- For a skinned or animated mesh, use `object_types={'MESH', 'ARMATURE'}`, and `bake_anim=True` only when it
  carries an animation.

## In Studio

Export FBX, limited to the selected objects. OBJ handles textures poorly and merges everything into
one object. Import with the 3D Importer. Set `CollisionFidelity` to Box or Hull unless players need to fit
inside the shape, and leave `RenderFidelity` on Automatic so distant copies get simpler.

Take ideas from references, not logos or exact branded products.
