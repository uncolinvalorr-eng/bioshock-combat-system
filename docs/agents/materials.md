# Materials, textures, and graphics vocabulary

How surfaces get their look in this game, and what common graphics terms mean in Roblox. Read it
before texturing a mesh, adding a material, or following a tutorial made for another engine.
Roblox's rules come from its [PBR textures](https://create.roblox.com/docs/art/modeling/surface-appearance),
[texture specifications](https://create.roblox.com/docs/art/modeling/texture-specifications), and
[materials](https://create.roblox.com/docs/parts/materials) pages.

Realism is built in three layers: modeling, then materials, then lighting. Each one depends on the
one before, so fix a weak model or material before trying to hide it with lighting.

## Parts in their own files

Read only the ones the task needs.

| File | Read it when |
|---|---|
| `materials/pairing.md` | Choosing the wall, trim, and floor materials for a room |
| `materials/rust-and-paint.md` | Making worn, painted, or rusty metal |
| `materials/baking.md` | Turning a Blender material into Roblox texture maps |
| `materials/trim-sheets.md` | Texturing many walls, ledges, or frames from one shared sheet of strips |

## Vocabulary

| Term | Meaning | In Roblox |
|---|---|---|
| PBR | Several images (maps) that together describe how a surface reacts to light | `SurfaceAppearance` or `MaterialVariant` |
| Albedo, base color, diffuse | The plain color, with no shadows painted in | `ColorMap` |
| Normal map | Fake bumps and grooves, with no extra triangles. Blue and purple | `NormalMap`, **OpenGL format only** |
| Roughness | White is matte, black is shiny | `RoughnessMap` |
| Smoothness, gloss | Roughness inverted. Unity uses it | Invert it to get roughness |
| Metalness | White is bare metal, black is anything else. Rarely in between | `MetalnessMap` |
| Emissive | Parts that glow | `EmissiveMaskContent` and `EmissiveStrength`, on either one |
| Ambient occlusion (AO) | Soft shadow in cracks and creases | No slot for it. Leave it out, or bake a faint amount into the color |
| Height, displacement | Fakes depth from a black and white image | No slot for it. Use the normal map, or model the shape |
| UV map | How the flat image wraps around the mesh | One UV set per mesh, inside the 0 to 1 square |
| Texel | One pixel of a texture on a surface | See the sizes below |
| Tileable | An image that repeats with no visible seam | `MaterialVariant`, sized with `StudsPerTile` |
| Trim sheet | One texture holding strips (bricks, trim, pipes) that many meshes share | One set of maps, with each mesh's UVs on the strip it needs |
| Channel packing | Three black and white maps stored in one image's red, green, and blue | Not used. Upload each map as its own image |
| LOD | Simpler versions of a model shown farther away | `RenderFidelity` Automatic, or `LevelOfDetail` SLIM on a model with streaming on |
| Draw call | One instruction to draw something. Fewer is faster | Same mesh and same surface share one |
| Direct light | Light straight from the sun or a lamp | Sun, `PointLight`, `SpotLight`, `SurfaceLight` |
| Indirect light, GI | Light that bounced off something first. Most of what looks realistic | Approximated with `Ambient`, `OutdoorAmbient`, and `EnvironmentDiffuseScale` |
| Baked light, lightmap, light probe | Lighting worked out before the game ships | No setting for it. Skip those tutorial steps |
| Reflection probe | A stored reflection for shiny objects | Nothing to place. `EnvironmentSpecularScale` sets the strength |
| Render pipeline (URP, HDRP) | The system that draws the frame | Nothing to choose. The nearest choice is `LightingStyle` |

## Which one to use

1. **Built-in material** first. It uses the least memory.
2. **`MaterialVariant`** for a surface that repeats over large areas: walls, floors, metal plating.
3. **`SurfaceAppearance`** for one mesh with its own UVs: weapons, machines, hero props. A mesh gets
   only one.

The built-in Fabric material is too coarse for clothes on a character. Use SmoothPlastic or a
`SurfaceAppearance` there, and keep Fabric for banners and carpets.

**Brass on plain parts (ours, tested 2026-12-29):** `Foil` with `Color` 140, 114, 74 looked better than `Metal`, which came out as
flat mustard. Both still look plain without a texture, so use a `SurfaceAppearance` on brass the player sees up close.

Don't cover walls with `Texture` or `Decal` instances. They batch poorly and add draw calls.

## Rules

- **Detail goes in the normal map.** A brick cube modeled brick by brick took 12,000 triangles in
  the source tutorial. A plain cube with a normal map took 12 and looked close. Model only what
  changes the outline.
- **Choose maps by what the thing is made of**, and check them under several lights. Don't tune them
  to look good in one room.
- **Vary the roughness.** Worn edges, grime, and fingerprints do more for realism than a sharper
  color map.
- **Reuse before adding.** Build a room from a small kit of pieces that share a few materials. Upload
  each mesh and texture once, since a second upload of the same file doesn't batch with the first.
- **Recolor with `SurfaceAppearance.Color`** instead of uploading a texture for each color.
- **A trim sheet is for sharing**, not for packing unrelated textures into one image. See `materials/trim-sheets.md`.

## Texture size

| Object, in studs | Size |
|---|---|
| 2 x 2 x 2 | 256 |
| 4 x 4 x 4 | 512 |
| 8 x 8 x 8 | 1024 |

A PBR set is up to five images, and halving the size cuts memory to a quarter. Roughness and
metalness can usually be smaller than the color map. Start at 1024 or lower. Roblox's
texture page says it takes up to 4096, though a line further down still says 1024. Either way, 2K and
4K are too big for props.

## Getting textures

[ambientCG](https://ambientcg.com) and [Poly Haven](https://polyhaven.com) are free. Check the
license on any other site before using it.

1. Ask the person before adding a new material set.
2. Download the 1K version and unpack it.
3. Use the color, roughness, metalness, and **NormalGL** files. NormalDX makes bumps look like
   dents. Leave out AO and displacement.
4. Uploading an image to Roblox publishes it to an account. Get the person's OK first.
