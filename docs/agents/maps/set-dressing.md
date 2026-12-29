# Set dressing

Part of `maps.md`. Read that first for what applies to every part.

Turning a finished, empty room into a place someone left behind. The method is from Quixel's "Create an abandoned apartment in UE4: Set
dressing" (Isac Crafoord, May 2020). The video gives almost no numbers, so sizes and counts here are marked: video (counted or seen in
its frames), Roblox (its docs), or ours, which are untested starting values.

## Before placing anything

1. **Write the room's story in one sentence:** who used it, what went wrong, and how long ago. Example: "A pipe burst in the clinic,
   and the staff left in a hurry." Every large prop and stain must fit it.
2. **Collect 3 to 5 photos** of real rooms like it (ours). List what they share: where stains start, what lies on the floor.
3. **Pick a small set first and reuse it:** 8 to 12 props, 3 or 4 debris pieces, and 4 to 6 stain images for a room (ours). The video
   reuses the same few everywhere. The whole room has to look right, not one prop.

## Order

Finish each layer before starting the next. Stop after any layer that already tells the story.

| Layer | What to do | Starting amount in a 20 x 40 stud room (ours) |
|---|---|---|
| 1. Light | Open or close holes in the ceiling, windows, and doors until light falls where players should look | 1 main light, 1 or 2 small ones |
| 2. Base surfaces | Clean material in the middle of walls, dirty near corners, floor, and ceiling | Dirty part 1 to 3 studs in from each edge |
| 3. Stains | Leaks, cracks, and damp, layered over each other | 4 to 8 on the main wall, 2 to 4 on others |
| 4. Large props | Table, pipes, cabinet, a board against the wall | 3 to 5 |
| 5. Medium props | Stool, bucket, wall box, bottles | 5 to 8 |
| 6. Debris | Paper, plaster, and glass, mostly along walls and in corners | 6 to 10 patches |
| 7. Life | Plants, moss, or barnacles where light or water gets in | 2 to 4 patches |

The video's demo corridor has about 8 stains on its long wall and 4 on the end wall (counted from its editor icons).

## Rules

- **Debris gathers in corners and along walls** (video). Put about 80% of it within 2 studs of a wall, and keep the walking path clear (ours).
- **Nothing sits at exactly 90 degrees** (video). Turn each loose prop 5 to 25 degrees off the wall's line, and give copies side by side
  different angles (ours). Fixed things such as pipes and cabinets stay straight.
- **Every effect needs a cause** (video). A leak starts at a pipe, a crack, or the ceiling, and runs straight down. Then add the puddle and the
  rotten floor below it.
- **Layer the floor from old to new** (video): floor, damage, paper and rubbish, dead plants, live plants.
- **Place by hand what players see within 10 studs** (ours). The video uses no scatter tool, because random props tell no story.
- **Same age for everything** (video). It runs each clean prop through a grime pass. Here, multiply the prop's
  `SurfaceAppearance.Color` or `Color` by about 0.75 with a slight green or brown tint (ours), so nothing looks new.
- **Leave quiet areas.** Keep about a third of each wall and floor plain, so the clues stand out (ours).
- **Check the same view each time.** The video returns to one fixed camera after every prop. Save 2 or 3 views at eye height, 4.5 studs.

## In Roblox

| In the video | Here |
|---|---|
| Vertex paint that blends two wall materials | Roblox has no such brush for parts. Split the wall into a clean `MaterialVariant` panel and dirty strips, and hide each seam behind trim, a pipe, or a stain |
| Decals projected onto any surface | A `Decal` stretches over the whole face of its part (Roblox). Put each stain on its own thin, invisible part, using `addStain` below |
| Dozens of decals | Decals don't batch well (Roblox). Use at most 12 in one room, and tag the small ones `FullGraphicsOnly` (ours) |
| Merging the placed ceiling tiles into one mesh | Copy the same mesh with the same material, which already batches. Merge in Blender only if the tiles never change |
| Megascans props | Our own meshes. Fab's license for that library must be checked before any of it is used here |

- `Decal` also has `NormalMapContent`, `RoughnessMapContent`, and `MetalnessMapContent` (Roblox). A roughness map makes a leak look wet: use
  about 0.2 roughness for wet and 0.8 for dry (ours).
- To layer two stains on one part, raise `ZIndex` on the upper one, in steps of 10 (Roblox).
- Keep collisions off debris under 1 stud high, so players and enemies don't catch on it (ours).

## Placing a stain

Raycast to the wall, then pass the result. `layer` starts at 0. Each stain over another one gets the next number, which keeps them 0.02
studs apart so they don't flicker.

```lua
local function addStain(
	hit: RaycastResult,
	image: Content,
	size: Vector2,
	degrees: number,
	layer: number
): Part
	const normal = hit.Normal
	-- On floors and ceilings, "up" would point the same way as the normal.
	const up = if math.abs(normal.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
	const thickness = 0.05
	const front = 0.02 * (layer + 1)

	const part = Instance.new("Part")
	part.Name = "Stain"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(size.X, size.Y, thickness)
	part.CFrame = CFrame.lookAlong(hit.Position + normal * (front - thickness / 2), normal, up)
		* CFrame.Angles(0, 0, math.rad(degrees))

	const decal = Instance.new("Decal")
	decal.Face = Enum.NormalId.Front
	decal.ColorMapContent = image
	decal.Parent = part
	part.Parent = workspace
	return part
end
```

- Leaks: 2 to 3 studs wide, 5 to 8 tall, 0 degrees, top edge at the source. Cracks and damp: 3 to 6 studs, any angle (ours).
- Mirror a copy by setting `Decal.UVScale` to -1, 1 and `UVOffset` to 1, 0 (calculated from Roblox's description, untested).
- **Damp needs no upload (playtest).** Use `Content.fromUri("rbxasset://textures/particles/smoke_main.dds")` with `Color3` (14, 18, 12),
  stretched to 2.4 to 3.4 wide by 8 to 13 tall under a pipe. Overlap two per spot, 0.02 studs apart.
- **Don't use plain dark parts as stains.** At 0.45 transparency, their hard edges look like painted rectangles (playtest).
- **Keep `CanQuery` off**, or bullet holes land on the invisible box (playtest).
- **Paper (playtest):** a 0.75 x 1 stud part in `SmoothPlastic`, (178, 170, 144). `Fabric` made it look like wood planks. The
  playtest's papers never overlapped. Where they do, keep each 0.02 studs above the last, like any other layer.
- Cracks and other detailed stains need images with a see-through background. Uploading publishes them, so get the person's OK first.

## Check it worked

- Show a screenshot to someone who doesn't know the story. They should be able to say what happened in one sentence.
- Walk the room at eye height: nothing floats, nothing flickers, and no loose prop lines up with the wall.
- Walk an enemy and a player from door to door. Neither stops on debris.
- Count the stains, and compare the frame time with them hidden. If they cost over 0.5 ms (ours), merge some into the wall's texture.
