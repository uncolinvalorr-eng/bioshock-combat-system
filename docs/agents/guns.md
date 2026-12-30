# Guns

How to build guns: firing, recoil, effects, and checking shots on the server. Read it before making or changing
anything that shoots, including powers that hit along a line. The arms are in `first-person.md`, and damage, stun,
and knockback are in `combat.md`.

It comes from Ampro's FPS tutorial part 2 (January 2023), which covers instant shots, recoil, and basic server checks.
Its numbers are listed here, but some of its code is unsafe or outdated, so the design and code are our own, marked
"(ours)". The recoil and server code were run outside Roblox: recoil at 30 to 240 frames a second, and the shot checks
against honest and cheating shots with a stand-in for the raycast. Firing and
reloading together were run through 17 checks. On 2026-12-29 firing, recoil, `tryFire`, reloading, `checkHit`, and headshots
also worked in a Studio playtest against a moving dummy, without a second player or added network delay. Ammo pickups and bullets with travel time are
not covered yet. The reload animation is in `first-person.md`.

## Parts in their own files

Read only the ones the task needs.

| File | Read it when |
|---|---|
| `guns/recoil-and-aiming.md` | Changing recoil or aiming down sights |
| `guns/server-checks.md` | Writing the remote or the check for a shot |
| `guns/ammo-and-reloading.md` | Changing magazines, reserves, or reload timing |
| `guns/several-weapons.md` | Adding a weapon, or changing how weapons swap |
| `guns/seen-by-others.md` | Changing what other players see and hear: the held weapon, flash, bullets, and sound |
| `ui-design/touch-buttons.md` | Letting phone players fire, aim, and reload |

## How an instant shot works

The game draws an invisible line from the camera and hits the first thing on it. This is called **hitscan**. The
bullet the player sees is only decoration, drawn afterwards.

1. The client checks that the gun is ready, then plays the kick, the flash, and the sound at once.
2. It raycasts from the **camera**, so the shot lands where the middle of the screen points.
3. It flies a bullet from the **barrel** to that point.
4. It tells the server where the shot started, its direction, and which part it hit, if any.
5. The server checks the claim, applies the damage, and tells the other clients to draw the shot.

## Three server rules every gun needs

All tested in Studio by one player on one PC, 2026-12-29:

1. **Give a full gun on every `Player.CharacterAdded`, and send the new count.** Otherwise a player who uses all 200 bullets has none for the
   rest of the session. Tested: 33 loaded and 156 in reserve before dying, 40 and 160 after.
2. **When the server refuses a shot, send the real count back.** The player's screen already counted that shot down. Tested by setting the
   screen to 5 during a reload: it returned to the real 36.
3. **Destroy the shooter's `ForceField` on their first accepted shot**, so spawn protection can't be used to attack. Tested: the shield was
   there at 1 second and gone after firing. `enemies.md` covers giving the shield.

## The effects of one shot

| Effect | Tutorial's value |
|---|---|
| Trail | `Beam` between two attachments, on for 0.1 seconds, removed 0.5 later. **We fly a bullet instead** |
| Muzzle flash | `ParticleEmitter:Emit(3)` at the barrel |
| Light | `SpotLight` at the barrel, `Brightness` to 0 over 0.3 seconds |
| Bullet hole | Faces along the surface normal, removed after 1 second. Not drawn on characters |

- **Show a bullet that flies, not a line.** The person tried a 0.05-second line and said the guns fired "just lines". Ours is a `Neon`
  sphere mesh, 0.13 by 0.13 by 0.5 studs, rgb(255, 150, 60), with a 1.4-stud `Beam` fading out behind it, moved each frame in
  `RunService.PreRender` at **260 studs a second**. A real bullet's speed can't be seen. The hit is still instant, and the hole
  appears when the bullet lands. The crossbow's bolt flies at 170 and stays in a wall for 10 seconds, 0.35 studs deep.
  `_Bullets.luau` does both (tested in Studio, 2026-12-29).
- **Raise bullet holes 0.05 studs** off the wall along the normal, or they flicker against it (z-fighting). Offset each new
  one by another 0.005, so holes on top of each other don't flicker either (ours).
- **Keep holes for 10 seconds, 30 at most**, and remove the oldest first (ours). One second looks like the wall healed.
- **Muzzle flash:** settings and code are in `vfx.md`.
- **Keep the flash small and brief.** The video's flash and thick trail cover the target. Show the flash for 0.05
  seconds, and make the trail 0.05 to 0.1 studs wide (ours).
- Set `CanCollide`, `CanQuery`, `CanTouch`, and `CastShadow` off on every effect part, so shots don't hit them.
- **Show a hit marker and play a hit sound** only when the server confirms the hit (ours).

## Starting numbers (ours)

Agree on the final ones with the person.

| | Pistol | Machine gun | Shotgun |
|---|---|---|---|
| Seconds between shots | 0.25 | 0.1 | 0.9 |
| Hold to keep firing | No | Yes | No |
| Damage, body and head | 20, 40 | 10, 20 | 8 a pellet, 8 pellets, no head bonus |
| Recoil up, degrees | 1.5 | 0.6 | 4 |
| Recoil sideways, random each way | 0.3 | 0.4 | 0.5 |
| Spread, degrees | 0 | 0.5 growing to 2 over 6 shots | 4 |
| Range, studs | 300 | 500 | 60 |
| Magazine | 12 | 40 | 6 |
| Most bullets in reserve | 48 | 160 | 24 |
| Seconds until the magazine is in | 1.0 | 2.0 | 1.6 |
| Seconds for the whole reload | 1.6 | 3.1 | 2.5 |

The machine gun's reload times are the ones in the reload video. The rest follow the same proportions.

A shotgun blast is **one** shot for `tryFire` and one message, with a direction and a hit part for each pellet. Refuse a
message with more than 8 pellets. Check each one's direction with `readAim` and its hit with `checkHit`.

## Checking it

- Fire at 30 and at 240 frames a second. The recoil must match, and the view must return to where it started.
- Click as fast as possible with each gun, and hold the button while dying, reloading, and swapping weapons.
- Reload, and swap weapons just before and just after the magazine goes in. Do the same while dying.
- Fire, then reload and swap at once. It must not let the next shot come sooner.
- Shoot moving targets with network delay added in Studio, and shoot from behind cover.
- Shoot into, out of, and across water.
- Stand against a wall and shoot. Look for a trail or flash on the far side, and for flickering bullet holes.
- Watch from a second player's screen: flash, trail, sound, and hit reaction should all show.
