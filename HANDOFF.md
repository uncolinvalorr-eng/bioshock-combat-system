# Handoff: a larger map for 6v6

Written 2026-12-29 for the next Claude session. `CLAUDE.md` holds the commands and rules, and this file holds what you
can't tell from the code. Delete it once its contents are out of date.

## The task

In the person's words: "make a larger map fit for 6v6 multiplayer". That is 12 players in two teams.

The game is a first-person shooter with powers, in the spirit of BioShock: an underwater art deco city, wet and rusting.
Players and enemies are classic-look Roblox avatars on the **R15** rig, in a realistic world. Don't copy the BioShock
games' art, sounds, icons, names, or text.

## Ask the person first

The map's shape depends on these. Ask them together, with a recommendation for each:

1. **Can players hurt each other, and is friendly fire off?** 6v6 implies yes and yes. It was asked before and never
   answered.
2. **Which mode?** Team deathmatch needs flow and spawns. Holding points or carrying something needs set places.
3. **Do the computer-controlled enemies stay** in 6v6?
4. **Does the current hall stay** as a test room, become part of the new map, or go?
5. **Any reference pictures** or a level they like the layout of?

## What the game does not have yet

| Missing | What there is now |
|---|---|
| Teams | None. No code mentions teams |
| Team spawns | One `SpawnLocation`, at the near end of the hall. `SpawnServerService` calls `LoadCharacterAsync` and adds 3 seconds of protection, which ends at the first shot |
| Friendly-fire rule | `Utilities/ShotCheck.checkHit` accepts **any** humanoid but the shooter, so guns, Shock, and Incinerate already hurt every player. Grenades, Shock's spread through water, and burns deal damage in their own code, so check those too |
| Rounds, score, a win | None |
| Other players' bullets | Only the shooter sees a bullet fly |
| Any test with two players | Everything so far was tested by one player in Studio |

A map alone won't make 6v6 playable. Say so early, and agree on what is part of this job.

## The current map

- One hall, about 24 studs wide and 70 long, floor top at y = 1, with a flooded pit across it at z = -40. It is far too
  small for 12 players.
- **It is built by script, not by hand.** `tools/map/hall.luau` lists every piece as data, `tools/map/build.luau` turns
  them into `places/main/src/Workspace/Map.rbxm`, and `tools/map/check.luau` fails on z-fighting. From the repo root:
  `lune run tools/map/build`, then `lune run tools/map/check`. The next build overwrites edits made to the `.rbxm`.
- `check.luau` reads the hall and has the hall's water written into it. Extend both to the new map.
- Systems find things in the map by tag. A new map needs them too:

| Tag | On | Does |
|---|---|---|
| `EnemySpawn` | Part, optional `Patrol` number | Keeps one enemy alive there. Enemies see 26 studs, so keep them farther than that from player spawns |
| `SmallFire` | Part, optional `Scale` and `Front` numbers | Draws a fire |
| `WaterVolume` | Part the size of the water | Filled with terrain water when the game starts. Shock spreads in it, and it puts out burns |
| `AmbienceZone` | Part with an `Ambience` text | Changes the background sound and echo |
| `Drip` | Part under a leak | Dripping water |
| `MenuFocus` | Part | Where the map loads first, behind the menu |
| `FullGraphicsOnly`, `FullGraphicsShadows` | Lights, particles | Off on the phone preset, or without shadows there |

- Everything must sit in `workspace.Map`. The server's line-of-sight check only counts `workspace.Map` and terrain as
  walls, so anything outside it can be shot through.

## Numbers that decide the layout

- Walking is 16 studs a second. Shock reaches 60 studs and Incinerate 40. `GunCatalog.luau` has each gun's range.
- `docs/agents/maps.md` has door, corridor, cover, and stair sizes. A corridor or room for a fight is at least 20 wide
  and 14 high. Points of interest sit 80 to 160 studs apart.
- Not tested, but a sensible start: three lanes with links between them, two ways out of each spawn room, no line of
  sight into a spawn, and the same walking time from both spawns to the middle.

## Read before building

`maps.md` and `maps/set-dressing.md`, `modeling/modular-kit.md`, `modeling/art-deco.md`, `modeling/z-fight-check.md`,
`lighting.md` with `lighting/indoors.md` and `lighting/low-quality.md`, and `materials.md`, all in `docs/agents/`.
Building the layout from plain boxes and walking it comes first. Decorate after the person likes the walk.

## Known problems

- **The room can be dark for the first several seconds after joining.** Lamps appear late at low graphics quality.
  `_LightingWarmupClientSetup.luau` raises `Ambient` until then. It was still dark in 1 of 5 test runs on 2026-12-29.
  A bigger map has more lamps, so expect it to get worse. This is next to fix.
- Lamps cost the most on phones. The hall's shadow lights are already limited there.
- Not tested: phone, gamepad, water putting out a burn, and an enemy walking into a floor fire.
- Oil that catches fire isn't built. There is one spec, from the template.

## How the person likes to work

- **Use the Studio MCP sparingly.** It uses up their usage fast. Prefer files, local checks, and drawing things offline
  in Blender. One contact sheet beats many screenshots.
- **Check every model and map for z-fighting.** They have asked for this more than once.
- Match their reference pictures closely, and compare side by side before showing the result. The wrench took four tries
  because its hold was guessed.
- Name your own mistakes and fix them.
- Videos: one at a time, never two at once. Delete the downloads afterwards. What you learn goes in `docs/agents/`, in
  small files with exact numbers.
- Already decided, so don't ask again: first person, R15 and not R6, plain R15 arms, and energy refilling at 4 a second
  for now.

## Rules that matter

- Merging to `main` publishes to staging. Ask before merging a game change, and have them close any Studio window with
  the staging place open, or the publish fails.
- Leave the person's own Studio windows, settings, and other Roblox experiences alone. Test in a build file you opened.
- Ask before uploading assets, using Creator Store models, or installing plugins.
- The repo is public. Never commit keys or personal details. The Roblox API key lives only in the GitHub secret
  `ROBLOX_API_KEY`.
