# Characters and clothing

How to model, texture, rig, and import characters and their clothes. Read it before making any of
them. General mesh rules are in `modeling.md`, and texture maps are in `materials.md`.

These notes come from video tutorials. Anything about how Roblox itself behaves is what their
creators reported, so test it in Studio before building many characters on it.

## Decide first

- **Style: decided.** People are Roblox avatars with the classic Roblox look, in a realistic world.
  See "Classic avatars in a realistic world" below.
- **Rig: decided, R15.** The person ruled out R6 because it doesn't give enough freedom for animation. R15
  bends at the elbows, knees, wrists, ankles, and waist. Build everything for R15. Notes about R6 below
  are only background from the tutorials.
- **Camera: decided, first person.** Players see their own arms up close and other people in full. Sleeves and gloves
  need a version for the first-person arms. See `first-person.md`.
- **Joints:** R15 players now use `AnimationConstraint` instead of `Motor6D`, and accessories use
  `AccessoryRigidConstraint` instead of `AccessoryWeld`. Code from older tutorials won't find the old ones.
- **How clothes attach.** Three ways: modeled into the character, rigid pieces welded to limbs (the
  usual way on R6), or layered clothing that stretches over any R15 body.
- **How close players get.** A playable character needs detail all over. A small distant unit needs
  its effort in the hair, face, and upper body.

## Classic avatars in a realistic world

The person chose this. The contrast is the style, so don't make people realistic or the world blocky.
The points after the first are our own advice, not tested yet.

- **People keep the classic look on an R15 rig:** simple blocky bodies and flat, drawn faces. Don't model realistic
  or anime bodies, faces, or hands for them. Those sections below are for creatures, statues, and other
  things that aren't people.
- **Clothing and armor go on top of the avatar** as classic shirts and pants, accessories, or rigid
  pieces welded to limbs. Keep their shapes chunky enough to suit a blocky body.
- **Split rigid armor at the joints.** An R15 arm is an upper arm, a lower arm, and a hand, so a sleeve plate
  needs a piece for each. Leave room at the elbow and knee, and check a full bend for clipping.
- **Light makes them belong.** The same lights, shadows, and fog must reach avatars and the world. Judge
  every scene with an avatar standing in it.
- **Keep them readable.** Plain bodies stand out against detailed walls, which helps in a fight. Don't
  cover them in fine detail that loses this.
- **Size the world to the avatar.** Build doors, stairs, railings, and furniture around an avatar's
  height and width, not real measurements.

## Roblox's rules

