# Trim sheets

Part of `materials.md`. Read that first for what applies to every part.

One texture set holding horizontal strips, such as a cap, pipes, a panel, and a base. Many meshes share it by placing their UVs on the
strip they need. The method is from NoPoly's "How to Make Game Assets in BLENDER Like The Pros With Trim Sheets!" (April 2025,
Blender 4.4). Values are labeled: video, Roblox (its docs), measured (our test in Blender 5.3 on 2026-12-29), or ours.

**Use one** for detailed walls, ledges, door frames, and pipes that share a look. Use a `MaterialVariant` for a large plain surface, and
the palette image in `modeling/palette.md` for flat-colored props.

## Making the sheet

1. **Plan the strips.** Start from a flat 2 x 2 m plane facing front, with loop cuts snapped to the grid. The video's strips, top to bottom:

| Strip | Height on the plane (video) | Share of the sheet | Height in studs at 8 studs a repeat (calculated) |
|---|---|---|---|
| Cap | 0.2 | 10% | 0.8 |
| Pipes | 0.2 | 10% | 0.8 |
| Panel | 0.4 | 20% | 1.6 |
| Hazard band | 0.2 | 10% | 0.8 |
| Plates | 0.8 | 40% | 3.2 |
| Base | 0.2 | 10% | 0.8 |

2. Separate the strips (`P` > Selection), apply scale (`Ctrl+A` > Scale), and model each one in its place.
3. **Slope the sides of every recess.** The bake looks straight on, so it can't see a straight side. A 0.05 m deep groove with straight
   sides left no mark in the normal map. With sides sloped over 0.02 m it showed clearly (measured).
4. **Make the left and right ends match**, or each repeat shows a line. Let a detail stop before the edge, or cross it at the
   same height on both sides.
5. Give each part its material, then bake with `bake_trim_sheet` below.

By hand, the video puts a second plane just in front of the strips and selects the strips, then the plane last. In Cycles it turns on
`Selected to Active`, with `Extrusion` 0.5 m and `Margin` 16 px. It bakes `Diffuse` with Direct and Indirect off, then `Roughness` and
`Normal`. For metal it plugs the metallic value into the Material Output and bakes `Emit`. Its color bake needs `Metallic` at 0 first,
or metal comes out black. Our script avoids that.

## What changes for Roblox

- **UVs must stay between 0 and 1. Overlapping is allowed** (Roblox). Other engines repeat a trim by sliding UVs past the edge. Here,
  cut a long wall at every repeat and lay each piece over the same strip. `trim_wall` does this.
- **1024 px, not the video's 2048.** At 8 studs a repeat (ours), that's 128 px a stud, the density of Roblox's own materials
  (Roblox).
- **Keep UVs 2 px inside each strip** (ours, untested in Studio), so the neighbor's color doesn't bleed in.
- **Every wall shares one `SurfaceAppearance` setup.** Upload the four maps once and copy the instance.
- **To hide repetition, change the order of the strips** between walls. The video builds several walls from one sheet this way.

## Script

Strips must fill X -1 to 1 and Z 0 to 2, and face -Y. Set `STRIPS` to your own layout. In `trim_wall`, 1 unit is 1 stud, and rows go
from bottom to top.

