# Finding layouts and references in real places

Part of `maps.md`. Read that first for what applies to every part.

Using Google Maps for layouts, buildings, and prop placement. From World of Level Design's "11 Ways to Use Google Maps 3D" (labeled
video, 2017, so buttons may have moved). Claude can't fly around in Maps, so the person does the looking and sends screenshots.

## Steps

1. **Set a goal and a timer before opening it.** One kind of building or one district, and 1 hour. The video allows 1 to 3 hours, because
   the search never ends by itself.
2. Open Google Maps, search for the city, and choose **Satellite**, then **3D** (video).
3. **Move:** drag to slide, wheel to zoom, **Shift + drag to turn around a spot**, left and right arrows to turn smoothly (video).
4. **Drop to the street:** point at a road and keep zooming in until a circle appears, then once more. Zoom out to leave. If the circle won't
   come, click **2D** first (video).
5. **Look back in time:** Street View has a date menu. Use it when a building is gone or closed, or to compare paint colors (video).
6. **Save** each find as a PNG with its address in the name, so it can be found again (video). On Windows, press Win + Shift + S.

## What to save for one map

| Picture | How many (ours) | Used for |
|---|---|---|
| Straight down in **2D** | 1 to 3 | The layout. Real streets bend and meet at odd angles, which drawings from the head rarely do (video) |
| The same spot in 3D | 2 | Heights and how the blocks fit together |
| Street View, whole building | 3 to 5 | Walls, windows, doors |
| Street View, close | 5 to 10 | Materials, wear, and where people really put bins, signs, and pipes |

## From a real plan to our map

1. **Get its size:** right-click the map, choose **Measure distance**, and click both ends.
2. **Turn meters into studs:** 1 meter is 3.57 studs (Roblox counts 1 stud as 0.28 m). Our 148 x 224 stud map is about 41 x 63 m, the
   size of one large building, so look for a building or a courtyard, not a district.
3. **Trace only the walkable ground**, then keep 3 main paths and close the rest (`team-layout.md`).
4. **Make it fair:** use one half and turn it 180 degrees, as `tools/map/arena.luau` does (ours).
5. **Angles:** straighten the streets for now. `check.luau` handles turned pieces, but `measure.luau` ignores rotation, so a turned wall
   would give wrong times and views without any error. Fix `measure.luau` before placing the first one.

## Limits

- **References only.** Never put a Maps or Street View picture in the game as a texture; those images belong to Google (ours).
- Leave out real business names, signs, faces, and house numbers (ours).
- For our style, try art deco districts such as Miami Beach. They show outsides, so indoor pictures have to come from elsewhere.

## Check it worked

- Each saved picture has an address and a job from the table. Delete the ones without a job.
- The traced plan has 2 or 3 main paths, and `lune run tools/map/measure` passes after it's built.
