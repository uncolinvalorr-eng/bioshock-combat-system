# Abilities and powers

Part of `combat.md`. Read that first for what applies to every part.

How to build a set of powers on one structure, so that a new power is one row of numbers and one function. From ArTheDev's "The Ability System Tutorial You Actually Need" (October 2026). We
keep its layout and replace its server side, which a cheater can take over. The shock power runs in Studio (one player, December 2026), and
[what we measured](#what-we-measured) is below. Fire runs too (`_IncinerateSetup.luau`). Push is not built.

## What the video builds

Pressing 1 or 2 looks up the ability's name in a list. One module function then finds the ability's module by name and calls its `Initialize`. The client's module plays the animation and tells
the server. The server finds its own module with the same name, checks the states, moves the hit box, and tells every client to play the effects.

Worth keeping:

- **One module for each ability on each side,** with the same name.
- **One list of who has which ability in which slot.** Input code only knows slots.
- **One table as the message,** so new fields don't change every function.
- **The hit box and the effect move by the same formula,** `direction * speed * dt`, so they stay together.
- **`WalkSpeed` 0 rather than `Anchored`** during the cast. An anchored caster can't be knocked back.
- **Load the animation before the first use.** In the video, the first cast plays it late.

Its values, read from the scripts: wind-up 2.5 seconds, then 4 seconds of flight at 75 studs a second, starting 10 studs in front. Knockback 125 along the shot plus 35 up. Cooldown 7 seconds from the
press. The caster is locked for 6 seconds. That suits a slow anime attack, and is far too slow for us.

## Its mistakes

| The video | Problem | Do this |
|---|---|---|
| The server acts for `info.plr`, a player named in the message | A cheater can cast as anybody else | Use the player that `OnServerEvent` gives, always its first argument |
| The client sends the module and function names | A cheater calls any function of any ability | The client sends an ability name, and the server looks it up in the catalog |
| Nobody checks that the player owns it | Everyone has every power | Check the server's own list |
| The client sends the start `CFrame` | Attacks from anywhere on the map | The client sends only the aim, and the server uses its own position |
| Cooldown is a state on the character | Dying resets it | Keep it with the player |
| `SetState` clears the state after a delay | An old timer ends a newer stun early | Store the time it ends, and compare with the clock |
| The client locks the player for 6 seconds before the server agrees | A refused cast still freezes them | Lock only for the wind-up |
| The effect reads its direction again 2.5 seconds later | The effect and the hit box can go different ways | The server sends one direction to everyone |
| No wall check | It hits through walls | Stop at the first wall |

## The flow (ours)

1. **Client, on the press:** check its own copy of energy and cooldown. Play the first-person wind-up and its sound at once.
2. **Client, when the wind-up ends:** send `CastAbility(name, aim)`, where `aim` is the camera's `LookVector` at that moment. The shot goes where the crosshair is now, not where it was at the press.
   If the player was stunned during the wind-up, send nothing. No energy is spent.
3. **Server:** check that the player is alive and not stunned, then `readAim` (`combat/building.md`), then `tryCast` below. When any fails, ignore the message.
4. **Server:** run the ability's function. It finds targets from the server's own position and applies damage and stun.
5. **Server:** send `AbilityCast(caster, name, from, to)` to every client. The caster's client already played its own arms, and plays only the bolt and the hit.

A cheater can skip the wind-up, but the cooldown and the energy still limit them. For a wind-up over 0.3 seconds, send one message at the press too, so that other players see it coming.

## Starting numbers (ours)

Shock and Fire are tested by one player in Studio. Push is not.

| | Shock | Fire | Push |
|---|---|---|---|
| Energy, out of 100 | 20 | 25 | 15 |
| Cooldown, seconds | 1 | 1.5 | 2 |
| Wind-up, seconds | 0.15 | 0.3 | 0.15 |
| Range, studs | 60 | 40 | 15 |
| Damage | 10, or 20 to anyone standing in water | 5 a second for 4 seconds, as 2.5 every 0.5 | 5 |
| Other effect | Stun for 2 seconds | Leaves a fire on the floor for 4 seconds. Lighting oil is not built | 60 studs a second, for 0.2 seconds |
| Look | `vfx/lightning.md` | `vfx/small-fire.md`, scale 0.8 on a body and 1 on the floor | `vfx/bursts.md` |

- Wait at least 0.4 seconds between any two abilities. That also keeps the lightning inside its flashing limit.
- **Energy refills slowly, at 4 a second**, so a Shock takes 5 seconds to earn. The person chose this for the test and
  the foundation. How energy comes back in the finished game is left for later, so don't ask about it again.
- How the hand moves for a power is in `first-person/plasmid-hands.md`.
- **More fire never burns faster.** A second hit moves the end of the burn to 4 seconds from now. Water puts it out.
- **Floor fire** lights any enemy within 3 studs across and 5 up. It only starts on a surface with `Normal.Y` over 0.7.
- **Drawing a burn:** the server adds the `SmallFire` tag to the root part, and each client draws it. The flames start
  inside the torso, so give the part a `Front` attribute of 1.5 (added to `ZOffset`), or the body hides them.
- **Switching powers** is X, D-pad up, or the POWER touch button. It is refused during a cast.
- **A shocked player is stunned for 0.8 seconds** (`PLAYER_STUN_TIME`), and not again until 2 seconds after it ends (`Utilities/Stun`). They
  can look, swap, and reload, but not walk, jump, dash, attack, or cast. The server refuses attacks sent anyway. A blue tint fades on
  their own screen, and sparks on their body show others the opening. Casters never stun themselves.
- **The wrench does double damage to a stunned player**: 70, or 100 to the head (`StunnedBonus` in `GunCatalog`). A hit still counts up to
  0.25 seconds late, by the attacker's ping. Measured with two simulated players, 2026-12-30: shock 100 to 90, wrench 90 to 20, and a
  second swing after the stun 35.
- A boss is stunned for a quarter of the time, and not again for 5 seconds.

## Code for the rules (server)

It has no Roblox calls, so a spec can test it.

```lua
export type Ability = {
	energy: number,
	cooldown: number,
	range: number,
}

export type CasterRecord = {
	energy: number,
	owned: { [string]: boolean },
	readyAt: { [string]: number },
	nextCastAt: number,
}

const MAX_ENERGY = 100
const CAST_GAP = 0.4
-- Messages can arrive a little closer together than they were sent.
const LAG_MARGIN = 0.05

const ABILITIES: { [string]: Ability } = {
	Shock = { energy = 20, cooldown = 1, range = 60 },
	Fire = { energy = 25, cooldown = 1.5, range = 40 },
	Push = { energy = 15, cooldown = 2, range = 15 },
}

local function newRecord(): CasterRecord
	return { energy = MAX_ENERGY, owned = {}, readyAt = {}, nextCastAt = 0 }
end

local function addEnergy(record: CasterRecord, amount: number)
	record.energy = math.clamp(record.energy + amount, 0, MAX_ENERGY)
end

-- Spends the energy and starts the cooldown. Returns nil, and changes nothing, when refused.
local function tryCast(record: CasterRecord, name: unknown, now: number): Ability?
	if typeof(name) ~= "string" or not record.owned[name] then
		return nil
	end
	const ability = ABILITIES[name]
	if not ability or record.energy < ability.energy then
		return nil
	end
	const readyAt = math.max(record.nextCastAt, record.readyAt[name] or 0)
	if now < readyAt - LAG_MARGIN then
		return nil
	end
	-- Counting from readyAt when it's later stops the margin from adding up.
	const castAt = math.max(now, readyAt)
	record.energy -= ability.energy
	record.readyAt[name] = castAt + ability.cooldown
	record.nextCastAt = castAt + CAST_GAP
	return ability
end
```

- Keep one record for each `Player`, and remove it on `PlayerRemoving`. A respawn keeps the cooldowns.
- Pass `os.clock()` as `now`.
- Keep a second table from ability name to its function. **To add a power:** one row in `ABILITIES`, one server function, one client function for its look.
- **For the HUD:** set the energy as an attribute on the `Player`, and each cooldown's end as a `workspace:GetServerTimeNow()` time. Clients read them, and the server never reads them back.
- **Stun:** store `stunnedUntil` for each character. A new stun sets it to `math.max(stunnedUntil, now + duration)`, so a short one never shortens a long one.

## Stun

- 2 seconds of stun cancels a swing in its wind-up, and no damage lands. The enemy acts again after 2.0 to 2.1 seconds (measured).
- **Set the enemy's `State` to `Stunned` inside the stun function itself.** Left to the enemy's own loop, it showed 0.7 to 0.9 seconds late, because the loop was still waiting on the attack. In the same function, end the
  wind-up and stop its walk with `MoveTo` to where it stands.
- To make it shake while stunned, use `first-person/joints-by-code.md`.

## Shock and water

- **A bolt that lands on water hits everyone standing in it within 20 studs, for 20 damage.** In the test build, the caster takes 10 if they stand in it too.
- The server's own raycast for the bolt needs `RaycastParams.IgnoreWater = false`, so it stops at the surface. Bullets keep `true`.
- **A direct hit on someone in water must also do 20,** not the dry 10, or the target takes less than the enemies next to it. Measured: 20 to the wet target, 20 to a wet enemy near it, and 10 to a dry target.

## On a phone

The SHOCK button is 60 px, with its center 200 px left of and 204 px up from the bottom-right corner. There it overlapped the weapon name, so the weapon name is hidden on touch screens.

## What we measured

| Test | Result |
|---|---|
| Hold the button with 100 energy | 5 casts, 1.0 second apart |
| Send 10 requests at once | 1 accepted |
| Send an unknown name, nil, a number, a table, or an aim that is NaN or zero | None accepted, no energy spent |
| Send a bad origin and a fake target | It counts as a cast, but only reaches the wall |
| Die during the wind-up | No cast is sent |
| Respawn | Energy stays as it was |
| Cast with a spawn `ForceField` | The `ForceField` is removed, so nobody attacks while protected |

## Three kinds of hit

| Kind | How the server finds targets |
|---|---|
| Instant, such as Shock | One `workspace:Raycast` from the eyes along the aim, for the ability's range. To be fair to laggy players, let the client name the target and use `checkHit` in `guns/server-checks.md` |
| Close, such as Push | `findTargets` in `combat/building.md`, with a box 8, 6, 15 (ours) |
| Flying, such as a fireball | Every `Heartbeat`, `workspace:Spherecast` from the last position to the next one. It stops at walls and skips nobody. It misses anything already touching its start, so begin with one `findTargets` box 3 studs deep |

For a flying one, send clients the start, direction, and speed once. Each client moves its own effect. Don't replicate a moving part. Stop after range divided by speed seconds: 40 studs at 60 a second is
0.67.

## Check it worked

- Press as fast as you can for 10 seconds with 100 energy. Shock fires 5 times, about 1 second apart. With a refill of 4 a second, the next one comes when energy is back to 20.
- Swap powers as fast as you can. Casts are at least 0.4 seconds apart, less the 0.05 margin.
- From the client, send a name that doesn't exist, a number, a power the player doesn't own, and another player as an extra argument. Nothing happens, and the server shows no errors.
- Die during a cooldown. It's still running after the respawn.
- Get stunned during a wind-up. No bolt, and the energy is unchanged.
- Turn quickly during a wind-up. The bolt goes to the crosshair at the end, not where it was at the press.
- Watch from a second player: the bolt goes from the caster's hand to the same target.
