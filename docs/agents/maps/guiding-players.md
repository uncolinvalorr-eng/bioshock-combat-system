# Showing players where to go

Part of `maps.md`. Read that first for what applies to every part.

How a map leads players and changes the pace without signs or text. From World of Level Design's "13 level design tips" on Left 4 Dead's
The Sacrifice (labeled video). That is a co-op game against computer enemies, so each tip is refitted here for two teams. Numbers marked
ours are untested starting values. "Map" values are what `tools/map/build.luau` and `arena.luau` use today.

## Leading the eye

| Do this | How (video) | In our game (ours) |
|---|---|---|
| Face the exit at spawn | The player's first view is the way to go | Turn each `SpawnLocation` so its front (-Z) looks at the way out. Each spawn in `tools/map/arena.luau` has a `LookAt` point: the nearer gap beside the spawn screen |
| Put warm light on the way | Players drift toward warm light over cool light | See the lamp table below |
| Make the way out the brightest thing | In its dark rooms the open door is a pale shape against near black, and red flares glow on the ground along the route (seen in its frames) | Lamp 4 to 8 studs past the door, on the far side, so the opening glows. In a gray, blurred screenshot from the last doorway, the opening's average brightness is at least 1.5 times the wall beside it |
| Repeat one sign | The same safe house mark all through the level | One mark per lane, at every door into it: a 4 x 4 stud plate in ivory rgb(235, 230, 210), its middle 9 studs up, with a 3 stud mark on it. Arcade: star, rgb(200, 60, 90). Atrium: wave, rgb(40, 60, 110). Pumps: wheel, rgb(130, 95, 180). The shapes differ so the signs don't rely on color. Stay away from the team colors, orange rgb(226, 155, 64) and teal rgb(0, 143, 156) |
| Show places early or again later | See where you're going, and later where you were | One opening per lane, 8 wide and 6 tall, its bottom edge 4 studs up, facing the 20-stud monument. It is also a line of fire: `measure` must still print 0 views into a spawn and a longest view of 160 studs or less |
| Detail what matters | Movement and small detail at key spots, not everywhere | 2 or 3 moving things (a drip, a spark, a flickering lamp) within 20 studs of each landmark and choke point, 0 in the halls between |

### Keep the next exit in view

From World of Level Design's video on one mistake in Mirror's Edge (labeled video). It shows 4 chases where the way on was beside or behind the
runner. Each time the player ran on into a dead end and stopped.

- **On entering a room, the next exit is already on screen** (video). It needn't be in the middle.
- **As a number:** draw a line straight through the door, and one from the door to the next exit. Keep the angle at 40 degrees or less (ours). Our
  camera's 70 degree view shows 51 to each side on a 16:9 screen, and 43 on a 4:3 tablet (calculated).
- **Players take the easiest-looking way** (video). If stairs or an open floor lead ahead, that has to be a real way on.
- **When a room can't be changed,** put the lane sign on the wall straight ahead of the door, with an arrow (ours).

On our map (calculated from door middles, ignoring cover):

| Coming through | Next exit | Angle | Fits? |
|---|---|---|---|
| Spawn door into the foyer | Atrium, two doors | 17 and 31 | Yes |
| Spawn door into the foyer | Arcade, pumps | 51 and 56 | No, needs signs |
| Spawn side door into the first arcade room | Second arcade room | 29 | Yes |
| Spawn side door into the first pump room | Second pump room | 55 | No, needs a sign |
| Foyer into the second arcade room | Side room | 75 | No, needs a sign |
| Foyer into the second pump room | Side room | 57 | No, needs a sign |
| First to second room, both lanes | Side room | 19 | Yes |
| Arcade into the side room | Atrium, pumps | 35 and 29 | Yes |

### Keep players moving

From the same maker's "6 Level Design Tips" from Mirror's Edge (labeled video).

- **A button and what it does fit in one view** (video). Standing at the button, the thing that moves is within 40 degrees of straight ahead
  and 60 studs away or less, and starts moving within 0.5 seconds (ours). If it can't be, make a sound at the thing itself (ours).
