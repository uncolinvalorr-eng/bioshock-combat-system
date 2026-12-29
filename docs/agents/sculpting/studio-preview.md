# Seeing a sculpt in Studio

Part of `sculpting.md`. Read that first for what applies to every part.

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
