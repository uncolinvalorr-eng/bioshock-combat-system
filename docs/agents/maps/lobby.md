# A quick open-air lobby

Part of `maps.md`. Read that first for what applies to every part.

A simple hub built in one hour, from DeHapy's "How to Build PRO Roblox Maps!" (labeled video): a bright clicker game with a finished asset kit
already at hand. The building order is the one in `maps.md`. This page adds times, sizes, and what belongs near the spawn. "Ours" is untested.

## One hour

Times are read from the countdown clock on the video's screen, so they're right to about a minute.

| Minutes | Do |
|---|---|
| 0 to 1 | One ground part, 250 x 1 x 250, and the lighting before anything else |
| 1 to 3 | A round clearing with the spawn at its edge, and a flat cyan marker at each place to visit |
| 3 to 8 | Markers become low platforms in 2 colors: orange like the paths, purple for special places |
| 8 to 12 | Paths: a loop around the outside, then short links inward. The path to the main goal is straight and the widest (ours: at least 1.5 times the others) |
| 12 to 19 | Border: build one row of 5 pieces, copy it around |
| 19 to 22 | Large trees at the edge, then large rocks |
| 22 to 39 | **Small details: grass and small trees inside.** The longest step |
| 39 to 43 | One feature in a new color: a waterfall, with a pool and a ring of rocks where it lands |
| 43 to 46 | A second, taller border row behind the first |
| 46 to 60 | Leaderboards, then the shop, then portals, mostly copied from an older map |

The last step is short only because those models already existed. Plan far longer if they don't (ours).

## Handmade edges and paths

From Some Game Dev's "How To Make A Detailed Map In Roblox Studio" (labeled video), built from plain parts.

- **Make 3 to 5 different border pieces** (video), with different tops and heights, then turn and mix them. If the wall looks low, double its
  height (video). Walk the whole edge and look for gaps (video).
- **Paths wander and branch** (video). Bend at least every 30 studs, by 15 to 30 degrees (ours).
- **Rocks from cubes:** a few cubes with a rock material in one group, each turned a different way (video). 4 to 7 cubes, 3 versions (ours).
- **Trees:** trunk, then layers of large thin leaf parts, each layer smaller and turned. Doubling the leaves made them look full (video). Many
  copied trees should be one mesh instead (`maps.md`).
- **Smooth bends come from short pieces** each turned a little. The curve plugin on its screen is set to 7 degrees a piece for the path and 12 for the
  river.
- **A river has a sandy strip on both banks,** and a bridge where the path crosses it: 2 long beams with about 9 planks across, each with a gap and turned
  slightly differently (seen in the pictures).
- **A path that ends at a wall gets a dark opening** (video: a rock arch with black parts inside), so the world seems to go on.

**That last one works indoors too.** For our map: a doorway frame 8 wide and 9 high, the same as the real ones, with a black rgb(8, 10, 12) part 3
studs behind it and rubble or a locked gate in front. Players must never mistake it for a way out, so give it no lamp and no lane sign, and place it
only in rooms where they aren't being chased: the spawn room and foyer (ours). `measure` treats it as a wall.

## Near the spawn

| Thing | Distance from the spawn (ours) |
|---|---|
| What every player needs first: how to play, the match portal | 20 to 40 studs, in the first view |
| Leaderboards | 30 to 60 |
| Daily or free reward | 30 to 60 |
| Shop | 40 to 80, to one side of the main path |
| Late-game portals | Far side, 80 to 160 |

The video also puts a paid item right at the spawn so players always see it. Don't copy that here: nothing sold for Robux stands in the first
view or on the main path (ours).

## For this game

- Our menu does a lobby's job today. Build one only if the person asks for it.
- Its bright grass-and-trees style doesn't fit an undersea city. Keep the plan and the times: border becomes windows onto the sea, trees
  become coral and kelp in planters, the waterfall becomes a leak.

## Check it worked

- From the spawn, without moving, a new player can point to where matches start.
- Each place on the list is reached in 10 seconds or less, except late-game portals.
- No open floor bigger than 40 x 40 studs is a single color.
