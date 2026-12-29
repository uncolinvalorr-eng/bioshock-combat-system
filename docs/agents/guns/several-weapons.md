# Several weapons in one system

How the game's seven weapons share one gun system. Read it before adding a weapon or changing how weapons swap. The
design and numbers are ours, tested in Studio by one player on 2026-12-29.

## One table entry per weapon

`GunCatalog.luau` lists them in key order. Two fields choose the behavior, so a new weapon is mostly a new entry:

| Field | Values |
|---|---|
| `Attack` | `Bullet`, `Swing`, `Grenade`, `Spray` |
| `Handling` (the reload's look) | `Magazine`, `Bottle`, `Drum`, `Shells`, `Bow`, `Melee` |

| Key | Weapon | Attack | Damage measured on an enemy |
|---|---|---|---|
| 1 | Wrench | Swing | 35 |
| 2 | Revolver | Bullet | 34 |
| 3 | Machine gun | Bullet | 10 |
| 4 | Shotgun | Bullet, 8 pellets | 12 a pellet |
| 5 | Grenade launcher | Grenade | About 98 near the middle |
| 6 | Chemical thrower | Spray | 7 a tick |
| 7 | Crossbow | Bullet | 90 |

These are first guesses, not balanced numbers.

## Rules

1. **The server keeps ammo for each weapon and remembers which one is held.** A shot message doesn't name a weapon.
2. **Swapping cancels a reload**, and the first shot waits 0.25 seconds on the server. Each weapon keeps its own wait between
   shots, so swapping away and back can't skip it.
3. **A wrench uses the wait without the ammo** (`tryWait`).
4. **The server flies the grenade and picks who is hurt.** Clients draw the same arc from the start point and speed. The start
   must be within 5 studs of the head with no wall between.
5. **A blast needs a clear line** to each target. Damage falls to 25% at its edge, and each target is hurt once.
6. **`Sight` in the catalog** is the point on the weapon, in studs right and up from its origin, that moves to the middle of
   the screen when aiming. Set it to the top of the front sight.
7. **Preload every weapon model at the start** with `ContentProvider:PreloadAsync`, in a `task.spawn`. Without it the wrench was gray
   for a moment the first time it came out.

## Checking it

- Equip, fire, and reload every weapon, and read the ammo count after each.
- Aim with each one. The sight must sit on the middle of the screen.
- Swap during a reload, and right after a slow weapon's shot.

Not tested yet: a second player, a phone, and a gamepad. A cheater could still claim that every hit was a headshot.
