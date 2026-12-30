# Naming the fights in a map

Part of `maps.md`. Read that first for what applies to every part.

Short names for kinds of fight, so a plan says exactly what a room must do. From World of Level Design's video on the six combat areas of Alan
Wake (labeled video; the names are its maker's, not the studio's). It gives no sizes: numbers here are ours and untested.

**Rule (video):** pick the names before building, use the same ones everywhere, and give each area one name.

## Team map

These five are ours. Write the name beside each room in the plan.

| Name | What happens | Needs | On our map |
|---|---|---|---|
| **Rest** | Reload, choose a way | No view in from the ground floor of the middle, 3 ways out | Spawn room |
| **Lane** | Two teams push at each other | 10 or more wide, cover every 12 to 20 studs, views of 25 to 60 | Arcade, pump rooms |
| **Arena** | Fights from many sides | 3 or more ways in, 2 heights, a landmark | Atrium |
| **Link** | Switch lanes, surprise someone | 8-wide doors, under 4 seconds to cross | Side rooms |
| **Perch** | Shoot from above | 2 ways up, open from 2 sides, one railing for cover | Balconies |

## Story level

| Name | What happens (video) | Build it with (ours) |
|---|---|---|
| **Run and Gun** | 1 or more enemies; fight or run past. Most fights are this | 2 to 4 enemies, a clear way past, 6 studs or wider |
| **Gateway Boss** | A strong enemy breaks through a closed way. Beat it to go on | 1 tough enemy, a door it smashes, 40 x 40 studs |
| **Assault** | Locked in with many enemies; win and a way opens | 6 to 10 enemies in 2 or 3 waves, 60 x 60, cover on every side |
| **Survive and Thrive** | A longer assault, usually on a timer, from every side. Rare and special | 60 to 90 seconds, 4 or more ways in for enemies, an ammo spot in the middle. 1 per 3 levels |
| **VIP** | Protect or follow a friendly character | It walks at 10 to 12 studs a second and waits when players are 30 away |
| **Vehicle** | Drive through enemies to the next place, as a break | We have no vehicles, so skip it |

**Warn before a big fight** (video): just before its stage defense, a character says the place is full of ammo. Put 2 or 3 ammo pickups in view 5 to
10 seconds before an Assault or a Survive and Thrive starts (ours).

Never put two of the same name in a row, except Run and Gun (ours). Enemy counts, spawn points, and health are in `enemies.md`.

## Check it worked

- Every room in the plan has exactly 1 name, and each number in its "Needs" cell is true in `tools/map/arena.luau`.
- After playing, someone describes what they did in the room. It matches the name.
