# Color in a map

Part of `maps.md`. Read that first for what applies to every part.

Which colors go where, and how much of each. From World of Level Design's video on the colors of Mirror's Edge (labeled video). It describes
what that game looks like, not what its makers planned. "Map" values come from `tools/map/arena.luau`. "Ours" is untested.

S below is saturation: (largest of the three rgb numbers - smallest) / largest.

## Recipe

1. **Start with one quiet base color on everything** (video: off-white). Ours is dark gray-green marble, rgb(74, 78, 76), S 5% (map). Keep base
   walls, floors, and ceilings at S 10% or less.
2. **Pick a short list and stop.** The video counts 8 colors in the whole game, and reusing them is what ties it together. Our list is below.
3. **Give each room one main color** (video). The base stays; the room's color goes on the floor and one more large surface, S 15 to 35%.
   In its frames that is a **band**: floor, railings, and about the lower half of the wall in the room's color, the rest plain. In our
   17-stud rooms, paint the wall from the floor to 6 studs up, just above a 5-stud avatar, so players stand out against one flat color (ours).
4. **Choose warm or cool for the room, then add a little of its opposite:** 90/10, 80/20, or 70/30, never half and half (video). The usual pairs
   are blue and orange, red and green, yellow and violet.
5. **Keep one strong color for "look here"** and use it on nothing else. In the video it's red, on doors, ladders, pipes, and far-off landmarks.
   It works because it's rare: 2% of the screen or less (ours).
6. **Black is for a few indoor pipes and floors** (video). In ours, nothing goes darker than rgb(40, 42, 40), or dark corners hide players (ours).
   The one exception is behind a blocked fake doorway (`lobby.md`), where nobody can stand.

## Our list

| Job | Color | S | Source |
|---|---|---|---|
| Base | Marble rgb(74, 78, 76), plaster rgb(92, 98, 90) | 5 to 8% | Map |
| Trim | Brass rgb(140, 114, 74) | 47% | Map |
| Wood | rgb(88, 64, 44) | 50% | Map |
| Arcade floor, warm | rgb(98, 78, 66) | 33% | Map |
| Pump floor, cool | rgb(66, 80, 72) | 18% | Map |
| Brass team's end | rgb(150, 104, 52) | 65% | Map |
| Tide team's end | rgb(48, 104, 112) | 57% | Map |
| Lane signs | The 3 colors in `guiding-players.md` | | Ours |

**Orange and teal belong to the teams.** Those two are also the usual warm and cool pair, so a strongly colored orange lamp or teal wall in the middle would
look like a team's area. Outside the spawn rooms, keep both hues at S 50% or less, on props and walls (ours). Lamps are covered in
`guiding-players.md`.

| Room | Main | Opposite, about 20% |
|---|---|---|
| Arcade | Warm: arcade floor, wood | Cool light in the corners |
| Atrium | Cool: water, marble | Brass monument and railings |
| Pump rooms | Cool: pump floor, metal | Warm lamps at the doors |

## Light or paint

Either one can carry a color (video). A colored lamp tints characters too, and that can hide the team outline. So color surfaces first, and
keep lamp colors at S 40% or less (ours).

## Check it worked

- Shrink a screenshot of each room to 32 x 18 pixels. The main color fills 70 to 90% of what isn't base, and the opposite 10 to 30%.
- In that small picture, the "look here" color still stands out, and only where players should go.
- Show one screenshot of each lane to someone who has played twice. They name the lane without a second look.
- View the screenshots in gray too. Signs still differ from the wall, and marks from their plate, by at least 60 out of 255, for
  color-blind players (ours). Gray is 0.299 r + 0.587 g + 0.114 b. Our plate is 229, plaster 95, and the marks 60, 105, and 115.
