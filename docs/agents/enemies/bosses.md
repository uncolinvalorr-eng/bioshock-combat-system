# Bosses

Part of `enemies.md`. Read that first for what applies to every part.

A boss with two phases, clear attacks, and a way to answer each one. From MrWonderHow's "How to Make a Boss Fight in Roblox Studio"
(September 2026), a third-person melee fight against a giant crab. Values marked video are read from its config script. The code and the values marked ours
are ours. The code passed 14 checks outside Roblox, and has not run in a Studio game.

## What makes the fight work

- **Every attack has one right answer.** Claw swipe: parry. Heavy slam: dodge. The player learns to read the wind-up.
- **Defending well feeds attacking.** A parry gives 25 energy and a dodge 35. At 100, the player can use a critical combo that also stuns the boss.
- **Damage lands when the claw does.** An event marker in the animation triggers it, not the start of the attack.
- **It roars once**, the first time it sees a player. The fight has a clear start.
- **The second phase changes how it looks and moves**, not only its numbers: a roar, a new skin color, new eye color, and a blue health bar.
- **It can't skip phase two.** A hit that would kill it in phase one leaves it at 1 health.
- **Damage numbers:** yellow for what the boss takes, red for what the player takes.

## Numbers

| Boss | Phase 1 (video) | Phase 2 (video) |
|---|---|---|
| Health | 1000 | Starts at 35% |
| Walk speed | 10 | 15 |
| Wait between attacks | 1.8 seconds | 0.9 (half) |
| Damage, normal and heavy | 8 and 18 | 12 and 27 (1.5 times) |
| Chance of a heavy attack | 30% | 40% |
| Animation speed | 1 | 1.2 |

| Other values | Video |
|---|---|
| Notices at, forgets at | 90, 150 studs |
| Stops to attack at | 22 studs, for a very large crab |
| Attack reach, normal and heavy | 30 and 34 studs |
| Attack width (`MinDot`) | 0.2 is 78 degrees to each side. -0.1 is 96 |
| Player's punch | 20 damage every 0.4 seconds, reach 12 |
| Parry window, dodge window | 0.6, 0.55 seconds from the key press |
| Block, dodge cooldown | 0.9, 1.1 seconds |
| Dodge | Speed 55 for 0.25 seconds, about 14 studs |
| Fade after dying | Waits 1.6 seconds, fades for 1.5 |

## Changes for our game (ours)

- **Set health from the player's damage.** Health = damage a second x share of time spent hitting x seconds wanted. For our machine gun, 100 a
  second x 0.5 x 90 seconds = 4,500. The video's 1,000 would last 10 seconds of steady fire.
- **Players with guns stay far away.** Give the boss one attack that reaches them, such as a thrown object or a charge, or they
  shoot it from a doorway for free.
- **Heavy wind-up 1.0 seconds, normal 0.8.** `combat/building.md` has the normal one, tested on a small enemy. At 0.6, nobody could dodge in time.
- **Holding a block, and what a parry looks like,** are in `combat/block-and-parry.md`.
- **Parry window 0.3 seconds.** With 0.6, pressing at almost any time in our 0.8 second wind-up would work.
- **Never two heavy attacks in a row.**
- **In first person, players can't see their feet.** Show a slam's danger area on the floor for the whole wind-up, and add a sound that
  starts with it.
- **The arena:** at least 60 x 60 studs with 3 or 4 pillars the boss can't break. The player must be able to break its line of sight.
- **Energy only if we have powers.** Otherwise, a parry could stun the boss for 1.5 seconds instead.

## Structure

- The server owns the boss's health, state, and hits. The client sends only "block" or "dodge", never a time or a result.
- States: `Sleep`, `Roar`, `Chase`, `Attack`, `Stunned`, `Awaken`, `Dead`. An attack in progress stops when the state changes: check it again
  before dealing damage.
- **Start phase two after the current attack ends**, not in the middle of it. The video stores `PendingAwaken` for this.
- Send health to clients as an attribute on the model. The health bar reads it.
- Load the second skin early, or it pops in late. The video keeps an almost invisible copy (`Transparency` 0.99) wearing it.
- Move flying rocks by script on each client, without collisions, so they never push a player. The video uses 14 in a ring of radius 10 and
  16 that fly up, for 2.5 seconds.

