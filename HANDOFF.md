# Handoff: a larger map for 6v6

Written 2026-12-29 for the next Claude session. `CLAUDE.md` holds the commands and rules, and this file holds what you
can't tell from the code. Delete it once its contents are out of date.

## The task

In the person's words: "make a larger map fit for 6v6 multiplayer". That is 12 players in two teams.

The game is a first-person shooter with powers, in the spirit of BioShock: an underwater art deco city, wet and rusting.
Players and enemies are classic-look Roblox avatars on the **R15** rig, in a realistic world. Don't copy the BioShock
games' art, sounds, icons, names, or text.

## Decided on 2026-12-29

Team deathmatch, players only. This job is the map, teams, team spawns, and friendly fire off. Score and rounds are a later job. The old
hall is gone from the game and stays in Git history.

**The person walked the map and likes the routes and feel. Don't move walls, doors, or cover.** They then gave the setting: a ruined
undersea city, some areas glass tunnels showing the wider city, leaks throughout. A power struggle between the founder and a smuggler led
to a New Year's Eve uprising in 1958. Fighters broke out of a sunken department store and bombed a masquerade ball at a restaurant.
Reference pictures may still come.

## Where it stands

- **First decoration pass is built, and has not been seen in Studio.** It was only rendered in Blender. Tunnels: the two rooms beside the atrium.
  Foyers: the bombed party. Arcade: the department store. Look first at how clear the glass is, how far the city shows through the fog,
  the spray of the leaks, the soot stains, and the frame rate with about 1,700 more parts.
- Still plain: walls, floors, pillars, and the monument. Nothing is a mesh yet.
- 148 x 224 studs inside. Three lanes: arcade, flooded atrium with two balconies, and flooded pump rooms. The map is the same turned half a
  circle, so each team has the arcade on its right and the pumps on its left.
- `tools/map/arena.luau` is the data, with `build`, `check`, and `measure` beside it. Walking to the middle takes about 9 seconds from
  each spawn, no spawn can be seen from outside, and the longest view is 158 studs.
- **Teams** Brass and Tide are in the project file. `TeamSystem` puts each new player on the smaller team and draws an outline
  around teammates. Roblox picks the spawn from the `TeamColor` on each `SpawnLocation`.
- **Friendly fire** is off through `Utilities/isTeammate`, in `ShotCheck.checkHit`, grenades, Shock's spread through water, and
  Incinerate's floor fire. The floor fire now lights opposing players too. Shock still hurts its own caster in water, as before.

## Still missing

| Missing | What there is now |
|---|---|
| Rounds, score, a win | None |
| The hurt mark for hits by players | Only computer enemies fire `PlayerHurt`, so a player isn't shown where a shot came from |
| Other players' bullets | Only the shooter sees a bullet fly |
| A test with two real players | Three clients didn't open on this PC (8 GB of memory). The outline and friendly fire need one |
| 12 players in a server | Set the place's server size in the Creator Dashboard |

## The map's tags

| Tag | On | Does |
|---|---|---|
| `EnemySpawn` | Part, optional `Patrol` number | Keeps one enemy alive there. The 6v6 map has none |
| `SmallFire` | Part, optional `Scale` and `Front` numbers | Draws a fire |
| `WaterVolume` | Part the size of the water | Filled with terrain water when the game starts. Shock spreads in it, and it puts out burns |
| `AmbienceZone` | Part with an `Ambience` text | Changes the background sound and echo |
| `Drip` | Part under a leak | Dripping water |
| `LeakJet` | Part facing the way the water goes | Water that sprays without stopping |
| `MenuFocus` | Part | Where the map loads first, behind the menu |
| `FullGraphicsOnly`, `FullGraphicsShadows` | Lights, particles | Off on the phone preset, or without shadows there |

- Everything must sit in `workspace.Map`. The server's line-of-sight check only counts `workspace.Map` and terrain as
  walls, so anything outside it can be shot through.

## Read before building

`maps.md` and `maps/set-dressing.md`, `modeling/modular-kit.md`, `modeling/art-deco.md`, `modeling/z-fight-check.md`,
`lighting.md` with `lighting/indoors.md` and `lighting/low-quality.md`, and `materials.md`, all in `docs/agents/`.
Building the layout from plain boxes and walking it comes first. Decorate after the person likes the walk.

## Known problems

- **The room can be dark for the first several seconds after joining.** Lamps appear late at low graphics quality.
  `_LightingWarmupClientSetup.luau` raises `Ambient` until then. It was still dark in 1 of 5 test runs on 2026-12-29.
  A bigger map has more lamps, so expect it to get worse. This is next to fix.
- Lamps cost the most on phones. The new map has 46 with no shadows, and hasn't been tried on a phone.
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
