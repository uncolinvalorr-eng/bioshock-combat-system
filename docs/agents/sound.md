# Sound

How this game's sounds are made, timed, and heard at a distance. Read it before adding a footstep or any other sound to a
character, changing Roblox's default character sounds, or adding background ambience, echo, or reverb. Swing, hit, and gun sounds are timed in `combat.md` and `guns.md`.

Where the values come from, used as labels below:

| Label | Meaning |
|---|---|
| video | Read off the screen. Under Footsteps: DevMelon's "How to Make FOOTSTEP SOUNDS in Roblox Studio!" (June 2025). Under Ambience: Omogonix's "How I Make Ambiance Sounds For My Horror Games" (August 2024) |
| Roblox | Roblox's documentation, or its `RbxCharacterSounds` script and sound file as installed with Studio on 2026-12-29 |
| playtest | Our own test in Studio on 2026-12-29: one player, one PC, about 20 FPS, stand-in sounds. Nobody listened to it |
| calculated | Worked out from the values beside it |
| ours, untested | Our starting guess. Nobody has heard it in the game yet |

**Never use Roblox's built-in sounds.** The person asked on 2026-12-30 for every sound to come from Openverse and be uploaded to
their account. They judge the result in the game, so say which sounds changed. Skip uploads named after another game: the video's search showed several, and their uploader may not own them.

**Look for recordings on Openverse, CC0 only (the person's choice).** `art/sounds/README.md` has the search address and the source of
every file we kept. Ask before uploading a new batch, naming the files.

## Parts in their own files

Read only the ones the task needs.

| File | Read it when |
|---|---|
| `sound/footsteps.md` | Adding or changing steps for you, other players, or enemies |
| `sound/ambience.md` | Adding room noise, distant one-shots, or changing reverb per room |

## What Roblox already plays

`RbxCharacterSounds` runs on every client and puts nine sounds in the `HumanoidRootPart` of **every player's** character. All
of this is from its code:

| Thing | Value (Roblox) |
|---|---|
| Names | `Climbing`, `Died`, `FreeFalling`, `GettingUp`, `Jumping`, `Landing`, `Running`, `Splash`, `Swimming` |
| All of them | `Volume` 0.65, `RollOffMinDistance` 5, `RollOffMaxDistance` 150, `RollOffMode` Inverse |
| `Running` | One looped plastic recording at `PlaybackSpeed` 1.85, on while the speed and `MoveDirection` are both above 0.5 |
| `Landing` | Only above 75 studs a second, which is a 14.3 stud fall (calculated with `Gravity` 196.2) |

What that means here:

- **The step rate never changes.** The recording holds 4 steps in 2.48 seconds (measured from the file), so it always plays about 3 steps
  a second, walking or sprinting.
- **The floor never matters.** It plays the plastic recording on carpet, metal, and water.
- **Enemies are silent.** The script covers only `Players`, so an NPC has no step, jump, or landing sound until we add one.
- **With `SoundService.CharacterSoundsUseNewApi` on `Enabled`**, the nine are `AudioPlayer`s, which use `AssetId` in place of
  `SoundId`. Code that changes `Running.SoundId` breaks. Ours handles both kinds.

**Silence only `Running`, and keep the other eight (ours).** Set its `Volume` to 0 once. The script switches `Playing` on and off
but never sets that volume again. Do it on each client for every player's character, because each client makes its own copies.
Don't replace the whole script with your own `RbxCharacterSounds`: you'd have to rebuild jumping, falling, swimming, and dying.