- **Stairs and doors keep turning the same way** (video). After two left turns, the door at the top is on the left too.
- **An open door points the way** (video, which found it by trial and says to test it). Where a player can only go left or right after a
  door, they turn away from the side the door swung to: hinged so it opens to the right sends them left. Leave it 80 to 85 degrees open, not 90.
- **Never stop a runner** (video). Nothing on a main path needs holding a button, waiting, or squeezing through a gap. Gaps are 6 studs wide
  or more (ours).
- **Light the way on, darken the rest** (video). Same light everywhere gives no clue, and a dark hatch in a dark floor is invisible.

### More ways to point

From the same maker's video on how Alan Wake leads players through a dark forest (labeled video).

| Way | How (video) | In our game (ours) |
|---|---|---|
| The odd one out | A made thing in nature: a car, a cabin, a red box. It stands out because nothing near it is like it | Our map is all built, so the odd one is alive or wet: plants, coral, or falling water. 1 per room, near the exit to notice |
| Lines | Roads, fences, fallen trees, and rails run toward the goal | Pipes, floor strips, and cables run unbroken from door to door. A strip is 1 stud wide |
| Props that aim | Parked cars point the way | Fallen signs, carts, and benches: long side within 20 degrees of the way on |
| Frames | Trees and rocks leave one gap, with the goal in it | Two pillars or a broken wall 8 to 14 studs apart, with the landmark between them from the door |
| Small lights | Red and green button lights, flickering lamps, far-off searchlights | A Neon part 0.5 studs wide on anything players can use, seen from 60 studs. 1 flickering lamp per room at most |
| Sound | Effects and voices call from the right direction | A looping 3D sound at each landmark, such as a pump or a waterfall: `RollOffMinDistance` 10, `RollOffMaxDistance` 70 |

Use 2 of these together at each main door, not 1 and not all 6 (ours). In a team match, sound also hides footsteps, so keep these loops
quieter than a footstep at 20 studs.

### Lamps

`Color`, `Brightness`, and `Range` of the main `PointLight` in each lamp (`pointLight` in `tools/map/build.luau`).

| Where | Color | Brightness | Range | Source |
|---|---|---|---|---|
| Every lamp now | rgb(255, 244, 224) | 0.6, plus a second at 0.8 with range 10 | 30, atrium 34 | Map |
| Exits, doors, and lane middles | rgb(255, 214, 160) | 0.9 | 30 | Ours |
| Corners and side pockets | rgb(190, 215, 235) | 0.35 | 20 | Ours |

All 46 lamps are the same today, so light doesn't guide anyone yet. To change that, give `Arena.Lamp` a `Kind` field and look up these rows in
`buildLamp`. Change one lane, look at it in Studio, then do the rest.

## Giving a choice

- **Offer two ways that cost about the same** (video): through the building or along the alley, ending in the same place. Keep them within
  1 second of each other on foot (ours). A way that takes 2 or more seconds longer needs a reward: cover all along it, or an end at least 8 studs
  higher.
- **Hang small rooms off the main path** (video). It fills them with items and enemies. On a team map, give each one a second way out,
  or it's only a place to camp (ours).
- **A high spot must be reachable** (video: the infected climb pipes and vents to the roof). Give every balcony at least 2 ways up (ours).

## Changing the pace

- **Tight halls make fights intense** (video). Make a hall 8 to 12 wide and at most 40 long, with a room at least 24 wide at both ends (ours).
- **Water slows players down** (video), which makes crossing it a risk. That is Left 4 Dead's rule, not Roblox's. Our pools are 1.5 studs deep, and nobody has timed walking through one. Until then, count water as
  no slower, and keep a dry way at least 6 wide past every pool (the pump trench has one, map).
- **Dropping players into a place they can't leave** forces a fight (video). Don't use it on a team map: whoever drops in just dies (ours).

## Check it worked

- Spawn on each team and don't touch the mouse. The exit is on screen. Check the camera, not only the character: in first person they
  can start out facing different ways. **Not yet tested on the 6v6 map.**
- 3 people new to the map each walk from spawn to the monument in 14 seconds or less. A straight run takes 9.1 (measured).
- `lune run tools/map/measure` passes, and both ways of every choice are within 1 second.
