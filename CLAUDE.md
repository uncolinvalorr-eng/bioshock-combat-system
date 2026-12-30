# CLAUDE.md

A Roblox game kept in Git and synced into Studio by Rojo. Each place in the experience is a folder
under `places/`, holding its Rojo project (`default.project.json`) and its code (`src/`). A new
game has one, `places/main`. pesde installs packages from `pesde.toml` into `roblox_packages/`
(`ReplicatedStorage.Packages`) and Jest from `test_packages/pesde.toml` into
`ServerScriptService.Tests.Packages`. The Module Loader runs every system: the two `Start` scripts
turn on its tag discovery and start it, the `LOAD_MODULE` tag on `Modules/Systems` marks what it
loads, and `ExampleSystem` shows the layout a system follows.

The `roblox-dev` plugin's skills hold this project's conventions: Luau style, comments,
architecture, Rojo, testing, performance, and UI. Load the matching skill before the first edit.

## Commands

Run everything from the repo root.

- `rokit install` after `rokit.toml` changes, and `pesde install` after either `pesde.toml` changes.
- `rojo serve places/main/default.project.json` syncs a place into Studio. Connect from the Rojo
  plugin in your own dev place for it.
- VS Code starts that server when the folder opens (`tools/serve.ps1`). Before starting work, check that
  port 34872 is listening, and run the script in the background when it isn't.
- Specs run in Studio against the dev place, once Rojo has synced the files.

A change is done when these all pass, for each place it touches (shown for `main`; use the place's
folder name instead):

```
rojo build places/main/default.project.json -o game.rbxl
rojo sourcemap places/main/default.project.json -o sourcemap.json --absolute
luau-lsp analyze --platform=roblox --sourcemap=sourcemap.json --definitions:@roblox=globalTypes.None.d.luau --ignore="**/roblox_packages/**" places/main/src
selene places tools
stylua --check places tools
```

Run each one as its own command, with nothing chained before or after it (no `; echo $?`). The
project's settings let these five run without asking only in exactly this form. The sourcemap
needs `--absolute`: Rojo writes paths relative to the place folder, and luau-lsp reads them
relative to the repo root.

`luau-lsp analyze` reads Roblox's types from `globalTypes.None.d.luau`. Download it once, and again
to pick up new engine APIs:
`curl -L -o globalTypes.None.d.luau https://luau-lsp.pages.dev/type-definitions/globalTypes.None.d.luau`

## Places

`places.json` maps each place folder to its place in each experience: the CI, staging, and
production universe ids, and each place's id in each of them. CI tests and publishes every place
listed there, so the three experiences need the same places. `null` means not set up yet, and the
jobs for that experience skip. Staging publishes only after the specs pass, so it also waits for
the CI experience. A place has a different id in each experience; ids are in the Creator
Dashboard URL, `.../experiences/<universe id>/places/<place id>/...`.

To add a place:

1. The person creates the place in each experience (Creator Dashboard, the experience's
   **Places** tab) and gives you its three place ids. Don't guess them.
2. Copy `places/main` to `places/<name>`, using a lowercase name with letters, digits, `_`, or
   `-`. Change the project's `name`, then remove the code and specs that belong only to `main`.
   Keep the `Start` scripts, the `Tests/Packages` project, and `Tests/Specs/jest.config.luau`.
   Keep or write at least one spec: CI fails a place whose `Tests/Specs` is missing or empty.
3. Add `"<name>": { "ci": <id>, "staging": <id>, "production": <id> }` under `places` in
   `places.json`.
4. Run the checks above for the new place. `lune run tools/ci/build` builds every place and fails
   when `places.json` and the folders disagree, or a set-up experience lacks a place's id.

Code two places share goes in a folder outside `places/` (for example `shared/`), mounted into
each place's project with a relative `$path` (`"../../shared/..."`). Add that folder to the
`selene` and `stylua --check` commands.

VS Code's luau-lsp types one place at a time, set by `luau-lsp.sourcemap.generatorCommand` in
`.vscode/settings.json`. Change its place folder to work on another place.

## CI

`.github/workflows` runs the checks above for every place and every place's specs (through Open
Cloud, in the CI experience) on each pull request. **Merging to `main` publishes every place to
the staging experience**, and publishing a GitHub release publishes them to production.
`tools/ci/README.md` covers the setup and what each failure means.

## Project specifics

