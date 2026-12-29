# Clothing and armor

Part of `characters.md`. Read that first for what applies to every part.

## Clothing by hand

This is the default for game clothes, because it stays low poly.

- **Start from the body.** Duplicate the arm, leg, or torso faces, separate them, and scale them out
  a little. This makes sleeves, trousers, and cuffs that already fit.
- **Give openings thickness.** Extrude the rim of a sleeve, collar, or hem inward so it doesn't look
  like paper.
- **Model the big folds, paint the small ones.** For a fold, add a loop, scale the upper edge out and
  drop it slightly over the lower one, then mark the edge sharp. Folds gather where cloth is
  squeezed or pulled: armpit, elbow, knee, waist, and above the shoe.
- **Avoid perfect symmetry** in folds. Move one side up or down.
- **Delete what nobody sees**, such as faces under the clothes and inside the shoes.
- **Ropes, belts, and chains:** model one segment, then use an Array modifier and a Curve modifier.
  Texture that segment before copying it, so every copy shares the same texture. Merge by distance
  after applying.

Two quick folds, on a mesh with enough loops:

- **All the way around** (a sleeve bunching at the cuff): add a loop, scale it up, then scale the
  loop above it down and pull it toward the ground.
- **In one spot:** cut a curved line with the knife from corner to corner, pull it out, and push the
  edges above it in.

A few clear folds look better than many small ones.

## Clothing by simulation

Use Blender's cloth simulation to find realistic folds. The result is too dense for the game, so
retopologize it or bake it to a normal map. Roblox doesn't run Blender's simulation.

1. Apply the scale (`Ctrl+A`) first, or the simulation behaves wrongly.
2. Give the cloth an even grid of quads. Too few points can't fold, and uneven ones fold badly.
3. Add Collision to the body and Cloth to the garment. Turn on Self Collisions.
4. Hold parts in place with a vertex group set as the Pin Group (waistband, shoulders).
5. To sew panels, give both edges the same number of vertices, bridge them, and delete only the
   faces so loose edges remain. Turn on Sewing with a force limit near 30, since 0 means unlimited.
   Starting values: 20 quality steps, collision quality 8, and small collision distances.
6. Keep panels and sewing edges from passing through the body before starting.
7. Start animated bodies in a T-pose and hold it for about 20 frames so the cloth can settle.
   The settings by name:

| Setting | Property in a script | Value |
|---|---|---|
| Quality Steps | `cloth.settings.quality` | 20 |
| Collision Quality | `cloth.collision_settings.collision_quality` | 8 |
| Object Collisions distance | `cloth.collision_settings.distance_min` | 0.01 |
| Self Collisions distance | `cloth.collision_settings.self_distance_min` | 0.001 |
| Self Collisions on | `cloth.collision_settings.use_self_collision` | `True` |
| Sewing, and Max Sewing Force | `cloth.settings.use_sewing_springs`, `sewing_force_max` | `True`, 30 |
| Pin Group | `cloth.settings.vertex_group_mass` | The group's name |
| Grid to start with | `bpy.ops.mesh.primitive_grid_add` | About 35 cuts each way |

   `cloth` is `o.modifiers.new('Cloth', 'CLOTH')`, and the body gets `o.modifiers.new('Collision', 'COLLISION')`.
   These ran in Blender 5.3. In a script, step through the frames in order with `scene.frame_set(frame)`, because
   each frame needs the one before.
8. In the modifier stack, Hook goes above Cloth, and Solidify goes below. A Subdivision above Cloth
   gives the simulation more points to fold. Below Cloth, it only smooths the result.
9. Test with few points first, then add more. Raise quality and lower collision distances last,
   since each makes it slower.

Real clothes make good patterns: photograph them flat with a ruler in the shot, then trace the
panels.

## Armor and other detailed pieces

Build it twice: a detailed version for the look, and a simple one for the game.

1. **Block out** with few large quads until the outline is right from every side. Detail added early
   gets in the way of every later change.
2. **Detailed version:** cut panels into the same mesh by beveling loops, insetting, and extruding.
   Don't stick extra cubes on. Use a Subdivision modifier with creased edges (`Shift+E`).
3. **Round it off** so it doesn't look like a box around the limb, and let shoulder pieces stand
   away from the body.
4. **Simple version:** duplicate it and dissolve every loop that doesn't change the outline. Keep
   straps and anything that sticks out as real shapes. In the source tutorial, the detailed mesh had
   26,000 triangles or more and the game one under 10,000. Aim lower for anything seen in numbers.
5. **Unwrap only the simple one**, then bake the detail into its normal map.
6. Work mirrored for as long as possible. Apply the mirror last, then add the uneven parts, such as a
   broken horn or a different shoulder.

Shapes that make plates look designed, not like stripes:

- Bend each plate's lower edge into a shallow V or wave, and line the points up down the middle of
  the limb or chest. Straight horizontal bands look like a barrel.
- Overlap the plates like roof tiles, with each lower edge standing out over the next one.
- Let one large plate with a hooked or pointed end cross the small ones, as on the shoulder.
- Hang separate hip plates from the waist, with a gap in the middle so the legs can move.
- Leave some smooth areas, so the detailed ones stand out.

R6 limbs are short, so squeeze a hint of each area (upper arm, elbow, forearm, glove) into one block.
