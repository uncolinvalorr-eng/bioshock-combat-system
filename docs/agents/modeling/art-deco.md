# Art Deco pieces

Part of `modeling.md`. Read that first for what applies to every part.

Pillars, trim, sunbursts, signs, and lamps for the city. The method is from Max Hay's "Modeling Art Deco Assets in Blender"
(December 2026, Blender 5.3). Values are labeled: video, measured (our test in Blender 5.3.1 on 2026-12-29), or ours, which are
untested guesses. The video works in meters for renders, so its sizes are not Roblox sizes. Take ideas from references, and make our own patterns.

## What makes it Art Deco

- **Tall lines.** Pillars, signs, and grooves run up. Our test pillar is 3 wide, 1.5 deep, and 10 studs tall (ours).
- **Heavy, simple shapes:** boxes, half circles, octagons, chevrons, diamonds, and wedge rays.
- **Steps.** Caps, bases, and lamp heads are 2 or 3 stacked blocks, each narrower than the one below.
- **Repeats and mirrors.** Design half of one motif, mirror it, and repeat it 5 or 6 times up the pillar.
- **Plain areas beside the detail.** Leave about half of each face plain (ours).

## Before modeling

Model trim only where players see its outline or its shadow: doorways, pillars at eye height, signs, and lamps. Put the rest on
a sheet with `materials/trim-sheets.md`.

Start with a block the size of a person beside the piece, 2 x 1 x 5 studs (ours). The video does this for every asset.

## Trim from drawn lines

The video draws a pattern as bare edges and a geometry nodes group turns them into solid trim. `trim` in the script does the same.

1. Draw the line flat, facing front, as `(x, z)` points.
2. `Mesh to Curve`, then `Curve to Mesh` with a rectangle as its profile. The video starts with a 0.07 m square and tries widths from
   0.03 to 0.05. In studs, use a `width` of 0.1 to 0.15 for trim seen from under 10 studs (ours), and 0.22 or more beyond that (playtest).
3. **Turn on `Miter Scale`** on `Curve to Mesh`. With it off, a 90 degree corner came out 0.141 wide where it should be 0.2 (measured).
4. **Set the curve's normal to a fixed direction** (`Set Curve Normal`, mode `Free`, 0, -1, 0). Without it, width and depth swapped
   between upright lines and frames (measured).
5. Turn `Fill Caps` on for open ends. Turn it off only where two pieces join end to end and no one can see inside.
6. Turn smooth shading off for square trim.

Half of the trim's `depth` sinks into the wall, so a depth of 0.2 sticks out 0.1.

| Piece | Triangles (measured) |
|---|---|
| Straight square trim | 12 |
| Chevron | 20 |
| Closed square frame | 32 |
| Straight round trim, 12 sides | 44 |

To repeat by hand, put `Array` before `Mirror`, and pick the pillar as the mirror object so both halves stay centered on it.

## Recipes

- **Pillar:** a tall box, a wider cap and base, a frame of trim inside each face, then the motif inside the frame.
- **Sunburst:** a half disc with wedge rays that widen outward. The video stacks 2 or 3 smaller discs on the center, and puts a bar
  with a circle between two mirrored sunbursts.
- **Fluted half column:** half of a 24-sided cylinder (video). Inset each side face on its own, then push it in.
- **Sign:** a tall pill shape, inset twice and recessed. Raised letters run down it, one per line, with chevrons or a stepped skyline
  at the ends. Check that a font's license allows use in a game.
- **Street lamp:** a stepped square base, a 16-sided pole (video), a stepped octagonal head, and square lanterns on two arms. Quarter
  rings from a 32-sided cylinder (video) brace the arms.
- **Lantern glass:** a separate mesh, so it can use `Neon` or `Glass`, with one `PointLight` inside. The playtest values are below;
  `lighting/indoors.md` covers lamps in general.

## Stop the layers from fighting

The video's overlapping copies broke its render until it deleted the duplicates and moved the rest apart. Our first pillar also had
rays that crossed the frame at the same depth. So:

- **Give every layer its own front depth**, at least 0.02 studs apart, and 0.05 where players see it from over 50 studs away (ours).
- **Keep rays inside the frame:** `length` at most half the frame's inner width divided by `sin(spread / 2)`. For a 2.28 wide opening
  and a 120 degree spread, that is 1.14 / 0.866 = 1.31.
- **End the body inside the cap and base.** Our first body was as tall as the whole pillar, so its top lay on the cap's top. Now it
  stops 0.1 short at each end. The stepped blocks also shared a bottom face, so each now starts 0.03 higher (both found by `z_fights`).
- **After duplicating, look for a copy left in the same place.** Merge by Distance does not find copies in separate objects.
- Run `z_fights` from `modeling/z-fight-check.md` on the parts before joining them.

## Colors and sizes that worked in Studio

