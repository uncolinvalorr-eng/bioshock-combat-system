# Coloring simple props

Part of `modeling.md`. Read that first for what applies to every part.

## Coloring with one palette image

For simple props, use one small image of color swatches in place of a texture per model.

- Give the mesh one material with the palette as its color. Select the faces of one part, unwrap
  them (Project from View is enough), shrink the result to almost a point, and place it in the middle
  of a swatch. Repeat for each part.
- Keep away from swatch edges, where neighboring colors bleed in.
- Swatches with a gradient give a cheap light-to-dark fade: leave the unwrap tall instead of tiny.
- Share the palette between all props. That keeps colors matching and saves memory. Make our own
  palette once the game's style is chosen.
- Join the parts into one mesh for this. Keep them separate only if Studio will color each one.
