# Laying out a team map

Part of `maps.md`. Read that first for what applies to every part.

The steps for the routes of a map where two teams fight. The method is from "Complete In-Depth Guide to Designing Multiplayer Gameplay
Map Layouts", which uses Counter-Strike (labeled video). Measured values are our 6v6 map's, from `lune run tools/map/measure`. "Ours" is untested.

## The formula

Draw it as arrows before building anything.

1. **Spawns:** one for each team, across from each other.
2. **Main paths:** 2 or 3 straight arrows from a spawn to the goal. Avoid a fourth. Keep them simple; everything else hangs on them.
3. **The goal:** a place to take or hold. In team deathmatch it's the middle room of each lane (ours).
4. **Connect the main paths from the other side too**, so nothing is a dead end.
5. **One choke point on each main path** (`maps/choke-points.md`). Three paths mean three choke points.
6. **Connecting paths:** one between each pair of neighboring main paths, so a team can switch lanes without going back to spawn.
   **Put them before the choke point.** Too many links past it let players walk around the fight, and the choke point stops mattering.
7. **Extra links last**, only for more choice near a choke point. Not every path needs one.

## Rules

- **Time every choke point from both spawns** while the map is still boxes. In the video's example, both teams reached each one in 11 to 12
  seconds. Change the layout until they match.
- **Give each path its own fighting distance** (video): long, medium, or close. For us, long is 60 to 160 studs, medium 25 to 60, and close under
  25, measured along the longest clear view in that lane's middle (ours).
- **Study maps that lasted.** Count their main paths, choke points, and links, and time the run to each. Learn the numbers and the reasons,
  never copy the layout.

## Our 6v6 map against the formula

| Step | Ours | Fits? |
|---|---|---|
| Main paths | 3: arcade, atrium, pumps | Yes |
| Times to the middle | 9.1 to 9.7 seconds, the same for both teams | Yes, about 2 seconds shorter than the video's |
| Links before the choke point | The foyer opens to both side lanes | Yes |
| Links at the choke point | One door from the atrium to each side room | Yes. Don't add more |
| Dead ends | None: every open floor cell can be reached from both spawns (measured) | Yes |
| Distances | Atrium long, arcade medium, side rooms close | Planned, not played |

## Check it worked

- `lune run tools/map/measure` passes, with both teams' times within 1 second at every choke point (ours).
- From any main path, a player can change lanes before the choke point without turning back to spawn.
