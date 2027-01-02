# Uploading meshes and textures from a script

How to get many meshes and textures from Blender into Roblox without the 3D Importer. Read it before uploading a model
or saving an uploaded one into the repo. The method and numbers are ours, used for 27 meshes and 28 textures on
2026-12-29.

**Ask the person first, naming every model.** An upload goes to their Roblox account and can't be fully taken back.

## What it needs

- Studio signed in to the account that owns the game.
- **Studio Settings > Allow Local Plugins To Create Assets** turned on by the person. Don't change it for them. They can turn
  it off again afterwards.
- The Studio MCP's own `upload_asset` takes sounds, pictures, and models, but not a bare mesh. The steps for it are in
  `art/sounds/README.md`.

## Steps

1. In Blender, triangulate each moving part separately, with its scale applied. Run `z-fight-check.md` first.
2. For each part, record two points in studs: its **pivot** (where it turns or slides from, measured from the weapon's
   origin) and its **mid** (the middle of its bounding box, measured from the pivot). Roblox centers a mesh on its
   bounding box, so without `mid` the part lands in the wrong place.
3. Pack the vertices and pixels with zstd and base64 into `StringValue`s in a small place file, then open it in Studio.
   `HttpService` refuses `127.0.0.1`, so a local web server doesn't work. **Keep each place near 15 MB:** one of 36 MB made
   Studio close on a PC with 8 GB of memory.
4. Build an `EditableMesh` or `EditableImage` from the data and upload it:

   ```lua
   AssetService:CreateAssetAsync(editableMesh, Enum.AssetType.Mesh, { Name = name, Description = "" })
   AssetService:CreateAssetAsync(editableImage, Enum.AssetType.Image, { Name = name, Description = "" })
   ```

5. Write each returned id to a file straight away (`art/weapons/uploaded.json`), so a crash never means uploading twice.
6. **Never upload an empty mesh to test the call.** It works, and leaves a blank asset on the account.

**Without a separate place file** (ours, 23 items on 2027-01-02): `art/creatures/pack.py` packs the data, Rojo builds it
into an `.rbxm`, and the MCP's `import_rbxm` loads it into `ServerStorage` of the open place. Save each id as an attribute
on its `StringValue` while uploading, and delete the folder afterwards. The MCP call times out after 30 seconds while the
upload goes on: wait with `get_request_status`, never run it again.

## Building the part

```lua
const part = AssetService:CreateMeshPartAsync(Content.fromAssetId(meshId), {
	CollisionFidelity = Enum.CollisionFidelity.Box,
	RenderFidelity = Enum.RenderFidelity.Precise,
})
part.CFrame = CFrame.new(pivot + mid)
part.PivotOffset = CFrame.new(-mid)

const surface = Instance.new("SurfaceAppearance")
surface.ColorMapContent = Content.fromAssetId(colorId)
surface.RoughnessMapContent = Content.fromAssetId(roughnessId)
surface.MetalnessMapContent = Content.fromAssetId(metalnessId)
surface.NormalMapContent = Content.fromAssetId(normalId)
surface.Parent = part
```

`Precise` is for something held near the camera. Leave props in the world on `Automatic`.

Put points such as `Muzzle` and `RightHand` in the body part as `Attachment`s, at `point - mid`. Save the finished models
over the system's `.rbxm` with the MCP's `export_rbxm`, then build with Rojo.

**Set a model's `PrimaryPart` in code after cloning it.** Rojo's live sync left it empty on all five of our `.rbxm` models,
though `rojo build` kept it. Joints kept their parts both ways.

## Checking it

- Each part's `Size` matches Blender's within 0.002 studs. All 27 did.
- The textures show in a playtest, in the hand as well as in the edit view.
- After publishing, join the real game once. Studio can show an asset that the published game isn't allowed to load.
