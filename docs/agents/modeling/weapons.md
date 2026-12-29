# Weapons

Part of `modeling.md`. Read that first for what applies to every part.

1. Trace the reference's outline on a flat plane, using few vertices, and mirror it down the middle.
   Fix a crooked reference by eye instead of copying it.
2. Pull the center line or faces out for thickness, then mark the hard edges sharp.
3. For curved guards and handles, keep a Subdivision modifier on while shaping and crease the edges
   that stay hard (`Shift+E`). Apply it at the end and dissolve every loop that doesn't change the shape.
4. Make guards, gems, and straps thicker than the drawing. A blocky arm hides thin parts, so check the
   size in a character's hand.
5. Build a handle wrap by duplicating a loop of the handle, scaling it out, and angling it. Delete
   faces that no one can see.
6. Paint small scratches and engravings into the color or normal map. Model only chips that change
   the outline, and add them after the mirror is applied so the sides differ.
7. Unwrap with the mirror still on to share texture space. Apply the mirror first where the two sides
   need different paint.
8. Give the handle its own mesh and texture only if one texture looks blurry, since each extra one
   costs memory.
9. Before export: apply modifiers, merge by distance, triangulate last, and join parts that share a
   texture.

Metal looks right only with reflections and suitable lighting. Test it in the game's own lighting
before settling on roughness. Painted color looks the same almost anywhere.

## Building weapons by script

Tested 2026-12-29 in Blender 5.3 on a revolver, a machine gun, a pipe wrench, a shotgun, a crossbow, a grenade launcher, and a
chemical sprayer. The scripts are in `art/weapons/` once the
foundation branch is merged: `shapes.py` (helpers), `weapons.py` (designs), `build.py` (checks, bake, renders, export).

1. Trace the side view as `(forward, up)` points. Scale so a pistol grip is about 0.45 studs tall.
2. Use flat plates with a 0.004 to 0.014 stud bevel for frames, turned rings for barrels and drums, and rounded
   cross-sections along a line for grips and stocks.
3. Render a side view and an angled view before baking. Look for gaps around moving parts and pieces that poke out.
4. Run the z-fighting check on the separate pieces, with a gap of 0.004 at this size. Sink or shift anything it lists.
5. Give each moving part (drum, hammer, trigger, magazine, bolt, jaw) a face number, join everything, unwrap, and bake
   once. Then split by that number, so all parts share one set of maps.
6. Move each split part so its origin is its pivot, and save the pivots, the muzzle, and the hand positions beside the mesh.
7. Import the FBX again and check for 0 open edges, scale 1, and UVs inside 0 to 1.

| Setting | Value |
|---|---|
| Triangles | Revolver 5,212, machine gun 6,376, wrench 4,944, shotgun 4,652, crossbow 5,044, grenade launcher 5,588, sprayer 6,672. Over the 4,000 budget, for weapons held up to the camera |
| Lengths in studs | Revolver 1.81, machine gun 3.01, wrench 2.08, shotgun 3.36, crossbow 2.26 (1.48 wide), grenade launcher 2.0, sprayer 1.92 |
| Unwrap | Smart UV Project, angle 60 degrees, island margin 0.004 |
| Maps | 1024 px, four per weapon |
| Rounded edges and wear | Bevel shader node, radius 0.012, 8 samples, into the normal. Edge wear is where it differs from the plain normal |
| Dirt | Ambient Occlusion node, distance 0.08, mixed faintly into color and roughness |
| Bake samples | 24 for color and normal, 12 for roughness and metalness |
| Time | About 15 seconds a weapon on the graphics card (OptiX), after a slower first run |

- Olive or dark patches in a normal map are inside-out shading. Find their faces before worrying: here all were sealed
  inside other parts.
- With `--factory-startup`, Blender uses the processor until the script sets `compute_device_type` to `OPTIX`, turns
  the card on, and sets `scene.cycles.device` to `GPU`.
- Not tested in Roblox yet: the look of the maps there, which needs an upload.

### Mistakes we made and their fixes

| Problem | Fix |
|---|---|
| Bow limbs ended 0.02 studs short of the wheels they hold | Give both the same end point, and check joints from the angled view |
| Crank sat where the right hand holds the grip | Mark both hand positions first, and keep moving parts out of them |
| Thin pointed ends on trim read as spikes | Use a plain rectangle with a 0.006 bevel |
| Wheel spokes crossed at the middle and z-fought | Make each spoke its own piece, starting just outside the center |
| Rivets and labels started inside the surface below, almost level with its hidden face | Start them at least 0.004 away from that face |
| A plain slab for a receiver | Bevel 0.034 in 3 steps, plus one raised motif and three fins |

Repeat one or two small motifs on every weapon, so they look like a set. Ours are three brass fins and a brass sunburst.
