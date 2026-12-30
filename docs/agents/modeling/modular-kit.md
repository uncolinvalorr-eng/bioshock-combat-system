# Modular building kits

Part of `modeling.md`. Read that first for what applies to every part.

A small set of floors, walls, corners, doorways, and windows that snap together into any building. The method is from Blender Bros'
"Modular Environment for Game Engines" (October 2023), the first of a series. Values are labeled: video, Roblox (its docs), measured
(our test in Blender 5.3.1 on 2026-12-29), or ours, which are untested starting values.

## Sizes

The video works in meters beside a human figure. Ours keep its proportions and fit `maps.md`, where an avatar is 5 studs tall.

| Piece | Video, meters | Ours, studs |
|---|---|---|
| Floor | 4 x 4 and 2 x 4, 0.4 thick | 16 x 16 and 8 x 16, 2 thick |
| Wall | 2 and 4 wide, 4 tall, 0.4 thick | 8 and 16 wide, 16 tall, 2 thick |
| Inner corner, pointing away from the player | 2 x 2, curve radius 1 | 8 x 8, radius 4 |
| Outer corner, pointing at the player | 2.4 x 2.4, curve radius 1 | 10 x 10, radius 4 |
| Doorway wall | 8 wide, opening 3 tall | 16 wide, opening 6 x 8 |
| Window wall | 12 wide | 16 wide, opening 12 x 7, sill at 3 |
| Curve | 12 segments | 12 |

## Rules

1. **Pick one grid and never leave it.** Ours is 8 studs for large pieces. Everything placed snaps to 1 stud and turns by 90 degrees.
2. **Walls stand on the floor, inside its edge.** A wall takes the outer 2 studs of the floor, so floors always meet edge to edge.
3. **An outer corner is one wall thickness longer than an inner one.** 8 + 2 = 10. With 8, a 2-stud gap opens at each arm.
4. **Keep the curve's radius under 3 times the wall's thickness.** Past 3.4 times, the outer corner's curve cuts through its own inside edge
   (calculated).
5. **Use an even number of segments** (video), so every second one can be removed for a simpler version.
6. **Set the height with the figure in the room.** The video's first walls were 2 m and felt cramped, so it doubled them.
7. **Apply scale before measuring anything.** In the video, unapplied scale changed the floor's thickness from 0.4 to 0.2.
8. **After copying a piece, move it before anything else.** A copy left in place flickers. The video hits this with its window.
9. **Start with these 8 pieces.** Add a new one only when a room can't be built without it (ours).

## What changes for Roblox

- **Floors and straight walls can stay plain `Part`s.** Make meshes only for the corners, doorways, and windows (ours).
- **Upload each mesh once and copy it.** Roblox draws copies with the same mesh and the same texture together. A second upload of the
  same file doesn't count as the same (Roblox).
- **A `MeshPart`'s position is the middle of its box**, not its Blender origin. The 8, 10, and 16 stud pieces still land on
  whole studs, so a 1 stud snap works.
- **Collisions:** set `CollisionFidelity` to `PreciseConvexDecomposition` on corners, doorways, and windows. `Box` and `Hull` fill the opening,
  and `Default` isn't accurate for doorways (Roblox).
- **Doorways reach the floor.** The video's opening starts above it, which would trip the player.
- **Glass is its own part** in the opening, 0.2 thick (ours).
- The script makes no UVs. Unwrap a piece before giving it a `SurfaceAppearance` or a trim sheet (`materials/trim-sheets.md`).

## Script

1 unit is 1 stud. Export each piece with `finish_and_export` from `modeling/scripted.md`, with a `width` of 0.05 or less, so the seams stay tight.

