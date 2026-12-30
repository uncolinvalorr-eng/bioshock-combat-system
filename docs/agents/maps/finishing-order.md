# The order to finish a map in

Part of `maps.md`. Read that first for what applies to every part.

How to take a whole map from idea to a first release without getting stuck on one corner. From World of Level Design's "11 Day Level
Design" overview (labeled video). It shows a small Unreal multiplayer map; the last column is our version. Use the days as an order and a
rough share of the work, not a promise.

| Day | Video | Our 6v6 map |
|---|---|---|
| 1 | Idea, references, sketches, a top-down view, a question sheet | `planning.md`. References still to come |
| 2 | Plain boxes only: no textures, models, or lights. Played by the end of the day | Built. Not yet played by two teams |
| 3 | **One focal point, taken to 80 or 90% finished** | The monument and the basin around it |
| 4 to 6 | The other sections, one at a time, each brought up to the focal point's level | Atrium, arcade, pump rooms, spawn foyers |
| 7 | A sweep of the whole map: joins between sections, missing details | Same, plus `check` and `measure` |
| 8 | Outdoor light first, because it spills inside | Skip: no sky inside. Light from windows onto the sea comes first instead |
| 9 | Indoor light | Lamps, room by room (`lighting/indoors.md`) |
| 10 | Particles and sound, in one pass over the whole map | `vfx.md`, `sound.md` |
| 11 | Color and post-processing, screenshots, release a beta | Color effects, then staging |
| After | Leave it for a few days, read the feedback, then do one more pass | Same |

## Rules

- **Don't detail anything until the boxes play well** (video). Layout changes are cheap on day 2 and expensive on day 5.
- **Finish the focal point first because it sets the bar** (video). It answers "how detailed should this wall be?" for every other room, and its
  materials and pieces get reused there. Choose what players remember, or where they spend the most time.
- **Work in sections, then sweep** (video). Its maker used to do all geometry, then all textures, and changed to this.
- **Show the person the focal point before starting the next section** (ours). A change of style costs one room then, not six.
- **Detail one half only** (ours). Our map is one half and its turned copy, so each finished piece appears twice. Then make the halves tell
  apart with color, signs, and light, never with cover or openings.
- **Take one screenshot at the end of each working day** (video "Daily Screenshot Technique", same maker), finished or not. One folder per
  year, each file named year-month-day and what it shows, such as `2026-12-29 atrium boxes.jpg`. Use the same 3 camera spots every time, so days can be
  compared (ours), and keep the folder outside this public repo.
- **Check speed on a phone after day 3 and again after day 6** (ours). One finished room shows what the whole map will cost.
  Aim for 30 frames a second or more, standing where the most of it is in view.

## Check it worked

- Put a screenshot of each section beside one of the focal point, from eye height. Count the props and
  material types in view: each section has at least 80% of the focal point's count (ours).
- Walking times from `lune run tools/map/measure` are within 0.2 seconds of the box version's.
- The map can be played from start to finish at the end of every day.
