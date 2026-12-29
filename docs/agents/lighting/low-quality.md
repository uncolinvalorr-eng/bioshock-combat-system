# When the lights go out

Part of `lighting.md`. Read that first for what applies to every part.

Read this when a room turns dark by itself, or before setting `Ambient` or turning off a shadow to fix it.

## What we saw

Roblox draws lamps in two ways: sharply, pixel by pixel, near the camera, and from a stored, coarser copy further away.
When graphics quality is low, nearly every lamp uses the stored copy. That copy took about 12 to 26 seconds to appear
after joining, longer when the PC was short of memory. Until then only `Ambient` and glowing parts (`Neon`, fire, UI) light the room.

This is our reading of Studio tests on one PC on 2026-12-29, not something Roblox documents. Evidence:

- Caught once as it happened: dark for about 10 seconds, then normal.
- Removing the map's lamps at low quality looked the same.
- It happened in about 3 of 16 fresh starts, and no light or `Lighting` property changed.

| Tried | Result |
|---|---|
| `PrioritizeLightingQuality` off | Worse: the sharp lamps were dropped sooner. Leave it on |
| Lights that change every frame turned off | It still happened. They aren't the cause |
| Lamp shadows turned off | No clear gain. The time went to the processor and the 4K screen, not to shadows. Keep the shadows |

## What we do

1. **Warm up.** On joining, set `Ambient` and `OutdoorAmbient` to rgb(205, 210, 215) on the client, hold for 22 seconds, then
   tween to the place's own values over 4 seconds. `_LightingWarmupClientSetup` in `GraphicsSystem` does this.
   **Count the 22 seconds in frames, with each frame worth at most 1/30 of a second.** Real seconds ran out too early: with a
   16-second `task.delay`, a stuttering PC faded to the normal `Ambient` and the room stayed almost black for about 10 more seconds.
2. **Keep the place's own `Ambient` readable.** Ours is 0.47, 0.5, 0.525. Players still see enemies if the lamps vanish.
3. **Change a flickering light about 12 times a second**, not every frame. It looks the same and does less work.

**Seen once with the new count:** the first picture was dim but readable, the lamps came within 4 seconds, and the bright `Ambient`
stayed until about 40 real seconds. A long blackout hasn't been seen with it yet. It also can't help one that happens later in a
game. Only step 2 covers that. Jumping the camera 45 studs after 41 seconds didn't cause one.

## Check it worked

1. Start a fresh session and take a screenshot in the first 3 seconds. Enemies at the far end must be visible.
2. Look again after 25 seconds. The mood should be the normal one, with no visible jump.
3. Delete the map's lights in a playtest. The room should be flat but readable.