- Rojo is pinned in `rokit.toml` (7.7.1) and in the `rojo` dev dependency in `pesde.toml` (7.7.0,
  the newest on pesde's registry). Change both together.
- Rojo 7.7.x can crash `rojo serve` when a folder is deleted or a folder module becomes a file
  module. Check that `rojo serve` is still running after those changes, and restart it if not.
- Write `IconTint` in a `.meta.json` with its type, `"IconTint": { "Color3": [1, 0, 0] }`. Every
  Rojo version accepts that form; 7.6.1 rejects the short one.
- The 6v6 map is data in `tools/map/`: `arena.luau` is the layout, `dressing.luau` the damage, signs, and leaks, and `city.luau` the view outside.
  Both halves come from the same lines. The person approved the routes, so scenery must not block players or bullets. After changing any, run
  `lune run tools/map/check`, which fails on faces that would flicker, `lune run tools/map/measure`, which fails when a spawn can be
  seen from outside or a place can't be reached, then `lune run tools/map/build`, which writes `places/main/src/Workspace/Map.rbxm`.
  Don't edit that file in Studio.
- Teams are in the project file, with the same colors as `TEAM_COLORS` in `tools/map/build.luau`. Anything that hurts a player checks
  `Utilities/isTeammate` first.
- Hurt people only with `Damage.deal` in `Utilities/Damage`, never `TakeDamage`. It credits the kill, stops damage between rounds,
  and shows the victim the hurt mark. A short player stun is `Stun.apply` in `Utilities/Stun`.
- `MatchSystem` runs the rounds. The goal, length, and break are in `_MatchSetup`; the state is in attributes on `ReplicatedStorage.Match` and on each team.
- The map marks things by tag: `EnemySpawn`, `WaterVolume` (filled with terrain water when the game starts), `AmbienceZone`, `Drip`,
  `LeakJet`, and `MenuFocus`. Remotes and sound groups are in the project file.
- `Workspace` sets `$ignoreUnknownInstances`, so Rojo syncs `src/Workspace` but leaves anything
  else in the place's Workspace alone. Things built in Studio stay out of Git until they're saved
  as files.
- Each place's `src/ServerScriptService/Tests/Packages/default.project.json` mounts
  `test_packages/roblox_packages` at `Tests.Packages`. Keep it in place.

## Guides

What this project has learned, in `docs/agents/`. Read the matching guide before the work in its row. Each
is a short front page. When it lists parts in their own files, open only the parts the task needs.
UI is built with Vide (`ReplicatedStorage.Packages.Vide`).

| Guide | Read it before |
|---|---|
| `ui-design.md` | Designing or changing any player-facing UI. Holds the game's style and the design process |
| `maps.md` | Building or decorating an area of the world |
| `modeling.md` | Making, fixing, or exporting a mesh |
| `sculpting.md` | Sculpting a creature or other organic shape, or baking a normal map |
| `characters.md` | Modeling, texturing, or rigging a character or its clothes |
| `animation.md` | Animating a character or importing an animation |
| `first-person.md` | Making a weapon or power, animating the player's own arms, moving the camera, or writing code that moves a character's joints |
| `combat.md` | Making or changing an attack, a power, a hit, or knockback |
| `enemies.md` | Making or changing an enemy, a guard, or a boss, or placing where players and enemies spawn |
| `guns.md` | Making or changing anything that shoots, recoil, or a server check on a shot |
| `materials.md` | Texturing a mesh, adding a material, or following a tutorial made for another engine. Also explains graphics terms |
| `lighting.md` | Changing lighting, the sky, or post-processing effects |
| `vfx.md` | Adding fire, smoke, fog, explosions, or any other particle effect |
| `water.md` | Adding water, puddles, a flooded area, or an underwater view |
| `sound.md` | Adding footsteps, ambience, reverb, or any other sound, or changing Roblox's default character sounds |

## Studio MCP usage

The Studio MCP server uses up the person's Claude usage quickly, so use it sparingly.

- Work on the files through Rojo and the local checks above by default.
- Call the MCP only when something has to be tested or read in a running Studio.
- Avoid screenshots, full-tree dumps and large script reads. Ask for the smallest result that answers the question.

## Agent skills

### Issue tracker

Issues and specs are tracked in this repo's GitHub Issues, through the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

The five default labels: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repo root, created when first needed. See `docs/agents/domain.md`.
