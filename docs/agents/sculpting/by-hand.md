# Sculpting by hand

Part of `sculpting.md`. Read that first for what applies to every part.

## Sculpting by hand in Blender

- Keep low and high poly in separate collections. Unwrap the low poly and give it materials first.
- Mark sharp edges (select one, Shift+G > Sharpness) and crease them (Shift+E), then shade smooth.
- Duplicate the collection for the high poly, apply any Mirror modifier, add Subdivision (up to level 6, less for small parts), apply it,
  and set the origin to the geometry.
- Sculpt with symmetry on. Smooth edges that came out too harsh, use Crease for folds (Ctrl flips
  it to raise a peak), and Clay Strips for light texture.
- A symmetric sculpt can share mirrored UVs, which saves texture space.

- Useful brush strengths: Smooth 0.7, Crease 0.25, Clay Strips 0.15 to 0.4. Zoom out often to
  judge the folds at the size a player sees.

### Laying out cloth folds

- On a sleeve, run diagonal folds in from both sides so they interlock in a zigzag. Avoid parallel
  rings.
- Pack folds closer toward the cuff and leave the shoulder calmer. Keep hem and cuff bands clean.
- On a jacket back, fan pull lines out from the collar and hang a soft U-shaped sag between the
  shoulder blades. On the front, run folds from the armpit and side toward the opening.
- Carry folds over the corners of a blocky limb, or each side looks like a separate picture.
