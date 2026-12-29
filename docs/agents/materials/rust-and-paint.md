# Rust and peeling paint

Part of `materials.md`. Read that first for what applies to every part.

## Worn painted metal: rust and peeling paint

Build it as layers, where masks decide which layer shows. The tutorial used Ucupaint, a free
Blender add-on that works like Substance Painter. Plain shader nodes do the same and can be scripted.
Ask the person before installing the add-on.

1. **Bottom layer:** a tileable rust texture. Scale it until the grain suits the object's real size.
2. **Top layer:** the painted metal, with its own lower roughness, so paint shines and rust stays dull.
3. **Wear all over:** mask the paint with noise in object space, with the detail turned up, then put a
   color ramp on it. Sliders close together give crisp chips; far apart gives a soft stain. Moving
   both changes how much paint is gone. Noise scale changes the size and place of the chips.
4. **Worn edges:** add a second mask from the edges (Ucupaint's Bevel Grayscale; in nodes, a Bevel or
   Pointiness mask) through its own ramp. Corners and handles lose paint first.
5. **Hand-placed chips:** a white 2K image mask, painted with a chipped-paint brush and given the same
   ramp so its edges match the noise chips. Turn on random brush angle, or the stamps look
   identical. `X` switches between removing and restoring, and `F` resizes the brush.
6. **Raised edges:** turn on bump for the masks, so paint has thickness and chips look cut into it.
   This is what makes it read as peeling paint instead of a brown print.
7. **Dents and scratches:** a separate layer with color off and only bump on, painted at low strength.
   Without it the paint that is left looks too clean.
8. **Finish:** lower the strength of any mask that shouts, and darken the rust with a curve.

Starting values, read from the video for a fuel can. Not tested here yet, so adjust by eye:

| Setting | Value |
|---|---|
| Noise mask | Scale 13-18, detail 15, roughness 0.5 |
| Noise ramp | Both sliders almost touching, near 0.62 |
| Painted layer | Roughness about 0.5, metallic 0 |
| Bump height | About 0.05 for the masks and for the dents |
| Dent layer strength | Mask opacity about 0.2 |
| Rust texture | Tiled about 5-6 times |

- With bump on and no ramp yet, the object looks like lumpy rock. Tightening the ramp fixes it.
- A new edge mask can turn everything to rust. Move its ramp until only the edges are left.
- The finished can lost roughly a fifth of its paint: big patches along the top edge and handle,
  small scattered chips on the flat sides.
- `rust_coarse_01` and `blue_metal_plate` on Poly Haven match the textures used, and are free (CC0).

### The same thing from plain nodes

No add-on needed. Tested in a Blender 5.3 render on a box: crisp chips on the flat sides, more along the edges and
corners. Not seen in Roblox yet. It covers steps 1 to 6 with flat colors, so swap `rust` for a texture when
the object is seen close up.

| Node | Setting |
|---|---|
| Noise Texture | Scale 15 / size, Detail 15, Roughness 0.5, from Texture Coordinate > Object |
| Bevel, compared with Geometry > Normal by a Vector Math Dot Product | Samples 16, Radius 0.04 x size |
| Map Range on that result | From 1.0 to 0.85, to 0 to 0.22. The 0.22 is how much more the edges wear |
| Math Add, then Color Ramp | Noise plus edges, sliders at 0.61 and 0.63. Lower both for less paint |
| Bump | Invert on, Strength 0.5, Distance 0.05 x size |
| Principled BSDF | Metallic 0, Roughness 0.5 on paint and 0.9 on rust |

```python
def painted_rust(m, size=1.0, paint=(0.05, 0.16, 0.30, 1), rust=(0.16, 0.05, 0.02, 1)):
    """Fill node material `m` with chipped paint over rust. `size` is the object's longest side."""
    n = m.node_tree.nodes; link = m.node_tree.links.new
    bsdf = next(x for x in n if x.type == 'BSDF_PRINCIPLED')
    co = n.new('ShaderNodeTexCoord')

    noise = n.new('ShaderNodeTexNoise')                      # wear all over
    noise.inputs['Scale'].default_value = 15 / size
    noise.inputs['Detail'].default_value = 15
    noise.inputs['Roughness'].default_value = 0.5
    link(co.outputs['Object'], noise.inputs['Vector'])
    chips = n.new('ShaderNodeValToRGB')                      # white = paint is gone
    chips.color_ramp.elements[0].position = 0.61
    chips.color_ramp.elements[1].position = 0.63

    geo = n.new('ShaderNodeNewGeometry')                     # worn edges: compare normals
    bevel = n.new('ShaderNodeBevel'); bevel.samples = 16
    bevel.inputs['Radius'].default_value = 0.04 * size
    dot = n.new('ShaderNodeVectorMath'); dot.operation = 'DOT_PRODUCT'
    link(geo.outputs['Normal'], dot.inputs[0]); link(bevel.outputs[0], dot.inputs[1])
    edge = n.new('ShaderNodeMapRange')                       # 1.0 is flat, lower is an edge
    edge.inputs[1].default_value = 1.0; edge.inputs[2].default_value = 0.85
    edge.inputs[4].default_value = 0.22                      # how much more edges wear
    link(dot.outputs['Value'], edge.inputs[0])
    gone = n.new('ShaderNodeMath')                           # edges push the noise over the ramp
    link(noise.outputs[0], gone.inputs[0]); link(edge.outputs[0], gone.inputs[1])
    link(gone.outputs[0], chips.inputs[0]); gone = chips

    color = n.new('ShaderNodeMix'); color.data_type = 'RGBA'
    link(gone.outputs[0], color.inputs[0])
    color.inputs[6].default_value = paint; color.inputs[7].default_value = rust
    link(color.outputs[2], bsdf.inputs['Base Color'])
    rough = n.new('ShaderNodeMapRange')                      # paint 0.5, rust 0.9
    rough.inputs[3].default_value = 0.5; rough.inputs[4].default_value = 0.9
    link(gone.outputs[0], rough.inputs[0]); link(rough.outputs[0], bsdf.inputs['Roughness'])
    bsdf.inputs['Metallic'].default_value = 0

    bump = n.new('ShaderNodeBump'); bump.invert = True       # chips are cut in
    bump.inputs['Strength'].default_value = 0.5
    bump.inputs['Distance'].default_value = 0.05 * size
    link(gone.outputs[0], bump.inputs['Height']); link(bump.outputs[0], bsdf.inputs['Normal'])
```

