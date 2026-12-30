# Trim along walls, and arched shelves

Part of `modeling.md`. Read that first for what applies to every part.

Baseboards and ceiling trim that follow a wall around its corners, plus built-in shelves under an arch. The method is from Architecture Topics' "How to
Model Interior in Blender 2025" (labeled video), a tutorial for still pictures. The script and sizes are ours. Measured means tested in Blender 5.3 on
2026-12-29. Nothing here has been tried in Studio.

For trim around a door, sign, or window frame, use `modeling/art-deco.md` instead.

## By hand, the video's way

1. Select the wall's bottom edges, `Shift+D` to copy, `P` to separate, then **Object > Convert > Curve**.
2. In the curve's **Geometry > Bevel**, choose **Object** and pick the profile, which is a curve too.
3. **Put the profile's origin on its back corner,** where wall and floor meet. Otherwise the trim floats off the wall.
4. If the trim faces into the wall, turn the profile 180 degrees on Y in edit mode. Moving or turning it in object mode changes nothing, but scaling
   it does.
5. Do the same with the top edges and a second profile.

**A detailed strip around a curved corner:** add cuts along it, then a **Simple Deform** modifier on **Bend**, 90 degrees, around Z. If a gap to the
wall shows, repeat the strip 3 or 4 times inside the mesh and bend them together.

## Sizes (ours)

| Trim | Height | Sticks out | Sinks into the wall and floor or ceiling |
|---|---|---|---|
| Baseboard | 1 | 0.35 | 0.1 |
| Ceiling trim, for a 16 stud wall | 1.5 | 1.2 | 0.1 |

The 0.1 keeps the back from sharing a surface with the wall, which would flicker. Seen from below, 1.5 studs at the ceiling looks smaller than 1 at the floor.

## Script

1 unit is 1 stud. `arc` comes from the script in `modeling/modular-kit.md`.

```python
import bpy, bmesh, math

def molding(name, profile, path):
    """Run a closed (out, up) profile along (x, y) points. The room is on the left as you walk."""
    def unit(a, b):
        l = math.dist(a, b); return ((b[0] - a[0]) / l, (b[1] - a[1]) / l)
    dirs = [unit(a, b) for a, b in zip(path, path[1:])]
    bm = bmesh.new(); rings = []
    for i, (x, y) in enumerate(path):
        p, n = dirs[max(i - 1, 0)], dirs[min(i, len(dirs) - 1)]
        k = 1 + p[0] * n[0] + p[1] * n[1]  # Widens the corner so the trim keeps its depth.
        mx, my = -(p[1] + n[1]) / k, (p[0] + n[0]) / k
        rings.append([bm.verts.new((x + mx * o, y + my * o, z)) for o, z in profile])
    for a, b in zip(rings, rings[1:]):
        for j in range(len(profile)):
            k = (j + 1) % len(profile)
            bm.faces.new((a[j], a[k], b[k], b[j]))
    bm.faces.new(rings[0]); bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o)
    return o

BASE = [(-0.1, -0.1), (0.35, -0.1), (0.35, 0.3), (0.25, 0.4), (0.25, 0.85), (0.12, 1), (-0.1, 1)]
CROWN = [(-0.1, 0.1), (-0.1, -1.5), (0.2, -1.5), (0.3, -1.3), (0.5, -0.8), (0.9, -0.4), (1.2, -0.3), (1.2, 0.1)]
```

Paths that fit the kit's pieces, with the room on the left:

| Piece | Path | Triangles (measured) |
|---|---|---|
| Straight, 16 | `[(16, 0), (0, 0)]` | 24 baseboard, 28 ceiling |
| `inner_corner()` | `[(2, 8), (2, 6)] + arc(6, 6, 4, 180, 270, 12)[1:] + [(8, 2)]` | 206, 236 |
| `outer_corner()` | `[(10, 0), (4, 0)] + arc(4, 4, 4, 270, 180, 12)[1:] + [(0, 10)]` | 206, 236 |

- `BASE` heights start at the floor. Raise `CROWN` so its 0 is at the ceiling.
- Stop baseboards at doorways. Make a straight piece the length of the wall that's left; don't stretch one, or its texture stretches too.
- In Studio, turn off `CanCollide`, `CanQuery`, and `CanTouch` on trim, so players don't snag on it and bullets hit the wall behind.

## Shelves under an arch

The video's fill a recess about 2 m wide between two columns: a cabinet with 6 doors, then 4 open levels split by 2 uprights, then an empty arch. **The top
shelf sits where the arch starts to curve,** never inside the curve (seen at 37:30 and 39:10). All of it is dark wood in a white wall, so it stands out
from across the room.

| Part | Ours, studs |
|---|---|
| Recess | 8 wide, 1.5 deep |
| Arch | `doorway(width=8, height=16, thick=1.5, opening=(6, 12), radius=2.99, segments=8)`, 92 triangles (measured) |
| Cabinet | 6 wide, 3 high, 4 doors 1.5 wide, one brass ball handle on each |
| Shelves | 3, each 0.25 thick, at heights 5, 7, and 9. The arch starts to curve at 9 |
| Uprights | 2, each 0.25 thick, from the cabinet to the top shelf, splitting it in thirds |

**Never make the radius exactly half the opening.** At 3 the two curves meet in one spot and leave 2 broken edges (measured). 2.99 leaves none.

## A classic wall, left to right

The video repeats one pattern along each long wall (seen at 30:00): column, narrow upright ornament, wide framed panel, the same ornament turned around,
column. The baseboard, a carved strip, and the ceiling trim run across the whole wall.

For us, on a 16 stud wall (ours): columns 1.5 wide at both ends, a 1 stud gap, then one framed panel 11 wide and 9 high with its bottom edge 2.5 up.
Skip the carved ornaments, or use an Art Deco piece from `modeling/art-deco.md`. Neighboring walls share the column between them.

## Light leaks

In the video, light came through a crack where detailed trim cut into a wall with no thickness. It covered the ceiling with a second plane. For us:
walls and ceilings are real parts 1 stud or thicker, and the trim is never what closes a gap. Lay the ceiling over the top of the wall, not beside it.

## What not to copy

- **4 million vertices** in one room. Ours is 500 to 1,500 triangles for a whole shelf.
- **`Alt+D` copies** save memory in Blender only. In Roblox, upload one mesh and copy the `MeshPart`.
- **Holes in walls behind the camera** to let in light, and the camera cutting through a wall. Our players look everywhere.
- Its downloaded models. Check each one's license, and ask the person first.

## Check it worked

- `bm.calc_volume(signed=True)` is above 0 and no edge is non-manifold. All 6 pieces in the table passed (measured).
- View everything in one gray material before texturing (video). Bad shading and gaps show up best there.
- In Studio, run along the trim and through each doorway without catching on anything.
