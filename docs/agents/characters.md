# Characters and clothing

How to model, texture, rig, and import characters and their clothes. Read it before making any of
them. General mesh rules are in `modeling.md`, and texture maps are in `materials.md`.

These notes come from video tutorials. Anything about how Roblox itself behaves is what their
creators reported, so test it in Studio before building many characters on it.

## Parts in their own files

Read only the ones the task needs.

| File | Read it when |
|---|---|
| `characters/clothing.md` | Modeling clothes, cloth simulation, or armor |
| `characters/faces-and-hair.md` | Making a face, eyes, or hair |
| `characters/texturing.md` | Rebuilding a mesh, painting it, or an anime look |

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
  or anime bodies, faces, or hands for them. The parts on those are for creatures, statues, and other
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
3. Export FBX with selected objects only and the options in `modeling/scripted.md`. If the size comes out
   wrong, one creator fixes it with a scale of 0.01 for clothes built on a rig exported from Roblox.
   Check the size against a character in Studio.
4. Look at it in the game's real lighting, not only in Blender.
