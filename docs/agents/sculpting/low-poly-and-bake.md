# Low poly and baking

Part of `sculpting.md`. Read that first for what applies to every part.

## Low poly and bake

- Decimate the smooth base, before the detail pass. A head of about 7,000 triangles with its teeth
  held up beside a sculpt of over 300,000.
- Triangles go fast on small parts. The test head used 5,200 for the head, about 1,300 for 36
  teeth, and under 700 for the eyes, tongue, and stalk together.
- Delete faces of teeth and similar parts that are buried in the body.
- Unwrap all parts together onto one sheet, then **bake each part against its own high poly with
  everything else hidden**, so parts don't leave marks on each other. By hand, move them apart.
- Bake normal, color, roughness, and ambient occlusion in Cycles with "selected to active". For a
  model about 3 units wide, an extrusion of 0.09 for the body and 0.03 for small parts worked, with
  a ray distance of about twice that. At 1024 px, 4 samples were enough (16 for occlusion). If
  patches are missing, raise the extrusion and the maximum ray distance a little.
- By script, tested in Blender 5.3 for `NORMAL`. `kind` can also be `AO` or `ROUGHNESS`. Use 0.01 in place of 0.03,
  and 0.02 in place of 0.06, for small parts such as teeth:

```python
def bake_from_sculpt(high, low, image, kind='NORMAL', size=3.0):
    """Bake `high` onto `low`, which needs UVs and one node material. `size` is the model's width."""
    s = bpy.context.scene
    s.render.engine = 'CYCLES'; s.cycles.samples = 16 if kind == 'AO' else 4
    if kind != 'DIFFUSE':
        image.colorspace_settings.name = 'Non-Color'
    nodes = low.data.materials[0].node_tree.nodes
    tex = nodes.new('ShaderNodeTexImage'); tex.image = image; nodes.active = tex
    bpy.ops.object.select_all(action='DESELECT')
    high.select_set(True); low.select_set(True)
    bpy.context.view_layer.objects.active = low
    bpy.ops.object.bake(type=kind, use_selected_to_active=True, margin=16,
        cage_extrusion=0.03 * size, max_ray_distance=0.06 * size, normal_space='TANGENT')
    nodes.remove(tex)
```

- Set the normal, roughness, and metalness images to Non-Color before baking. `materials.md` explains
  why, and how to bake metal.
- Roblox has no ambient occlusion slot, so multiply a soft amount into the color map.
- **Bake soft light into the color too** for a stylized look: lighter where the surface faces up or
  catches a key light, darker below, with thin bright edges. Baked shading survives low graphics
  quality, when the normal map barely shows. Keep it soft, because it won't move with the lights.
- Mask whole areas such as eyes by selecting polygons, not by brushing. This needs edge loops
  around those areas in the low poly.
- Substance Painter does the same job but is paid. Blender is enough.
