# From boxes to finished walls

Part of `maps.md`. Read that first for what applies to every part.

How to replace a tested plain-box map with real pieces without changing how it plays. The order is from Batnobie X's "How to level design
part 3: From Blockout to environment design" (April 2025, Unreal, a small shop). Values are labeled video or ours; ours are untested here.

## Order of work

1. **Copy the box version and keep it** beside the new one. In the video it's the only record of where windows and doors were meant to go.
   Ours is safe in Git and in `tools/map/arena.luau`.
2. **Large ground first**, one floor piece at a time, then the outer walls, corners, windows, inner walls, doors, floor finish, ceiling, and
   roof edge. The video does them in that order.
3. **Swap one kind of piece everywhere** before starting the next, and play the map after each kind.
4. **Then block out the furniture with boxes too**, before looking for props. The video marks shelves and a desk this way.
5. **Lights and small props last.**

## Rules

- **Measure the kit before drawing the boxes.** The video's box walls were thicker than its kit's walls, so nothing lined up and the building
  grew. In ours, lane and room walls are 4 thick and the kit in `modeling/modular-kit.md` is 2: line each box wall with two kit walls, one
  on each face, and leave the box inside (ours).
- **Keep the tested openings.** A door or window mesh changes size to fit the opening, never the other way round. Ours are 8, 10, and 12 wide.
- **Stand a character beside every opening** before cutting or placing it (video). Ours is 5 tall and 2 wide.
- **A piece with a hole cut in it needs its collision checked.** In the video a cut wall kept a solid collision box, so nobody could pass.
  In Roblox set `CollisionFidelity` to `PreciseConvexDecomposition`, or turn the mesh's `CanCollide` off and keep the plain boxes as the
  collision (ours, and the safer choice for shots too).
- **Snap everything to the kit's grid.** The video uses 5 of Unreal's units, which are centimeters. Ours is 1 stud.
- **Mirror a piece for the other corner** where the kit has only one. Unreal allows a scale of -1; a Roblox `MeshPart` can't have a negative
  size, so export the mirrored one from Blender.
- **Turn props a few degrees** and leave some out of line. Rows that are perfectly straight look unlived in (video). Use 3 to 12 degrees (ours).
- **Put a light source where players look through a window or door.** In the video, sun through the one large window did more for the room
  than its spotlights.

## Check it worked

- `lune run tools/map/measure` prints the same walking times as before the swap, within 0.2 seconds (ours).
- `lune run tools/map/check` finds no flickering faces. New walls laid against old boxes are where they appear.
- Walk along every wall and through every door in first person without catching on anything.
