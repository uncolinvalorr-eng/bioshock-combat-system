# Drawing a map from above

Part of `maps.md`. Read that first for what applies to every part.

Three ways to get a layout onto paper before building boxes. From World of Level Design's "Top-Down Layouts" (labeled video), made for
Counter-Strike bomb maps. What the layout should contain is in `team-layout.md`.

## Pick a way to start

| You know | Start with (video) |
|---|---|
| Who goes where, but not what the rooms look like | **Lines first.** Draw spawns, main paths, links, and choke points as plain lines. Lay a second sheet over it and draw walls around the lines |
| Almost nothing, or you're stuck | **One room at a time.** Draw the room you can picture best, with how players enter and leave it. Let it suggest the next one, then join the rooms on a fresh sheet. The maker likes this one most |
| All of it, or you're redrawing a built map | **Everything at once.** Start in one corner and spread out |

Every way ends with the same two drawings:

1. **The walls**, with solid blocks filled in so the walkable ground stands out.
2. **The lines**, one page with only spawns, main paths, links, choke points (an X across the path), and goals (a circled letter). If this page looks tangled, the map will play that way.

## While drawing

- **Walk it in your head in first person** (video): where do I spawn, which way do I pick, what do I hide behind, where do I fall back to?
- **The attacking team's paths come first** (video). In team deathmatch both teams attack, so draw one team's half and turn the page 180
  degrees for the other (ours).
- **Write sizes on it** (ours): door widths, room lengths, and walking seconds at 16 studs a second. A drawing without sizes hides
  the longest view.
- **The drawing is a starting point** (video). When playing the boxes disagrees with it, the drawing loses.

## In this project

`tools/map/arena.luau` holds the layout as numbers seen from above, X across and Z from end to end, so a drawing on squared paper can be
copied straight in. One square for 4 studs puts our 148 x 224 map on 37 x 56 squares (ours). If the person sends a drawing, ask only
for what can't be read from it, usually the scale and which walls are full height.

## Check it worked

- From the line page alone, count for each team: 2 or 3 main paths, 1 link between neighbors, 1 choke point on each path.
- Someone else can trace the way from spawn to the middle with a finger, without asking.
- After building, `lune run tools/map/measure` gives walking times close to the ones written on the drawing.
