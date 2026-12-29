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