```python
import bpy, bmesh, math

def slab(name, outline, depth, hole=None, upright=False):
    """Extrude a flat outline. Upright ones are (x, z) with the back at y = depth."""
    bm = bmesh.new(); edges = []
    for loop in filter(None, (outline, hole)):
        vs = [bm.verts.new((x, y, 0)) for x, y in loop]
        edges += [bm.edges.new((a, b)) for a, b in zip(vs, vs[1:] + vs[:1])]
    bmesh.ops.triangle_fill(bm, use_beauty=True, edges=edges)
    out = bmesh.ops.extrude_face_region(bm, geom=bm.faces[:])['geom']
    top = [v for v in out if isinstance(v, bmesh.types.BMVert)]
    bmesh.ops.translate(bm, verts=top, vec=(0, 0, depth))
    if upright:
        for v in bm.verts:
            v.co = (v.co.x, v.co.z, v.co.y)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bm.calc_volume(signed=True) < 0:  # Blender can turn a flat shape with an opening inside out.
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o; o.select_set(True)
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(30))
    return o

def arc(cx, cy, r, start, end, segments):
    """Points from one angle to another, in degrees."""
    angles = [math.radians(start + (end - start) * i / segments) for i in range(segments + 1)]
    return [(cx + r * math.cos(a), cy + r * math.sin(a)) for a in angles]

def inner_corner(size=8, thick=2, radius=4, height=16, segments=12):
    """For a corner that points away from the player. The curve is on the room's side."""
    c = thick + radius
    return slab('InnerCorner', [(0, 0), (size, 0), (size, thick)]
        + arc(c, c, radius, 270, 180, segments) + [(thick, size), (0, size)], height)

def outer_corner(size=8, thick=2, radius=4, height=16, segments=12):
    """For a corner that points at the player. One wall thickness longer than the inner one."""
    s = size + thick
    return slab('OuterCorner', arc(radius, radius, radius, 180, 270, segments)
        + [(s, 0), (s, thick), (thick, thick), (thick, s), (0, s)], height)

def rounded(x0, x1, z0, z1, r, segments=6):
    return (arc(x1 - r, z0 + r, r, -90, 0, segments) + arc(x1 - r, z1 - r, r, 0, 90, segments)
            + arc(x0 + r, z1 - r, r, 90, 180, segments) + arc(x0 + r, z0 + r, r, 180, 270, segments))

def doorway(width=16, height=16, thick=2, opening=(6, 8), radius=1, segments=6):
    """The opening reaches the floor, so nothing trips the player."""
    w, h = opening; a, b = (width - w) / 2, (width + w) / 2
    return slab('Doorway', [(0, 0), (a, 0)] + arc(a + radius, h - radius, radius, 180, 90, segments)
        + arc(b - radius, h - radius, radius, 90, 0, segments)
        + [(b, 0), (width, 0), (width, height), (0, height)], thick, upright=True)

def window(width=16, height=16, thick=2, sill=3, opening=(12, 7), radius=1):
    """`sill` is the height of the opening's bottom edge."""
    w, h = opening; a = (width - w) / 2
    return slab('Window', [(0, 0), (width, 0), (width, height), (0, height)], thick,
        rounded(a, a + w, sill, sill + h, radius), upright=True)
```

`inner_corner(); outer_corner(); doorway(); window()` makes one of each. For a fully round top, keep `radius` just under
half the opening, such as 2.99 for 6 wide. Exactly half leaves broken edges. A corner's two arms run along +X and +Y. Turn it 90, 180, or 270
degrees for the other corners.

## Placing corners

For an L-shaped floor with corners at (0, 0), (32, 0), (32, 16), (16, 16), (16, 32), and (0, 32), in Blender's X and Y:

| Corner | Piece | Turn | Place its origin at |
|---|---|---|---|
| Bottom left | Inner | 0 | 0, 0 |
| Bottom right | Inner | 90 | 32, 0 |
| Right, upper | Inner | 180 | 32, 16 |
| Middle | Outer | 0 | 14, 14, which is 2 back from the floor's corner |
| Top right | Inner | 180 | 16, 32 |
| Top left | Inner | 270 | 0, 32 |

A 16 stud wall fills the bottom and left sides. The other sides need none, since the corners already meet.

## Check it worked

- Triangles (measured): corner 68, doorway 76, window 128. All have 0 non-manifold edges.
- The volume from `bm.calc_volume(signed=True)` must be above 0. Our first doorway and window were inside out and would have looked
  see-through. The script now corrects this.
- The L-shaped room above had 0 gaps and 0 overlaps at 2,400 points along the middle of its walls (measured).
- In Studio, put a bright light outside the room and look for light through the seams. Then run a player and an enemy through each doorway and along
  each curved corner. Not tested there yet:
  it needs a mesh upload, which waits for the person's OK.
