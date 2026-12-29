# Retopology and texturing

Part of `characters.md`. Read that first for what applies to every part.

## Retopology

For turning a scan or simulation into a low poly garment:

- Snap to faces: **Face Project** to place points you can see, **Face Nearest** to extrude around a
  sleeve. Turn on the Retopology overlay.
- Rough out the large panels first with few loops, and add more later. Do the collar last, with
  snapping off.
- Follow the garment's real seams. They are the natural place for UV seams too.
- Smooth uneven quads with Relax or Smooth, leaving the seams alone, then snap again.
- Check the unwrap: panels should look like flat sewing pieces with straight edges. A wobble there
  shows which vertex is out of place.

## Texturing

- Give the most texture space to what players look at: face, hair, and chest.
- Share space between mirrored limbs. Skip this if the two sides must differ.
- Use as few materials as possible. One per character is ideal, two at most.
- Work in layers: base color, shadow, detail, then dirt. Darken slightly toward the feet with a
  gradient.
- Set Blender's color view transform to **Standard**, not AgX, or colors won't match the game.
- **Painted (anime) style:** use a base, one shadow color, and a few highlights. Add thin dark lines
  where materials meet, and drop shadows under collars, belts, and cuffs. Sharp ends on shadows
  look better than round ones.
  - Paint shadows on their own layer: black, at 24 to 32% opacity in one tutorial, raised to 58% at the end. Blur that layer for a softer,
    stylized look.
  - Paint each fold wider than needed, then carve it to a curved, pointed shape with the eraser. Start
    folds at the hem, an opening, or the armpit. A thin dark line along one edge makes a crease.
  - A few triangle-shaped folds are enough. Do the back too.
  - Model an edge loop where a trim or border goes, so it can be filled by face and stays crisp.
  - Clothes made of a single layer can't have a different color inside. Give open robes and wide
    sleeves real inner faces before unwrapping.
  - Only the color map needs exporting.
- Apply the Subdivision modifier **before** unwrapping. Applying it later ruins the texture.
- Leave a gap between UV islands (0.01 in Smart UV Project), and check with **Select Overlap** that
  nothing overlaps. Smart UV Project is fine for flat color, but its many seams show with normal maps.
- **Realistic style:** don't paint shadows into the color map. Use the normal and roughness maps.

### Numbers to work with

| Thing | Value |
|---|---|
| Smart UV Project island margin | 0.01 |
| Texture size | 1024 for a character, or 1024 x 512 when the layout is wide. Bake at 2048 at most |
| Reference images | Opacity 0.5 while modeling |
| Crease on armor edges | 0.6 |
| Anime clothing, whole character | About 2,800 triangles in one tutorial |
| Hair | 1,100 to 1,300 triangles |
| Full detailed anime character | About 9,000 triangles |
| Layered clothing | 4,000 triangles at most, a Roblox rule |

## Anime look in Roblox

- **Outline by modifier**, checked in Blender 5.3: Solidify with `thickness` -0.03, `offset` -1,
  `use_flip_normals` on, and `use_rim` off. The thickness is ours, for a model about 2 units tall.
- **Outline by hand:** duplicate the mesh, push it out slightly, flip its normals, and give it its own
  material. In Studio, set it to Neon with `DoubleSided` off. It can be recolored by script. It
  doubles the triangles, so keep it for small or important meshes.
- **Flat shading:** copy the normals of a flat plane onto the mesh with a Data Transfer modifier
  (Face Corner Data, Custom Normals). The mesh then ignores its own shape when lit. Remove smooth
  shading and old custom normals first. Its brightness can still shift with the camera angle.
- If a texture looks greasy, set the part's `Material` to Fabric. With a `SurfaceAppearance`, use a
  white roughness map instead.
