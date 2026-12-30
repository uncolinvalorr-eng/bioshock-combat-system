# Choke points

Part of `maps.md`. Read that first for what applies to every part.

A choke point is a narrow place both teams must pass, where they meet and fight. The principles are from a tutorial on Counter-Strike's
official maps, "6 Principles of Choke Point Level Design for Multiplayer Maps" (labeled video). Numbers for our map are measured with
`lune run tools/map/measure`, or ours, which are untested.

## The principles

1. **Narrow the way to one or two entrances** that are seen together: a doorway, hallway, tunnel, or alley.
2. **Put it before the thing worth holding**, so the attackers have to fight for it.
3. **Both teams reach it at almost the same time.** On the video's example map each team ran to the same tunnel in about 10 seconds. The team
   that defends may arrive a few seconds earlier, never later. Test this with plain boxes, by running it and reading a clock.
4. **At most two entrances in one choke point, and both in one view**, so one or two players can hold it. One entrance forces a head-on
   fight; two give the attackers a choice.
5. **Give each choke point its own fighting distance.** Pick one main distance for the map, then add one place each for the others.
6. **Expect it to move.** If one team rushes, they meet nearer the other spawn. Make the next room back a good place to fight as well.

## What changes for team deathmatch

Counter-Strike has one side attacking and one life a round. Ours has neither, so (ours):

- Principle 2 has no objective to guard. The middle of each lane takes its place.
- **Every choke point needs a way around**, no more than 5 seconds longer. Otherwise the team that gets there first locks the map.
- Grenades, Shock in water, and Incinerate's floor fire all block a doorway. Make the doors players fight over 8 or more wide.

## Our map

| Choke point | Width | Distance it suits | Way around |
|---|---|---|---|
| Atrium, under and beside the balconies | 10 on each side of the pool | Medium to long, up to 80 | Both side lanes, or the balconies |
| Side room doors | 10 | Close, 40 | Through the atrium |
| Doors between the atrium and the side rooms | 8 | Close | The next room's door |

Each team is 9.1 seconds of walking from the monument, 9.5 from the pump side room, and 9.7 from the arcade side room (measured), so
principle 3 holds.

## Check it worked

- `lune run tools/map/measure`: both teams' times to each choke point are within 1 second, since neither side defends (ours).
- Stand where a defender would. Every entrance of that choke point is in one view.
- In a real match, note where players die. If more than half die in one doorway, add a way around it or widen it (ours).