From Roblox's [character body](https://create.roblox.com/docs/avatar/character-bodies/specifications),
[layered accessory](https://create.roblox.com/docs/avatar/layered-accessories/specifications), and
[mesh](https://create.roblox.com/docs/art/modeling/specifications) pages. Check them before starting
a body, since they also set the triangle budget for each part.

- An R15 body is 15 separate, watertight meshes with fixed names, such as `UpperTorso_Geo`. Cap the
  limbs where they separate.
- At most 4 bones per vertex, and no weight on the root bone.
- Freeze all transforms, and export in an I, A, or T pose.
- Layered clothing has at most 4,000 triangles, is skinned to the R15 rig, and needs an inner and an
  outer cage named `<Name>_InnerCage` and `<Name>_OuterCage`. Start from Roblox's template cages, and
  never delete their vertices or change their UVs.

## Order of work

1. Collect references: front, side, and back, plus close-ups of folds. Line up front and side views
   in Blender, with the feet on the ground and the head at the same height in both.
2. Block out from cubes and low-sided cylinders. Model half and use a Mirror modifier.
3. Keep separate things separate: jacket, zip, laces, belt, hair. They are easier to model, texture,
   and weight. Join them by limb or material before export.
4. Put edge loops where the body bends: elbow, wrist, knee, and waist.
5. UV unwrap, texture, rig, weight, test poses, then export.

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

## Simple low-poly face

1. Trace half of the face on a mirrored plane in front view, cutting edges with the knife for the
   nose, jaw, and cheeks.
2. Switch to side view and pull the points forward or back to match. Go back and forth between the two.
3. Leave out what hair will cover.
4. Unwrap the front with **Project from View**, then line it up with the painted face. Faces that are
   one flat color, such as under the jaw, can all sit on a small patch of that color.

**Project from View** takes a flat picture from the camera, so face the surface straight on. Surfaces at
an angle stretch: project them separately, or use Unwrap. Lay out the UVs before painting, since
fitting them to a finished texture wastes space and leaves crooked seams. Spend the effort on the face
and hair, not on feet and undersides.

### Eyes that move

1. Cut the whites and irises out of the face texture so those areas are transparent, and keep the
   irises in an empty corner of the image.
2. Copy the eye faces twice. Put one copy just behind the face as the whites, and the other between
   them as the irises. Leave a gap, or they clip when they move.
3. Split the irises into left and right, and trim them small.
4. Give each iris its own bone, a child of the head bone, weighted fully to that iris.

This was made for Blender. In Roblox, the face needs a transparent `SurfaceAppearance`, and the
character needs those extra bones. Test it on one head first.

Start the texture with flat colors only, look at it on the model, then add detail in passes. If a
part looks blurry, enlarge its UVs and repaint it.

### Painted expressions

Paint every expression at the same size and position, evenly spaced in one image, and keep the mouth
and eyes separate so they can change on their own (blink while talking). Switch instantly between
them, with no blending. The tutorial does this with Blender material nodes and bones, which don't
export. In Roblox, a script has to swap the images, so preload them and test for flicker.

## Hair

Hair is the hardest part, so leave time for it or ask an artist for a main character.

1. Decide the chunks first: bangs, sides, top, back.
2. Block each strand with three to five sides. Set where it starts, where it ends, and which way it
   flows before adding any loops to smooth it.
3. Start with the bangs, and check front and side views together. Strands grow from the crown and
   curve out and down, going from thick to thin. Hair that lies flat on the head looks wrong.
4. Mirror while blocking out, then apply it and move some strands so it doesn't look copied.
5. Seam each strand along both side edges. Give the top surface most of the texture space, and shrink
   the hidden underside.
6. Test it with the outfit on, since long hair clips into shoulders and collars.
7. Make strands large at the top and back, and smaller toward the neck. Many tiny strands at the back
   look messy.
8. Fill the inside only where someone looking up from below could see it.

A Subdivision modifier helps with loose strands and fur. For hair whose strands join into one mesh,
work without it, because every vertex needs placing by hand. Keep a backup copy before applying the
mirror. Hair looks bad until it is nearly done, so judge the outline early and the surface late.

To judge the outline, make the hair solid black for a moment and look from the front, side, and back.
Gaps, lumps, and spikes that are too even show up at once.

A full anime hairstyle in the tutorial came to about 1,100 triangles before the final smoothing.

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

## Rigging and weights

- Weight is how much a bone moves a vertex, from 0 (blue) to 1 (red).
- **Turn on Auto Normalize** before painting, so weights add up to 1.
- Start with automatic weights, then fix them. The usual faults are hair or a collar following the
  arm, and zips or laces drifting off the clothes.
- Rigid things (helmet, head, hair base) get a weight of 1 on a single bone.
- Clothes need the same weights as the body or shoe under them, or they pull apart.
- Leave a slight bend in elbows and knees so IK knows which way to fold.
- Hair, tails, and capes that sway need their own bone, parented to the nearest body bone.
- Test by posing: arms up, deep crouch, and a full twist.
- **Painting numbers:** Weight 1 and Strength 1 for anything rigid, and Weight 0 to remove an influence. Weight 0.5
  at Strength 1 gives an even split. Strength 0.5 is only a softer brush, so it never reaches the weight in one pass.
- At a joint with three loops, use 1 and 0 on the outer loops and 0.5 each on the middle one (ours).
- Before export, by script: `bpy.ops.object.vertex_group_limit_total(limit=4)`, then
  `bpy.ops.object.vertex_group_normalize_all()`.

The tutorials use Blender's Rigify. Its control rig is for animating in Blender and doesn't match
Roblox's R6 or R15 skeleton. For a playable character, start from Roblox's own rig and bone names.

Animating is covered in `animation.md`.

## Export and import

1. Apply the modifiers and transforms, and check normals.
2. Split the character into the rig's limbs when using R6.
3. Export FBX with selected objects only and the options in `modeling.md`. If the size comes out
   wrong, one creator fixes it with a scale of 0.01 for clothes built on a rig exported from Roblox.
   Check the size against a character in Studio.
4. Look at it in the game's real lighting, not only in Blender.