From our playtest in a dim hall (one player, one PC, 2026-12-29):

| Thing | Result |
|---|---|
| Bronze trim (96, 74, 48) on dark marble (58, 66, 62) | Disappeared |
| Light metal (140, 114, 74), `Foil`, on the same marble | Use this on dark stone |
| Chevron arms 0.13 studs thick | Vanished at 15 studs |
| Chevron arms 0.22 thick, 0.82 long | Clear from about 35 studs |
| Fronts at depth 1.2 stone, 1.28 chevron, 1.35 strip | No flicker in still screenshots. Not checked while moving |
| Lantern glass, `Neon` (255, 224, 176) | Burned to flat white |
| Lantern glass, `Neon` (206, 138, 70) | Turned yellow |
| Lantern glass, `Neon` (200, 104, 52) | Looked amber. Use this |
| Light inside it | `PointLight`, `Brightness` 0.6, `Range` 12 |

## Surfaces

- **Dark metal only shows on light metal.** Directly on dark stone, use the light metal (playtest).
- **Concrete or stone for the body, metal for the pattern.** The video alternates light and dark metal between neighboring layers, so
  each step reads clearly. Do the same with two materials.
- **One material per mesh:** join all the stone, all the light metal, and all the dark metal into three meshes.
- **Grime:** the video multiplies a dark tone over the color through a high-contrast grime photo, and uses a softer version in the
  roughness.
- **Blender-only nodes must be baked** (`materials/baking.md`). The video uses `Ambient Occlusion` (8 samples, distance 0.1 m) multiplied
  into the color, and a `Bevel` node (radius 0.003 to 0.005 m) that rounds edges only in the shading.
- **Real bevels** in the video are 1 segment, 0.003 to 0.005 m, limited to 30 degrees. For studs, use the widths in `modeling.md`,
  and only on the large blocks. Trim this thin can stay sharp.

## Script

1 unit is 1 stud, and everything faces -Y. `at` is the middle of the back of a piece, except `stepped` and `sunburst`, where it is the middle of the
bottom edge.

