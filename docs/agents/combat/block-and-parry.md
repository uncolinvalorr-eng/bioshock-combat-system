# Blocking and parrying

Part of `combat.md`. Read that first for what applies to every part.

Holding up a weapon to take less damage, and raising it at the right moment to stun the attacker. Boss phases are in `enemies/bosses.md`, and dodging is in `combat/dash.md`. From
No Cap: Studio's "How to make a Sword Combat Parry/Block System" (April 2024), a third-person classic sword. The video's system and its tests are simple, so the design,
numbers, and code here are ours. The code passed 18 checks outside Roblox, and has not run in Studio.

## What the video does

- One status for each character: nothing, attacking, blocking, or parried. An attack starts only from nothing, so nobody swings while blocking or stunned.
- Hold the right mouse button to block, let go to stop. The server sets the status.
- A blocked swing stops halfway, plays a clash sound and a "parried" animation on the **attacker**, who can't act until it ends. The blocker takes no damage.
- A clean hit deals 5 damage.

Keep the first three. The attacker's swing stopping dead is what makes a parry readable.

## What to change

| The video | Problem | Do this |
|---|---|---|
| Every blocked hit is a parry, however long the block is held | Holding the button beats everything | Only the first 0.3 seconds parry. After that it's a plain block |
| Blocking is free | No reason to stop | Each block costs guard points. At zero the guard breaks |
| Blocks from every side | A hit in the back is blocked | Only from the front |
| One "Block" message switches it on and off | A lost or doubled message leaves it the wrong way | Send `true` or `false` |
| The attack starts and lands at once | Nothing to react to | A wind-up of 0.8 seconds (`combat/building.md`) |
| The ray is 1 stud long, times 5 after a fix | Misses what's beside it | The hit box in `combat/building.md` |
| Unlocks when the animation's `Ended` fires | An animation that fails to load never unlocks the player | Times on the server's clock |
| Reads the enemy's status without checking it exists | One enemy without it stops the script. It happened in his test | Treat a missing one as not blocking |

## Numbers (ours, untested)

| Thing | Value |
|---|---|
| Parry window | 0.3 seconds from raising the weapon |
| Raised again within 0.5 seconds of lowering it | A block, never a parry. This stops mashing |
| Block: damage that gets through | 20% |
| Guard points | 100. A block costs twice the damage, so three enemy hits of 15 leave 10 and the fourth breaks it |
| Guard refill | 25 a second, starting 1 second after the last block or after lowering it |
| Guard broken | Can't block or attack for 1.5 seconds |
| Heavy attack | Can't be parried. Blocking it lets half through and breaks the guard |
| Front | 60 degrees to each side of where the player looks |
| Attacker's stun after a parry | 1.5 seconds. For a boss, only after 3 parries |
| Walk speed while blocking | 8, half of normal |
| Lag allowance | Judge each hit 0.1 seconds plus the ping late, as in `combat/building.md`, with a parry window of 0.4 on the server. **Probably too small**, see below |

## Code

On the server. `now` is `os.clock()`:

