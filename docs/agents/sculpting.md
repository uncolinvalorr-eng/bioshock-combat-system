# Sculpting and baking

For organic shapes: creatures, faces, cloth folds, rock. Hard-surface props follow `modeling.md`.
Two models are made. The high poly holds the detail, and the low poly goes in the game wearing a
normal map baked from it.

## Order

1. Block out the big shapes and check the outline from the front, the side, and three-quarter.
2. Add the forms that give character: brow, lids, lips, cheek hollows, jaw.
3. Add folds, then small texture (warts, pebbles, cracks, scars).
4. Make the low poly, unwrap it, and bake.
5. Check for holes and z-fighting, then look at it in Studio.

Render after every pass and fix the worst thing first. Fine detail never rescues a weak outline.

## What makes a creature read well

- Small, sunken eyes under a heavy lid that slopes down toward the nose look threatening. Large
  round eyes with a visible white ring look comical.
- Uneven teeth look natural. Choose the lengths by position: a random length can put one giant
  tooth in the middle.
- Hollow the cheeks and temples and run a bony ridge from brow to lip. A smooth ball with features
  stuck on looks like a toy.
- Push the lower jaw past the upper one and let a few long fangs sit to the side of the center.
- Set colors by region: dark back, paler throat, raw red mouth, one warm accent for the eyes.
- Leave some areas calm. Fade the skin texture out near the eyes and lips.
- Group folds where the form bends, with a valley under each peak, and smooth out any that repeat.

## Sculpting by hand in Blender

- Keep low and high poly in separate collections. Unwrap the low poly and give it materials first.
- Mark sharp edges (select one, Shift+G > Sharpness) and crease them (Shift+E), then shade smooth.
- Duplicate the collection for the high poly, apply any Mirror modifier, add Subdivision (up to level 6, less for small parts), apply it,
  and set the origin to the geometry.
- Sculpt with symmetry on. Smooth edges that came out too harsh, use Crease for folds (Ctrl flips
  it to raise a peak), and Clay Strips for light texture.
- A symmetric sculpt can share mirrored UVs, which saves texture space.

- Useful brush strengths: Smooth 0.7, Crease 0.25, Clay Strips 0.15 to 0.4. Zoom out often to
  judge the folds at the size a player sees.

### Laying out cloth folds

- On a sleeve, run diagonal folds in from both sides so they interlock in a zigzag. Avoid parallel
  rings.
- Pack folds closer toward the cuff and leave the shoulder calmer. Keep hem and cuff bands clean.
- On a jacket back, fan pull lines out from the collar and hang a soft U-shaped sag between the
  shoulder blades. On the front, run folds from the armpit and side toward the opening.
- Carry folds over the corners of a blocky limb, or each side looks like a separate picture.

## Sculpting by script

Run Blender headless. The shape is a numpy distance field (negative inside) on a voxel grid:

- Combine ellipsoids and tapered strokes with a smooth minimum, and carve with a smooth maximum.
  Mirror by using `abs(X)`.
- **Compute each stroke only in the box around it.** Running every stroke over the whole grid took
  over 200 seconds; boxed strokes brought the whole run to about 13. Use float32.
- Draft with a coarse voxel size (about 1% of the model's width) and go finer for the last pass.
- Turn the field into a mesh with `openvdb`: `FloatGrid.copyFromArray`, then `convertToQuads`.
- Push vertices along their normals for detail (noise, cell noise for warts, sines for folds), and
  paint color and roughness into vertex colors from the same masks.
- Keep eyes, teeth, and tongue as separate objects.
- Sample curved paths with a spline. Straight pieces between points show as kinks.
- After carving a mouth, add the jaw wall and the back of the throat again as their own strokes.

The boxed stroke, where `f` is the field, `lo` the grid's corner, `n` its size, `VOX` the voxel
size, and `AX`, `Y`, `Z` the open grid axes (`AX` is `abs(X)`):

```python
def smin(a, b, k):
    h = np.maximum(k - np.abs(a - b), 0) / k
    return np.minimum(a, b) - h * h * k * .25

def stroke(f, P, R, blend, cut=False, k=.04):
    P = np.array(P, np.float32); pad = max(R) + max(blend, k) + .03
    a = P.min(0) - pad; b = P.max(0) + pad; a[0] = -b[0]
    i0 = np.clip(((a - lo) / VOX).astype(int), 0, n - 1)
    i1 = np.clip(((b - lo) / VOX).astype(int) + 2, 1, n)
    sl = tuple(slice(int(u), int(v)) for u, v in zip(i0, i1))
    x, y, z, g = AX[sl[0]], Y[:, sl[1]], Z[:, :, sl[2]], None
    for q in range(len(P) - 1):
        A = P[q]; d = P[q + 1] - A
        h = np.clip(((x-A[0])*d[0] + (y-A[1])*d[1] + (z-A[2])*d[2]) / (d @ d), 0, 1)
        c = np.sqrt((x-A[0]-h*d[0])**2 + (y-A[1]-h*d[1])**2 + (z-A[2]-h*d[2])**2)
        c = c - (R[q] + (R[q + 1] - R[q]) * h)
        g = c if g is None else smin(g, c, k)
    f[sl] = -smin(-f[sl], g, blend) if cut else smin(f[sl], g, blend)
    return f
```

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

## Checks

- **Holes:** a carve can break through a thin wall. Look for background showing through the mouth
  and sockets, and check that every edge has exactly two faces before separate parts are trimmed.
- **Z-fighting:** compare every face with nearby faces of the other parts, and count pairs that
  face the same way and almost touch. Sink the touching faces; moving the whole part only moves
  the problem. Two faces back to back on a thin fin are fine.
- **Z-fighting numbers:** on that same model, faces within 0.004 units and nearly parallel (dot
  product over 0.97) count. Push each one 0.012 into the body and repeat until none are left.
- **Tunnels:** compare vertices - edges + faces with 2 on the closed sculpt. Each missing 2 is one
  tunnel. The test head still had 7 small ones that were never traced, so look for them next time.
- **Export in world space.** Apply each object's transform, or eyes placed as objects end up at
  the model's center.

## Trying it in Studio without uploading

`EditableMesh` with `CreateMeshPartAsync`, and `EditableImage` with
`CreateSurfaceAppearanceAsync`, show the mesh and its maps from local data. Create them on the
client, since editable images don't replicate. Blender (x, y, z) becomes Roblox (x, z, -y), and
the texture's V is flipped.

- Ship the numbers and base64 pixels as `.txt` files under 200,000 characters each, which Rojo
  turns into `StringValue`s. Decode pixels with `EncodingService:Base64Decode`. Maps at 512 px
  took about two seconds to load along with the mesh.
- Start lamps low. `SpotLight` brightness of 7 to 9 washed everything out; about 2 for the key and
  3 for the rim, at 20 studs away, worked. A colored light also tints everything near it, so keep
  a glowing lure at about 0.3.
- Judge colors in Studio as well as in Blender. The same maps looked bluer and paler there.

Studio's automatic quality can fall to level 1, where lighting looks flat and normal maps and
highlights hardly show. Check the quality level before judging a material, and check the model at
low quality too, because phones may show it that way.

Not tested yet: the maps at high quality in Studio, painted-in light on a creature, and rigging a
sculpted head. At 512 px, skin on a head this size looked blurry up close.