```python
import bpy, bmesh, math

def make_trim_group():
    """Geometry nodes: turns drawn edges into square or round trim."""
    g = bpy.data.node_groups.new('Trim', 'GeometryNodeTree')
    g.is_modifier = True
    face = g.interface
    face.new_socket('Geometry', in_out='INPUT', socket_type='NodeSocketGeometry')
    for name, kind, value in (('Width', 'Float', 0.1), ('Depth', 'Float', 0.1),
                              ('Round', 'Bool', False), ('Fill Caps', 'Bool', True)):
        s = face.new_socket(name, in_out='INPUT', socket_type='NodeSocket' + kind)
        s.default_value = value
    face.new_socket('Geometry', in_out='OUTPUT', socket_type='NodeSocketGeometry')
    add = lambda kind: g.nodes.new(kind)
    i, o = add('NodeGroupInput'), add('NodeGroupOutput')
    curve, square, ring = (add('GeometryNodeMeshToCurve'),
        add('GeometryNodeCurvePrimitiveQuadrilateral'), add('GeometryNodeCurvePrimitiveCircle'))
    pick, sweep, flat = (add('GeometryNodeSwitch'), add('GeometryNodeCurveToMesh'),
        add('GeometryNodeSetShadeSmooth'))
    pick.input_type = 'GEOMETRY'
    # Drawings face -Y, so a fixed normal keeps Depth pointing out of the wall.
    aim = add('GeometryNodeSetCurveNormal'); aim.inputs['Mode'].default_value = 'Free'
    aim.inputs['Normal'].default_value = (0, -1, 0)
    half = add('ShaderNodeMath'); half.operation = 'MULTIPLY'; half.inputs[1].default_value = 0.5
    ring.inputs['Resolution'].default_value = 12
    sweep.inputs['Miter Scale'].default_value = True
    flat.inputs['Shade Smooth'].default_value = False
    for a, b in ((i.outputs['Geometry'], curve.inputs[0]),
                 (i.outputs['Width'], square.inputs['Height']),
                 (i.outputs['Depth'], square.inputs['Width']),
                 (i.outputs['Width'], half.inputs[0]), (half.outputs[0], ring.inputs['Radius']),
                 (i.outputs['Round'], pick.inputs['Switch']),
                 (square.outputs[0], pick.inputs['False']), (ring.outputs[0], pick.inputs['True']),
                 (curve.outputs[0], aim.inputs[0]), (aim.outputs[0], sweep.inputs['Curve']),
                 (pick.outputs[0], sweep.inputs['Profile Curve']),
                 (i.outputs['Fill Caps'], sweep.inputs['Fill Caps']),
                 (sweep.outputs[0], flat.inputs[0]), (flat.outputs[0], o.inputs[0])):
        g.links.new(a, b)
    return g

def trim(points, width, depth, closed=False, is_round=False, at=(0, 0, 0)):
    """Sweep a line of (x, z) points into trim that faces -Y. Returns a plain mesh object."""
    group = bpy.data.node_groups.get('Trim') or make_trim_group()
    me = bpy.data.meshes.new('Trim'); n = len(points)
    edges = [(i, i + 1) for i in range(n - 1)] + ([(n - 1, 0)] if closed else [])
    me.from_pydata([(x, 0, z) for x, z in points], edges, [])
    o = bpy.data.objects.new('Trim', me); bpy.context.collection.objects.link(o)
    o.location = at
    m = o.modifiers.new('Trim', 'NODES'); m.node_group = group
    ids = {s.name: s.identifier for s in group.interface.items_tree if s.in_out == 'INPUT'}
    for name, value in (('Width', width), ('Depth', depth), ('Round', is_round)):
        getattr(m.properties.inputs, ids[name]).value = value
    bpy.context.view_layer.update()
    d = bpy.context.evaluated_depsgraph_get()
    solid = bpy.data.meshes.new_from_object(o.evaluated_get(d), depsgraph=d)
    o.modifiers.clear(); o.data = solid
    return o

def block(size, at):
    """A box whose back face sits on y = at[1] and which sticks out toward -Y."""
    w, d, h = size; x, y, z = at
    bpy.ops.mesh.primitive_cube_add(size=1, location=(x, y - d / 2, z))
    o = bpy.context.object; o.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return o

def stepped(width, height, depth, steps, at, step=0.25):
    """Stacked blocks, each narrower, taller, and further out than the last."""
    x, y, z = at; parts = []
    for i in range(steps):
        low = 0.03 * i  # Keeps the blocks' bottoms and backs off each other's planes.
        tall = height + step * i - low
        parts.append(block((width - 2 * step * i, depth * (i + 1) + low, tall),
                           (x, y + low, z + low + tall / 2)))
    return parts

def sunburst(radius, length, rays, spread, at, depth=0.1):
    """A half disc with wedge rays fanning up from it. `spread` is in degrees."""
    x, y, z = at; parts = []
    def prism(outline, out):
        bm = bmesh.new()
        front = [bm.verts.new((x + a, y - out, z + b)) for a, b in outline]
        back = [bm.verts.new((x + a, y, z + b)) for a, b in outline]
        bm.faces.new(front); bm.faces.new(back[::-1]); n = len(outline)
        for i in range(n):
            bm.faces.new((front[i], back[i], back[(i + 1) % n], front[(i + 1) % n]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        me = bpy.data.meshes.new('Sunburst'); bm.to_mesh(me); bm.free()
        o = bpy.data.objects.new('Sunburst', me); bpy.context.collection.objects.link(o)
        parts.append(o)
    prism([(radius * math.cos(math.pi * i / 16), radius * math.sin(math.pi * i / 16))
           for i in range(17)], depth * 2)
    gap = math.radians(spread) / rays
    for i in range(rays):
        a = math.pi / 2 + gap * (i - (rays - 1) / 2)
        # Rays start inside the disc, so no gap shows where they meet it.
        ends = [(r * math.cos(a + side * gap * 0.3), r * math.sin(a + side * gap * 0.3))
                for r, side in ((radius * 0.9, -1), (length, -1), (length, 1), (radius * 0.9, 1))]
        prism(ends, depth)
    return parts
```

This builds a test pillar. The frame, rays, and chevrons each stop at a different depth:

```python
parts = [block((3, 1.5, 9.8), (0, 1.5, 5)),
         block((3.8, 1.9, 0.8), (0, 1.7, 0.4)), block((3.8, 1.9, 0.6), (0, 1.7, 9.7)),
         trim([(-1.2, 1.1), (1.2, 1.1), (1.2, 9.1), (-1.2, 9.1)], 0.12, 0.2, closed=True)]
parts += sunburst(0.45, 1.3, 7, 120, (0, 0, 1.4), 0.06)
parts += [trim([(-1, 3.6 + i / 2), (0, 3.1 + i / 2), (1, 3.6 + i / 2)], 0.1, 0.12 + 0.04 * i) for i in range(5)]
parts += stepped(1.6, 0.8, 0.12, 3, (0, 0, 7.3))
```

## Check it worked

- The test pillar has 20 parts and 352 triangles (measured). The video's five finished assets total 21,806 on screen, so
  about 4,400 each. Aim for under 1,500 for a repeated pillar (ours).
- 0 non-manifold edges on every part, and `z_fights(parts)` returns an empty list.
- Render from the front and from about 45 degrees to the side. From the side, each layer should cast its own shadow line.
- In Studio, walk from 10 to 100 studs away while turning the camera. Nothing may flicker. Not tested there yet.