```lua
export type Guard = {
	IsRaised: boolean,
	CanParry: boolean,
	RaisedAt: number,
	LoweredAt: number,
	Points: number,
	-- When the points were last brought up to date.
	CountedAt: number,
	RefillAt: number,
	BrokenUntil: number,
}
export type Result = "Hit" | "Blocked" | "Parried" | "Broken"

const PARRY_WINDOW = 0.3
const PARRY_REST = 0.5
const MAX_POINTS = 100
const REFILL = 25
const REFILL_DELAY = 1
const BREAK_TIME = 1.5
const COST = 2
const BLOCKED_SHARE = 0.2
const HEAVY_SHARE = 0.5
-- The cosine of 60 degrees.
const FRONT = 0.5

local function newGuard(): Guard
	return {
		IsRaised = false,
		CanParry = false,
		RaisedAt = -math.huge,
		LoweredAt = -math.huge,
		Points = MAX_POINTS,
		CountedAt = 0,
		RefillAt = 0,
		BrokenUntil = 0,
	}
end

local function refill(guard: Guard, now: number)
	const since = math.max(guard.CountedAt, guard.RefillAt)
	if now > since and not guard.IsRaised then
		guard.Points = math.min(MAX_POINTS, guard.Points + (now - since) * REFILL)
	end
	guard.CountedAt = now
end

local function lower(guard: Guard, now: number)
	if guard.IsRaised then
		refill(guard, now)
		guard.IsRaised = false
		guard.LoweredAt = now
		guard.RefillAt = now + REFILL_DELAY
	end
end

local function raise(guard: Guard, now: number): boolean
	if guard.IsRaised or now < guard.BrokenUntil then
		return false
	end
	refill(guard, now)
	guard.IsRaised = true
	guard.CanParry = now - guard.LoweredAt >= PARRY_REST
	guard.RaisedAt = now
	return true
end

local function isFromFront(look: Vector3, from: Vector3, attacker: Vector3): boolean
	const flatLook = look * Vector3.new(1, 0, 1)
	const offset = (attacker - from) * Vector3.new(1, 0, 1)
	if flatLook.Magnitude < 0.01 or offset.Magnitude < 0.01 then
		return true
	end
	return flatLook.Unit:Dot(offset.Unit) >= FRONT
end

-- Returns what happened and the damage that gets through.
local function takeHit(
	guard: Guard,
	damage: number,
	isHeavy: boolean,
	isInFront: boolean,
	now: number
): (Result, number)
	if not guard.IsRaised or not isInFront then
		return "Hit", damage
	end
	if not isHeavy and guard.CanParry and now - guard.RaisedAt <= PARRY_WINDOW then
		return "Parried", 0
	end
	guard.Points = if isHeavy then 0 else guard.Points - damage * COST
	guard.RefillAt = now + REFILL_DELAY
	if guard.Points <= 0 then
		guard.Points = 0
		lower(guard, now)
		guard.BrokenUntil = now + BREAK_TIME
		return "Broken", damage * (if isHeavy then HEAVY_SHARE else BLOCKED_SHARE)
	end
	return "Blocked", damage * BLOCKED_SHARE
end
```

- **Messages:** the client sends `true` on press and `false` on release. Refuse anything that isn't a boolean, and ignore it while the player is dead, stunned, or in a swing.
- Call `lower` when the player dies, is stunned, or changes weapon.
- Get the look direction from the client with `readAim` in `combat/building.md`, sent again at least 10 times a second while blocking. The body's direction is close enough if you'd
  rather not send it: in first person the body turns with the camera.
- On `"Parried"`: end the attacker's swing, stun it, and give up its attack turn with `finishAttack` (`enemies/spacing.md`).
- **Bosses:** `judge` in `enemies/bosses.md` is the simpler version, with a tap instead of a hold. Use one of them in the whole game, not both.

## What the player sees and hears (ours)

- **Raise fast:** the weapon is up within 0.1 seconds. The parry window starts at the press, so a slow animation hides it.
- **Keep the middle clear.** Hold the weapon across the lower third, tilted. The enemy's arm has to stay visible.
- **A parry and a block must differ at once:** parry has a bright clash, a white spark burst, 0.14 seconds of hit stop, and the enemy thrown back. A block has a dull thud, a
  small push of the arms, and trauma 0.4 (`combat/hit-stop-and-shake.md`).
- Show guard points near the crosshair only while they're below 100.
- **A cue to learn from:** a glint on the enemy's weapon as the wind-up starts, not just before the hit. A cue 0.3 seconds before the hit comes too late: a 0.4 second
  reaction and the delay to the server add up to about 0.7. With the glint 0.9 seconds before the check and a window of 0.4, reactions from 0.2 to 0.6 seconds parry
  (calculated with the dash's delay).
- **Buttons:** F, or the right mouse button while a melee weapon is out. Aiming a gun uses the right button, so never let both be active. Controller: `ButtonL2`. Touch: a held button.

## Measure the delay first

A dash showed up on the server about 0.3 seconds after the key press, on top of the reaction (`combat/building.md`). A block is a message, not a movement, so its delay may
be different. Nobody has measured it. Before tuning the window:

1. Make a test press block at a fixed time after the wind-up starts: 0.2, 0.3, 0.4, and 0.6 seconds. Do 5 swings of each.
2. On the server, print `os.clock()` when the wind-up starts, when `raise` runs, and when `takeHit` runs.
3. Delay = the `raise` time minus the press time. Set the window so that presses from 0.2 to 0.6 seconds parry.

## Check it worked

- Hold block for 10 seconds and take 5 enemy hits of 15 without lowering it. The damage is 3 each time, and the fourth breaks the guard. The fifth hits in full.
- On the server's clock, raise 0.2 seconds before `takeHit`: parry. 0.5 before: block. After: hit.
- Mash block 5 times a second against 10 swings. At most 1 is parried.
- Turn your back while blocking. The hit lands in full.
- Lower the guard and wait 5 seconds. It's full again.
- Add 200 ms of delay in Studio's network settings. A parry on the glint still works at least 8 times in 10.
