# Blocking out a map

Part of `maps.md`. Read that first for what applies to every part.

How to build and judge the plain-box version of a map, before any decoration. Values are labeled: video (with its name), measured (our
tools, on `tools/map/arena.luau`), or ours, which are untested starting values.

## Order of work

From TimDoesLevelDesign's "Blockout" lesson (August 2024, Unreal, a side-scrolling game). The steps carry over; the sizes don't.

1. **Write each area's plan first:** its name, how long a player spends there, the goal, the main kind of play, and at most 2 or 3 key
   features. The lesson's areas were 1 to 5 minutes each. Ours, for one 6v6 room: which weapon range it suits, its cover, and its exits (ours).
2. **Lay the whole map out flat at full length**, with a sign at each area. Walk it and time it before adding any height. Only fix the
   size if it's far off.
3. **Fill an area with rough boxes quickly**, even at random. An empty floor gives no ideas; boxes do.
4. **Reuse setups that already worked** in a test room instead of rebuilding them.
5. **Play it after every few changes**, with the health and weapons a real player has there.
6. **Expect to throw layouts away.** Don't decorate until the layout has survived play.

## What belongs in it

From World of Level Design's "Blocktober" guide (labeled video) unless marked.

| In | Out until the layout is settled |
|---|---|
| Boxes, balls, cylinders, wedges, planes (video) | Meshes, textures, decals, small props (video) |
| Size, proportion, and how the big shapes look together (video) | Finished lighting. One plain light is enough (video) |
| Spawns, goals, and scripts, as soon as they can be played (video) | Particles, sound, color effects (ours) |

- **Work on the whole map at once** (video). No room gets a third pass until every room has had one (ours).
- **Size limits for one map** (ours): 400 box pieces or fewer (ours has 375, measured), and nothing smaller than 1 stud on its two longest
  sides. If a piece is smaller, it's decoration.
- **Set an end.** The video gives a month for one large map with scripts, 2 weeks for a medium one, 1 week for a small one, or a day each for
  practice. When the time is up, play it, then keep it or throw it out.
- **For practice, block out something that exists** (video): a photo, a concept picture, a movie scene, or a place in a favorite game. Don't
  release a copied game map (ours).

## Keeping it easy to change

- **Group pieces by area**, so one area can be hidden, moved, or stretched without touching the rest. In this project that is one section
  of `arena.luau` for each room.
- **Use a two-tone checker on boxes**, so size and distance can be read by eye. The lesson uses one color pair for each kind of surface, and
  a loud one, such as pink, for things to look at again. Ours colors each lane's floor instead, and has no
  checker yet. If one is added, use 4-stud squares, so an avatar is just over one square tall (ours).
- **Don't use `CFrame.lookAt` in `tools/map` scripts.** Lune's version mirrors the direction (measured December 2026); Studio's is fine. Use
  `CFrame.new(from) * CFrame.Angles(0, math.atan2(-d.X, -d.Z), 0)` with `d = to - from`, then print `LookVector` from the built file.
- **Leave notes in the map**, such as "path blocked", where something is only pretending to work.

## Check it worked

- `lune run tools/map/measure` gives the walking times. Step 2 is done when they match the plan.
- `lune run tools/map/check` prints 0 flickering pairs and the piece count.
- Someone who hasn't seen the map can say which room they're in from a screenshot.
