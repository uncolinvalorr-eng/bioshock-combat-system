# Faces and hair

Part of `characters.md`. Read that first for what applies to every part.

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
