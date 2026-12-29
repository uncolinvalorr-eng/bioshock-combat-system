# Sculpting and baking

For organic shapes: creatures, faces, cloth folds, rock. Hard-surface props follow `modeling.md`.
Two models are made. The high poly holds the detail, and the low poly goes in the game wearing a
normal map baked from it.

## Parts in their own files

Read only the ones the task needs.

| File | Read it when |
|---|---|
| `sculpting/by-hand.md` | Sculpting with brushes in Blender, or laying out cloth folds |
| `sculpting/by-script.md` | Building the shape with a Python script, which is how Claude does it |
| `sculpting/low-poly-and-bake.md` | Making the game mesh from a sculpt, and baking its normal, color, roughness, or occlusion map |
| `sculpting/studio-preview.md` | Looking at the mesh and its maps in Studio without uploading them |

## Order

1. Block out the big shapes and check the outline from the front, the side, and three-quarter.
2. Add the forms that give character: brow, lids, lips, cheek hollows, jaw.
3. Add folds, then small texture (warts, pebbles, cracks, scars).
4. Make the low poly, unwrap it, and bake.
5. Check for holes and z-fighting, then look at it in Studio.

Render after every pass and fix the worst thing first. Fine detail never rescues a weak outline.

## What makes a creature read well

- Small, sunken eyes under a heavy lid that slopes down toward the nose look threatening. Large
  round eyes with a visible white ring look comical.
- Uneven teeth look natural. Choose the lengths by position: a random length can put one giant
  tooth in the middle.
- Hollow the cheeks and temples and run a bony ridge from brow to lip. A smooth ball with features
  stuck on looks like a toy.
- Push the lower jaw past the upper one and let a few long fangs sit to the side of the center.
- Set colors by region: dark back, paler throat, raw red mouth, one warm accent for the eyes.
- Leave some areas calm. Fade the skin texture out near the eyes and lips.
- Group folds where the form bends, with a valley under each peak, and smooth out any that repeat.

## Checks

- **Holes:** a carve can break through a thin wall. Look for background showing through the mouth
  and sockets, and check that every edge has exactly two faces before separate parts are trimmed.
- **Z-fighting:** compare every face with nearby faces of the other parts, and count pairs that
  face the same way and almost touch. Sink the touching faces; moving the whole part only moves
  the problem. Two faces back to back on a thin fin are fine.
- **Z-fighting numbers:** on that same model, faces within 0.004 units and nearly parallel (dot
  product over 0.97) count. Push each one 0.012 into the body and repeat until none are left.
- **Tunnels:** compare vertices - edges + faces with 2 on the closed sculpt. Each missing 2 is one
  tunnel. The test head still had 7 small ones that were never traced, so look for them next time.
- **Export in world space.** Apply each object's transform, or eyes placed as objects end up at
  the model's center.
