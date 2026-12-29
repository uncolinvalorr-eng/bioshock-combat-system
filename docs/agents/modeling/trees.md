# Trees, bushes, and other soft shapes

Part of `modeling.md`. Read that first for what applies to every part.

This is the simple stylized version. The same steps suit clouds, coral, and rounded rocks.

1. **Trunk:** start with an 8 to 10 sided cylinder. Extrude it up two or three times, scaling each ring
   smaller, so it is wide at the base and thin at the top.
2. **Bend it:** shift and tilt a middle ring or two. Add a very small random offset if it still looks
   too perfect; too much tears the shape apart.
3. **Branches:** duplicate a trunk ring, turn it to face the branch's direction, shrink it, then extrude.
   Extruding straight from the trunk's own ring gives a flattened, lopsided branch.
4. **More branches:** copy the first one, turn it around the trunk, and change its height, tilt, and
   size. Check from above that they spread evenly. One extra ring lets a branch bend.
5. **Leaves:** put a ball on each branch end (icosphere, 2 subdivisions), one clearly larger than the
   rest. Pull a few faces with proportional editing so none is a perfect ball.
6. **Merge them:** join the balls and add a Remesh modifier set to Voxel. A larger voxel size gives
   fewer faces: 0.2 on a ball of radius 1 gave 430. Start large, since a tiny size or a high octree depth can freeze Blender. Apply it,
   triangulate, and merge stray vertices by hand.
7. **Shading:** flat for a faceted look. For a soft look, shade smooth and mark a few edges sharp, or
   smooth by angle (about 50 degrees suited a 10-sided trunk).
8. Sink the branch ends well into the leaves, and delete end caps no one can see. Close any end that
   can be seen.

Judge the height against the leaves: a long bare trunk with a small top looks like a savanna tree.