Give the mesh a small real bevel first (0.02 x size, 2 segments), and bake it with `bake_maps` from `materials/baking.md`.

To paint the front and back at once, turn off the brush's normal falloff, backface culling, and
occlusion. This suits thin, matching sides only.

To use it in Roblox, bake the result to color, normal, roughness, and metalness maps at the sizes
in `materials/baking.md`. Bump has no slot, so it must end up in the normal map. Rust and
paint are not metal (black); only bare exposed metal is white.

Place wear where there is a cause: edges get knocked, handles get rubbed, and water runs down
from bolts and seams. Leave some paint whole, so the damage stands out.

## Bare rusty metal from nodes

Rust on unpainted metal, made only from Blender nodes, so it needs no textures or add-on. Use it for
pipes, plates, and bolts, or as the rust layer under paint.

One black and white rust mask drives everything, so the maps always agree:

| Goes to | Rust (white) | Bare metal (black) |
|---|---|---|
| Color | Two browns, mixed by a second pattern | Gray |
| Metallic, through an Invert node | 0 | 1 |
| Roughness | High | Low |
| Bump height | Raised | Flat |

- **The pattern** is Noise plugged into the Vector of a Voronoi (Smooth F1), then its Distance into a
  color ramp. This gives branching blotches, where plain noise gives round clouds.
- **Two copies** with different detail stop the rust from being one flat brown.
- **The mask's ramp** sets how much rust there is. Close sliders give clear patches, wide ones a haze.
- **Bump goes last and low.** At full strength the video's model turned into black grit.

This ran in Blender 5.3 on a test model and was baked with the script in `materials/baking.md`. It hasn't been seen in
Roblox. It came out about two thirds rust. The video plugs the mask straight into
roughness, which makes bare metal a perfect mirror, so this uses 0.35 to 0.9 instead.

```python
m=bpy.data.materials.new('Rust'); m.use_nodes=True; o.data.materials.append(m)  # o is the mesh
n=m.node_tree.nodes; link=m.node_tree.links.new; bsdf=next(x for x in n if x.type=='BSDF_PRINCIPLED')
co=n.new('ShaderNodeTexCoord')
def pattern(detail, distortion, low, high):
    noise=n.new('ShaderNodeTexNoise'); v=n.new('ShaderNodeTexVoronoi'); r=n.new('ShaderNodeValToRGB')
    noise.inputs['Scale'].default_value=5.9; noise.inputs['Detail'].default_value=detail
    noise.inputs['Roughness'].default_value=1.0; noise.inputs['Distortion'].default_value=distortion
    v.feature='SMOOTH_F1'; v.inputs['Scale'].default_value=3.7; v.inputs['Smoothness'].default_value=0.8
    r.color_ramp.elements[0].position=low; r.color_ramp.elements[1].position=high
    link(co.outputs['Object'],noise.inputs['Vector'])
    link(noise.outputs[0],v.inputs['Vector']); link(v.outputs['Distance'],r.inputs[0])
    return r.outputs['Color']
def mix(f,a,b):
    x=n.new('ShaderNodeMix'); x.data_type='RGBA'; link(f,x.inputs[0])
    for i,c in ((6,a),(7,b)):
        if isinstance(c,tuple): x.inputs[i].default_value=c
        else: link(c,x.inputs[i])
    return x.outputs[2]
rustVar=pattern(2,0.05,0.25,0.6)
mask=pattern(15,0.0,0.40,0.46)
rust=mix(rustVar,(0.08,0.025,0.012,1),(0.30,0.09,0.03,1))
link(mix(mask,(0.22,0.23,0.24,1),rust),bsdf.inputs['Base Color'])
inv=n.new('ShaderNodeInvert'); link(mask,inv.inputs['Color']); link(inv.outputs[0],bsdf.inputs['Metallic'])
mr=n.new('ShaderNodeMapRange'); link(mask,mr.inputs[0]); mr.inputs[3].default_value=0.35; mr.inputs[4].default_value=0.9
link(mr.outputs[0],bsdf.inputs['Roughness'])
b=n.new('ShaderNodeBump'); b.inputs['Strength'].default_value=0.25; b.inputs['Distance'].default_value=0.05
link(mask,b.inputs['Height']); link(b.outputs[0],bsdf.inputs['Normal'])
```

The pattern covers the whole object evenly. For a real prop, multiply the mask with an edge or
bottom-up mask, so rust gathers at seams, bolts, and where water sits. Bake it before export, since
Roblox can't read Blender nodes.