```python
import bpy, bmesh, math, os

def bake_trim_sheet(parts, folder, size=1024):
    """Bake meshes that fill X -1 to 1, Z 0 to 2 and face -Y onto one flat sheet."""
    s = bpy.context.scene
    s.render.engine = 'CYCLES'; s.cycles.samples = 16
    bpy.context.view_layer.update()
    front = min((o.matrix_world @ v.co).y for o in parts for v in o.data.vertices)
    bpy.ops.mesh.primitive_plane_add(size=2, location=(0, front - 0.01, 1),
                                     rotation=(math.radians(90), 0, 0))
    plane = bpy.context.object
    mat = bpy.data.materials.new('TrimSheet'); mat.use_nodes = True
    plane.data.materials.append(mat)
    nodes = mat.node_tree.nodes
    sources = {slot.material for o in parts for slot in o.material_slots}
    for name, socket in (('color', 'Base Color'), ('roughness', 'Roughness'),
                         ('metalness', 'Metallic'), ('normal', None)):
        img = bpy.data.images.new(name, size, size, alpha=False)
        if socket != 'Base Color':
            img.colorspace_settings.name = 'Non-Color'
        tex = nodes.new('ShaderNodeTexImage'); tex.image = img; nodes.active = tex
        undo = []
        for m in sources if socket else ():
            t = m.node_tree
            out = next(x for x in t.nodes if x.type == 'OUTPUT_MATERIAL' and x.is_active_output)
            old = out.inputs['Surface'].links[0].from_socket
            src = next(x for x in t.nodes if x.type == 'BSDF_PRINCIPLED').inputs[socket]
            e = t.nodes.new('ShaderNodeEmission')
            if src.is_linked:
                t.links.new(src.links[0].from_socket, e.inputs['Color'])
            else:
                v = src.default_value
                e.inputs['Color'].default_value = v if socket == 'Base Color' else (v, v, v, 1)
            t.links.new(e.outputs[0], out.inputs['Surface'])
            undo.append((t, e, old, out))
        bpy.ops.object.select_all(action='DESELECT')
        for o in parts: o.select_set(True)
        plane.select_set(True); bpy.context.view_layer.objects.active = plane
        bpy.ops.object.bake(type='EMIT' if socket else 'NORMAL', use_selected_to_active=True,
                            cage_extrusion=0.5, margin=0)
        img.filepath_raw = os.path.join(folder, name + '.png')
        img.file_format = 'PNG'; img.save()
        for t, e, old, out in undo:
            t.links.new(old, out.inputs['Surface']); t.nodes.remove(e)
    return plane

# Each strip's bottom and top on the sheet, from 0 to 1.
STRIPS = {'cap': (0.9, 1.0), 'pipes': (0.8, 0.9), 'panel': (0.6, 0.8),
          'band': (0.5, 0.6), 'plates': (0.1, 0.5), 'base': (0.0, 0.1)}

def trim_wall(name, width, rows, depth=1, repeat=8, size=1024):
    """Make a wall `width` studs long from strip names, listed bottom to top."""
    xs = [min(i * repeat, width) for i in range(math.ceil(width / repeat) + 1)]
    zs = [0]
    for r in rows: zs.append(zs[-1] + (STRIPS[r][1] - STRIPS[r][0]) * repeat)
    inset = 2 / size
    bm = bmesh.new(); uv = bm.loops.layers.uv.new('UVMap')
    grid = [[[bm.verts.new((x, y, z)) for z in zs] for x in xs] for y in (0, depth)]

    def quad(verts, row, w, h=None):
        low, high = STRIPS[row]
        low += inset; high -= inset
        if h is not None: high = min(high, low + h / repeat)
        # Every quad starts again at U 0, so no UV leaves the 0 to 1 square.
        u = w / repeat
        f = bm.faces.new(verts)
        for loop, c in zip(f.loops, ((0, low), (u, low), (u, high), (0, high))):
            loop[uv].uv = c

    F, B = grid; X, Z = len(xs) - 1, len(zs) - 1
    for i in range(X):
        w = xs[i + 1] - xs[i]
        for j, r in enumerate(rows):
            quad((F[i][j], F[i+1][j], F[i+1][j+1], F[i][j+1]), r, w)
            quad((B[i+1][j], B[i][j], B[i][j+1], B[i+1][j+1]), r, w)
        quad((F[i][Z], F[i+1][Z], B[i+1][Z], B[i][Z]), 'plates', w, depth)
        quad((B[i][0], B[i+1][0], F[i+1][0], F[i][0]), 'plates', w, depth)
    for j, r in enumerate(rows):
        quad((B[0][j], F[0][j], F[0][j+1], B[0][j+1]), r, depth)
        quad((F[X][j], B[X][j], B[X][j+1], F[X][j+1]), r, depth)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o)
    return o
```

Example: `trim_wall('Wall', 20, ['base', 'plates', 'band', 'panel', 'pipes', 'cap'])`. Export it as described in `modeling/scripted.md`.

| Tested on simple shapes (measured) | Result |
|---|---|
| Four 1024 px maps at 16 samples, on the processor | 24 seconds |
| Metal color 0.60, 0.40, 0.15 | Baked as 0.597, 0.402, 0.150, metalness 1 |
| Left edge against right edge, all four maps | Identical |
| Wall of 20 x 8 x 1 studs | 108 triangles, no holes, all UVs inside 0 to 1, no visible join in a render |

It hasn't been imported into Studio.

## How to check it

1. Put two copies of each map side by side. No line where they meet.
2. Render a wall of two repeats from the front. No line at the join.
3. Print the lowest and highest UV (0 and 1 at most) and the number of non-manifold edges (0).
4. In Studio, look from 5, 30, and 100 studs. If a thin line of the next strip's color shows, raise `inset` from 2 to 4 pixels.
