# Finding z-fighting by measuring

Part of `modeling.md`. Read that first for what applies to every part.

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
