# Modeling and exporting by script

Part of `modeling.md`. Read that first for what applies to every part.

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