## Code

These functions decide everything that must be fair. `now` is `os.clock()` on the server:

```lua
export type Attack = {
	IsHeavy: boolean,
	Damage: number,
	Range: number,
	-- 1 is straight ahead, 0 is directly beside the boss.
	MinDot: number,
}
export type Boss = { Health: number, MaxHealth: number, Phase: number, IsAwakenPending: boolean }
export type Defense = { BlockedAt: number, DodgedAt: number }

const AWAKEN_AT = 0.35
const PARRY_WINDOW = 0.3
const DODGE_WINDOW = 0.4
const BLOCK_COOLDOWN = 0.9
const DODGE_COOLDOWN = 1.1

-- Returns the damage dealt. Phase one can't end in death.
local function hurtBoss(boss: Boss, amount: number): number
	const lowest = if boss.Phase == 1 then 1 else 0
	const dealt = math.max(0, math.min(amount, boss.Health - lowest))
	boss.Health -= dealt
	if boss.Phase == 1 and boss.Health <= boss.MaxHealth * AWAKEN_AT then
		boss.IsAwakenPending = true
	end
	return dealt
end

-- Call between attacks. Returns whether the second phase starts now.
local function tryAwaken(boss: Boss): boolean
	if not boss.IsAwakenPending then
		return false
	end
	boss.IsAwakenPending = false
	boss.Phase = 2
	return true
end

local function tryBlock(defense: Defense, now: number): boolean
	if now - defense.BlockedAt < BLOCK_COOLDOWN then
		return false
	end
	defense.BlockedAt = now
	return true
end

local function tryDodge(defense: Defense, now: number): boolean
	if now - defense.DodgedAt < DODGE_COOLDOWN then
		return false
	end
	defense.DodgedAt = now
	return true
end

-- A heavy attack can't be parried, and dodging avoids both kinds.
local function judge(defense: Defense, isHeavy: boolean, now: number): "Hit" | "Parried" | "Dodged"
	if now - defense.DodgedAt <= DODGE_WINDOW then
		return "Dodged"
	end
	if not isHeavy and now - defense.BlockedAt <= PARRY_WINDOW then
		return "Parried"
	end
	return "Hit"
end

local function isInReach(bossRoot: BasePart, target: Vector3, attack: Attack): boolean
	const flat = (target - bossRoot.Position) * Vector3.new(1, 0, 1)
	if flat.Magnitude > attack.Range then
		return false
	end
	return flat.Magnitude < 0.1 or bossRoot.CFrame.LookVector:Dot(flat.Unit) >= attack.MinDot
end

local function pickHeavy(chance: number, wasHeavy: boolean): boolean
	return not wasHeavy and math.random() < chance
end
```

- Start each player at `{ BlockedAt = -math.huge, DodgedAt = -math.huge }`.
- **Lag:** a player's press reaches the server late. For a dash we measured about 0.3 seconds, even in Studio (`combat/building.md`), so the numbers here are probably too small.
  Measure a block the same way. To start, wait 0.1 seconds plus `math.min(player:GetNetworkPing(), 0.2)` after the hit moment before calling `judge`, and
  widen both windows by 0.1 (ours, untested).
- Check for walls between the boss and the player too, with `canSee` from `enemies.md`. The video doesn't, so its slam hits through pillars.

## Check it worked

- Stand still through 10 attacks. Damage always lands on the frame the claw or fist does.
- How the dodge moves the player is in `combat/dash.md`. Test both together.
- Hold or mash block: at most one block every 0.9 seconds counts, and mashing must not parry every attack.
- Hit it with one huge shot in phase one. It stays at 1 health, finishes its attack, then changes phase.
- Kill it during a roar, a stun, and an attack. It must not deal damage after dying.
- Die during the fight. The boss goes back to its place and heals to full (ours).
- Time three full fights. Aim for 60 to 120 seconds (ours).
