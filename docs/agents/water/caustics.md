# Caustics: moving light from water

Part of `water.md`. Read that first for what applies to every part.

Caustics are the bright, moving web of lines that water throws on nearby surfaces. In a flooded city they belong on ceilings and
walls above lit water, and on floors under it. The reference is dev Amos's "Skyven - Water Caustic Effect Showcase" (April 2024), 34 seconds
with no explanation. What it shows is labeled video. How it was made is our reading of the frames. Other values are ours, and
only the section marked tested has been tried in Studio.

## What the video shows

- **The pattern bends over the character** and slides across it, and walls the sun doesn't reach have none. So it is real sunlight passing
  between moving shapes above the water, not an image on the walls.
- Cells are uneven, from round to long. Lines are thinner between cells and thicker where three meet, about 1/6 of a cell wide (estimated).
- The lines change shape visibly every 0.1 seconds, not only their position.
- On walls, cells stretch along the light's direction, up to about 3 times longer than wide (estimated).
- Soft light shafts at the same slant join the surface to the pattern.
- The lines are brighter than the surface but keep its color family. The uploader says the recording came out too bright.

## Which way to do it

| Way | Good | Bad | Use it for |
|---|---|---|---|
| Two scrolling `Texture`s | Cheap, works without the sun | Doesn't fall on characters. Needs one image upload | Ceilings and walls of flooded rooms. Start here |
| A colored light under the water | No upload. Works now (tested) | A steady glow, with no moving lines | Every lit pool. Use it under the textures too |
| Light through moving shapes, as in the video | Falls on everything, characters too | **Failed with a lamp** (tested). It may need the sun | Don't use indoors |

### Tested in Studio (one player, one PC, 2026-12-29)

**The glow, which works:** one `SpotLight` in an invisible part 0.5 studs above the pit floor, `Face` Top, `Brightness` 3, `Range` 26, `Angle` 130, `Color`
110, 210, 200, `Shadows` off. It lights the walls and ceiling teal and makes the water look lit from inside. In the screenshot, no light leaked
onto the floor beside the pool. The code is `buildPoolLight` in `tools/map/build.luau`.

**The moving shapes, which failed:** 121 plates, each 0.62 x 0.05 x 0.62 studs and about 0.72 apart, at height -1.6. A `SpotLight` below them at -3.7
faced up, with `Brightness` 6, `Range` 40, `Angle` 120, and `Shadows` on. The ceiling at height 17 showed an even glow and no pattern. Don't
repeat this with a lamp.

## Making the image

This draws our own tileable image, so no one else's art is needed. Run it with Blender (`modeling/scripted.md` has the command).

```python
import bpy, sys
import numpy as np

def caustics(path, size=512, cells=7, line=0.16, seed=1):
    """A white, tileable web of light on a see-through background."""
    rng = np.random.default_rng(seed)
    grid = np.stack(np.meshgrid(np.arange(cells), np.arange(cells)), -1).reshape(-1, 2)
    points = grid + rng.uniform(0.1, 0.9, grid.shape)
    axis = np.arange(size) / size * cells
    x, y = np.meshgrid(axis, axis)
    # Whole waves per tile bend the lines without breaking the repeat.
    turn = 2 * np.pi / cells
    x, y = (x + 0.22 * np.sin(turn * 2 * y) + 0.10 * np.sin(turn * 5 * y + 1),
            y + 0.22 * np.sin(turn * 2 * x + 2) + 0.10 * np.sin(turn * 4 * x))
    near = np.full((2, size, size), 1e9)
    for px, py in points:
        dx, dy = np.abs(x - px) % cells, np.abs(y - py) % cells
        d = np.hypot(np.minimum(dx, cells - dx), np.minimum(dy, cells - dy))
        near[1] = np.minimum(near[1], np.maximum(near[0], d))
        near[0] = np.minimum(near[0], d)
    glow = np.clip(1 - (near[1] - near[0]) / (2 * line), 0, 1) ** 1.5
    pixels = np.ones((size, size, 4), np.float32); pixels[..., 3] = glow
    image = bpy.data.images.new('Caustics', size, size, alpha=True)
    image.pixels.foreach_set(pixels.ravel())
    image.filepath_raw = path; image.file_format = 'PNG'; image.save()
    return glow

caustics(sys.argv[-1] + '/caustics.png')
```

Uploading it publishes it, so get the person's OK first.

## Placing it

1. Put a thin, invisible part over the ceiling or wall: 0.05 studs thick, its face 0.02 studs off the surface. Turn off `CanCollide`, `CanQuery`,
   `CanTouch`, and `CastShadow`.
2. Add **two** `Texture`s to the face that points at the player, both with the image. One alone looks like sliding wallpaper.

| Property | Layer 1 | Layer 2 |
|---|---|---|
| `StudsPerTileU`, `StudsPerTileV` | 14, 14 | 19, 23 |
| `Transparency` | 0.75 | 0.85 |
| `Color3` | 190, 225, 205 | The same |
| `ZIndex` | 10 | 20 |
| Attribute `Drift`, studs a second | 0.5, 0.3 | -0.35, 0.4 |

3. Tag both `Caustics`. On walls, make `StudsPerTileV` twice `StudsPerTileU`, for the stretched look.
4. **Keep it near the water:** cover walls to 6 studs above the surface, and the ceiling only over the pool.
5. If the room is too dark to show it, set `EmissiveMaskContent` to a black and white version of the image, with `EmissiveStrength` 0.5.
6. Put a dim lamp or window near the water, so the light has a source.

One tile holds 7 cells, so cells are 2 studs wide on layer 1.

## Moving it

Run this on the client:

```lua
const CollectionService = game:GetService("CollectionService")
const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")

const TAG = "Caustics"

local function drift(deltaTime: number)
	if GuiService.ReducedMotionEnabled then
		return
	end
	for _, texture in CollectionService:GetTagged(TAG) do
		const speed = texture:GetAttribute("Drift")
		if not texture:IsA("Texture") or typeof(speed) ~= "Vector2" then
			continue
		end
		-- Wrapping at one tile keeps the number small, and the jump can't be seen.
		texture.OffsetStudsU = (texture.OffsetStudsU + speed.X * deltaTime) % texture.StudsPerTileU
		texture.OffsetStudsV = (texture.OffsetStudsV + speed.Y * deltaTime) % texture.StudsPerTileV
	end
end

RunService.PreRender:Connect(drift)
```

- Use at most 8 textures (4 surfaces) in view. Decals and textures don't batch well (Roblox).
- Tag the parts `FullGraphicsOnly` too, so phones skip them (`lighting.md`).

## Check it worked

- The image: the script's edges matched. The largest step across the seam was 0.14, and 0.16 inside the image (measured).
- Watch one spot for 10 seconds. You shouldn't be able to follow one cell across the whole surface.
- Squint: the pattern should be the third or fourth thing you notice. If it's the first, raise `Transparency` by 0.05.
- No flicker against the wall while walking past, and no hard edge where the part ends.
