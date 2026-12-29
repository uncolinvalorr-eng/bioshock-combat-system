# Baking to Roblox maps

Part of `materials.md`. Read that first for what applies to every part.

## Baking to Roblox maps

Baking turns a Blender material into images. For copying detail from a sculpt onto a low poly, see
`sculpting/low-poly-and-bake.md`. This is for one mesh with its own material.

1. **Unwrap** the mesh so nothing overlaps. Smart UV Project is fine for props, with an island margin
   of about 0.005. Apply modifiers first.
2. **Bake** all four maps with the script below. A mesh with several materials ends up on one shared
   set, which it needs, since a mesh gets only one `SurfaceAppearance`.
3. **Look at the maps**, then put them on a copy of the model and compare it with the original.
4. **Export** as described in `modeling/scripted.md`, and import with the 3D Importer.
5. **Add a `SurfaceAppearance`** inside the MeshPart and set its four maps. Uploading needs the
   person's OK first. Set them in Studio or in a file: game scripts can't change these properties.

| File from the script | Property |
|---|---|
| `color.png` | `ColorMap` |
| `normal.png` | `NormalMap` |
| `roughness.png` | `RoughnessMap` |
| `metalness.png` | `MetalnessMap` |

For a repeating surface, the same four go on a `MaterialVariant` in `MaterialService`. Set `BaseMaterial` to the
closest built-in one, and `StudsPerTile` to the size of one repeat: 4 to 8 for tiles and planks, 8 to 16 for concrete
and plaster (ours). Then set the part's `Material` to that base and `MaterialVariant` to the variant's name.

Common tutorial steps that go wrong, measured in Blender 5.3 on a plain test material:

| Tutorial step | What happens | Do this |
|---|---|---|
| Bake color as Diffuse | Bare metal comes out **black** | Bake Base Color through an Emission shader |
| Bake metalness as Glossy | Gives the metal's color, and 0.22 where it should be 0 | Bake Metallic through an Emission shader |
| Leave the roughness image on sRGB | Roughness 0.30 is saved as 0.58, so shiny things turn dull | Set roughness, metalness, and normal images to Non-Color |

By hand, the image node must be in **every** material on the mesh and be the selected node, or that
part doesn't bake.

```python
import bpy, os

def bake_maps(o, folder, size=1024):
    """Bake every material on mesh `o` to the four Roblox maps. Needs UVs."""
    s = bpy.context.scene
    s.render.engine = 'CYCLES'; s.cycles.samples = 4
    bpy.ops.object.select_all(action='DESELECT')
    o.select_set(True); bpy.context.view_layer.objects.active = o
    for name, socket in (('color', 'Base Color'), ('roughness', 'Roughness'),
                         ('metalness', 'Metallic'), ('normal', None)):
        img = bpy.data.images.new(name, size, size, alpha=False)
        if socket != 'Base Color':
            img.colorspace_settings.name = 'Non-Color'
        undo = []
        for slot in o.material_slots:
            t = slot.material.node_tree; n = t.nodes
            tex = n.new('ShaderNodeTexImage'); tex.image = img; n.active = tex
            temp = [tex]
            out = next(x for x in n if x.type == 'OUTPUT_MATERIAL' and x.is_active_output)
            old = out.inputs['Surface'].links[0].from_socket
            if socket:
                # Send the socket's value out as light, so it's copied exactly.
                src = next(x for x in n if x.type == 'BSDF_PRINCIPLED').inputs[socket]
                e = n.new('ShaderNodeEmission'); temp.append(e)
                if src.is_linked:
                    t.links.new(src.links[0].from_socket, e.inputs['Color'])
                else:
                    v = src.default_value
                    e.inputs['Color'].default_value = v if socket == 'Base Color' else (v, v, v, 1)
                t.links.new(e.outputs[0], out.inputs['Surface'])
            undo.append((t, temp, old, out))
        bpy.ops.object.bake(type='EMIT' if socket else 'NORMAL', margin=16)
        img.filepath_raw = os.path.join(folder, name + '.png')
        img.file_format = 'PNG'; img.save()
        for t, temp, old, out in undo:
            t.links.new(old, out.inputs['Surface'])
            for x in temp: t.nodes.remove(x)
```

It took about 13 seconds for four 1024 px maps. In a Blender render the baked rust looked close to
the original, with the bare metal patches a little paler and grainier.
