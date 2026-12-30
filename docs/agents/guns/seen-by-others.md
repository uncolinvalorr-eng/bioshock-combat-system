# What other players see and hear

Part of `guns.md`. How a gun looks and sounds in someone else's hands. Read it before changing the held weapon, or adding an
attack that others should notice. All of it is ours, in `_OtherGuns.luau`, tested in Studio on 2026-12-30 with two simulated
players on a phone screen (800 x 360) with Phone graphics. Nobody has tried it with twelve players or on a real phone.

## How it is sent

- **The weapon in hand is an attribute**, `EquippedGun` on the `Player`, set by the server. Someone who joins late sees it too.
- **A shot is one message**, `GunShown`, to everyone but the shooter: who, weapon number, aim, and whether it hit. It is sent only for
  shots the server accepted. It is an `UnreliableRemoteEvent`, because a lost one only means one bullet isn't drawn.
- **Each client draws the bullets itself**, from its own raycast along the aim. Pellets get their own random spread.

## Holding the weapon

| Thing | Value |
|---|---|
| Size | Full size, the same model as in first person |
| Lifted out of the hand | 0.4 of the hand's thickness. Without it blocky hands hide the gun |
| One hand (wrench, revolver) | 0.4 right, 0.3 down, 1.15 in front of the shoulders, scaled by arm length / 1.5 |
| Both hands | In the middle, 0.1 down, as far out as the left hand reaches, at least 0.6 |
| Left hand on a long barrel | Never more than 0.9 in front of the right |

- The arms bend by code in `PreSimulation`, after the animations. **Line up joint to joint, not the middle of the limb:** the shoulder
  joint is on the inner side of the arm. Using the middle left the hand 0.7 studs off the grip. Now it is 0.03 or less, except on the
  shotgun, whose grip is further out than the 0.9 limit.
- **Clients don't know where others look up or down.** The gun points along the last shot for 1.5 seconds, then goes level.
- A power takes the left arm for 0.65 seconds through `GunClientService:ReleaseLeftArm`.
- A reload is the attribute `ReloadEndsAt` on the player: the server time it ends. The server clears it on a swap and a respawn.
  Others play the same poses as the player's own view (`_WeaponPose`), with the right hand as the zero point. The left hand joins in
  even on the one-handed revolver.
- Check a reload from the other client: the moving part travels (drum 0.31 studs, pump 0.22, magazine 1.87, bottle 1.97, dart 1.57),
  and is back within 0.001 of its place afterwards.

## Effects

| Thing | Value |
|---|---|
| Flash | The first-person one at 3 times the size |
| Light at the barrel | None. Many guns would make a room strobe, and lights are costly on a phone |
| Heard up to | Guns 220 studs, spray 80, wrench swing 50, wrench hit 80 |
| Kick | 0.15 studs back and 6 degrees up, gone in about 0.2 seconds |
| Wrench | From 75 degrees up to 40 down in 0.09 seconds, then level over 0.45 |

## Being hit

`_HudSetup.luau` listens to `Damage.onDealt` and sends the hurt mark, tilt, and thud, at most every 0.25 seconds. The mark sits on a ring
0.6 of the screen's height, 420 pixels at most. At a fixed 420 it was off a phone's screen for hits from the front and behind.

## Checking it

- Start a two-player test, and watch one player from the other's screen through all seven weapons. Compare each hand with its grip.
- Simulated players can swap names between tests. Find the other player in code instead of using `Player1`.
