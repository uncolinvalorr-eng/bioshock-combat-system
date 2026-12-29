# Spreading out around the player

Part of `enemies.md`. Read that first for what applies to every part.

How several enemies share one player without crowding into one spot. It uses `enemies/moving.md`. No video we've watched so far covers this, so the
method is ours. The code is copied from the playable test, where it works (Studio, one player who stood still, 4 enemies, 2026-12-29).
Two players and a moving player are untested.

Each player has a ring of 6 spots, 60 degrees apart. An enemy claims the closest free spot with a clear way to it and walks there, not to the player.
Two may attack at once, and the rest wait farther out.

| Thing | Value |
|---|---|
| Attackers stand at | 6 studs: the 6.5 reach minus 0.5 |
| Others wait at | 10 studs |
| Attacking one player at once | 2 |
| Takes a turn only within | 13 studs, so a distant one doesn't hold it up |
| Rest before attacking again | 1.5 seconds, and only when another enemy is waiting |
| Must be this close to its spot to attack | 2.5 studs, or enemies that arrive together attack from one clump |
| Waiting without room | Steps 2 studs away from anyone closer than 4, the player included |

## The ring

`isWayOpen` is `isWayClear` from `enemies/moving.md`, with the player's character passed in:

```lua
-- Spreads the enemies chasing one player over spots around them, and lets only
-- some of them attack at once.
export type Ring = {
	Spots: { [number]: Model },
	Attackers: { [Model]: boolean },
	RestUntil: { [Model]: number },
}

const SPOTS = 6
const STEP = 2 * math.pi / SPOTS
const WAIT_DISTANCE = 10
const MAX_ATTACKERS = 2
-- Only nearby enemies take a turn, so a distant one can't hold it up.
const TURN_DISTANCE = 13
const REST_TIME = 1.5

local function newRing(): Ring
	return { Spots = {}, Attackers = {}, RestUntil = {} }
end

-- The shortest turn from one angle to another, from -pi to pi.
local function turnBetween(from: number, to: number): number
	return (to - from + math.pi) % (2 * math.pi) - math.pi
end

local function getSpotPosition(player: Vector3, angle: number, distance: number): Vector3
	return player + Vector3.new(math.cos(angle), 0, math.sin(angle)) * distance
end

--[[
	Keeps the enemy's spot while it is open. Otherwise it takes the nearest free
	one that is. With none open it keeps what it has, or takes the nearest free
	one. Returns nil when all are taken.
]]
local function claimSpot(
	ring: Ring,
	enemy: Model,
	angle: number,
	isOpen: (angle: number) -> boolean
): number?
	local owned: number? = nil
	for spot, owner in ring.Spots do
		if owner == enemy then
			owned = spot
		end
	end
	if owned and isOpen(owned * STEP) then
		return owned
	end
	const free: { number } = {}
	for spot = 1, SPOTS do
		if not ring.Spots[spot] then
			table.insert(free, spot)
		end
	end
	table.sort(free, function(a, b)
		return math.abs(turnBetween(angle, a * STEP)) < math.abs(turnBetween(angle, b * STEP))
	end)
	local best = owned or free[1]
	for _, spot in free do
		if isOpen(spot * STEP) then
			best = spot
			break
		end
	end
	if owned and best ~= owned then
		ring.Spots[owned] = nil
	end
	if best then
		ring.Spots[best] = enemy
	end
	return best
end

local function claimAttack(ring: Ring, enemy: Model): boolean
	if ring.Attackers[enemy] then
		return true
	end
	if os.clock() < (ring.RestUntil[enemy] or 0) then
		return false
	end
	local count = 0
	for _ in ring.Attackers do
		count += 1
	end
	if count >= MAX_ATTACKERS then
		return false
	end
	ring.Attackers[enemy] = true
	return true
end

local function isAttacker(ring: Ring, enemy: Model): boolean
	return ring.Attackers[enemy] == true
end

--[[
	Hands the turn to another enemy, if one is waiting for it.
]]
local function finishAttack(ring: Ring, enemy: Model)
	-- It may have died or lost the player during the attack.
	if not ring.Attackers[enemy] then
		return
	end
	for _, other in ring.Spots do
		if not ring.Attackers[other] then
			ring.Attackers[enemy] = nil
			ring.RestUntil[enemy] = os.clock() + REST_TIME
			return
		end
	end
end

--[[
	Call when the enemy dies, loses the player, or picks another one.
]]
local function leaveRing(ring: Ring, enemy: Model)
	ring.Attackers[enemy] = nil
	ring.RestUntil[enemy] = nil
	for spot = 1, SPOTS do
		if ring.Spots[spot] == enemy then
			ring.Spots[spot] = nil
		end
	end
end

--[[
	Where to walk now, going around the player and not through them. Returns nil
	when the enemy should stand still.
]]
local function getRingGoal(
	ring: Ring,
	enemy: Model,
	from: Vector3,
	player: Vector3,
	attackDistance: number,
	isWayOpen: (from: Vector3, goal: Vector3) -> boolean
): Vector3?
	const offset = (from - player) * Vector3.new(1, 0, 1)
	const angle = math.atan2(offset.Z, offset.X)
	const canAttack = isAttacker(ring, enemy)
		or (offset.Magnitude < TURN_DISTANCE and claimAttack(ring, enemy))
	const distance = if canAttack then attackDistance else WAIT_DISTANCE
	const spot = claimSpot(ring, enemy, angle, function(spotAngle: number): boolean
		return isWayOpen(player, getSpotPosition(player, spotAngle, distance))
	end)
	if not spot then
		-- Without a spot it would hold a turn that it can't use.
		ring.Attackers[enemy] = nil
		return nil
	end
	const turn = turnBetween(angle, spot * STEP)
	const goal = getSpotPosition(player, angle + math.clamp(turn, -STEP, STEP), distance)
	if isWayOpen(player, goal) then
		return goal
	end
	const spotPosition = getSpotPosition(player, spot * STEP, distance)
	if isWayOpen(player, spotPosition) then
		return spotPosition
	end
	-- No room to spread out, so it comes only as close as it needs to.
	if offset.Magnitude <= distance and isWayOpen(from, player) then
		return nil
	end
	return player
end
```

## In the enemy's loop

`Ring` and `Walker` are the modules holding this code and the code in `enemies/moving.md`. Call this on every tick while it has a target:

```lua
local function chaseAsync(player: Player, targetRoot: BasePart)
	const ring = rings[player] or Ring.newRing()
	rings[player] = ring
	const attackDistance = stats.AttackReach - REACH_MARGIN
	const goal = Ring.getRingGoal(
		ring,
		model,
		root.Position,
		targetRoot.Position,
		attackDistance,
		function(from: Vector3, to: Vector3): boolean
			return Walker.isWayClear(from, to, player.Character)
		end
	)
	const distance = ((targetRoot.Position - root.Position) * FLAT).Magnitude
	const isInPlace = not goal or ((goal - root.Position) * FLAT).Magnitude < SPOT_MARGIN
	if Ring.isAttacker(ring, model) and distance <= stats.AttackReach and isInPlace then
		humanoid:MoveTo(root.Position)
		attackAsync(model, humanoid, targetRoot, root, stats)
		Ring.finishAttack(ring, model)
	elseif goal then
		Walker.walkAsync(walker, goal, player.Character)
	elseif Ring.isAttacker(ring, model) then
		humanoid:MoveTo(root.Position)
	else
		humanoid:MoveTo(getRoomierPosition(root, targetRoot))
	end
end
```

A waiting enemy with no goal makes room for the others:

```lua
const CollectionService = game:GetService("CollectionService")

const ENEMY_TAG = "Enemy"
const ELBOW_ROOM = 4
const FLAT = Vector3.new(1, 0, 1)

-- One step away from whoever is too close, the player included, else no step.
local function getRoomierPosition(root: BasePart, playerRoot: BasePart): Vector3
	const others = { playerRoot }
	for _, enemy in CollectionService:GetTagged(ENEMY_TAG) do
		const enemyRoot = enemy:FindFirstChild("HumanoidRootPart")
		if enemyRoot and enemyRoot ~= root and enemyRoot:IsA("BasePart") then
			table.insert(others, enemyRoot)
		end
	end
	local nearest: Vector3? = nil
	local nearestDistance = ELBOW_ROOM
	for _, other in others do
		const offset = (root.Position - other.Position) * FLAT
		if offset.Magnitude > 0.1 and offset.Magnitude < nearestDistance then
			nearest, nearestDistance = offset, offset.Magnitude
		end
	end
	if nearest then
		const position = root.Position + nearest.Unit * 2
		if Walker.isWayClear(root.Position, position) then
			return position
		end
	end
	return root.Position
end
```

- Keep one ring for each player, and remove it on `PlayerRemoving`.
- Call `leaveRing` when the enemy dies, loses the player, or picks another one. Its spot and turn then go to someone else.

**In first person, a hit from behind feels unfair.** Play the enemy's wind-up sound from its body, so the player hears which side it's on (ours).

## Mistakes we made first

| Mistake | What happened | Now |
|---|---|---|
| Walked to the player when the way to a spot was blocked | Enemies pressed against the player, 1.1 to 1.6 studs away | It stops at its distance, 6 or 10 studs, once the way to the player is clear |
| Kept a spot after a wall covered it | Its goal was a place it couldn't stand | Takes the nearest free spot that is open |
| An enemy without a spot kept its attack turn | The turn was held by an enemy that couldn't use it | Gives the turn back |

## Measured

Four enemies around a player who stands still, 14 to 18 seconds for each place. Distances are between the root parts of the closest two enemies, after the
first 5 seconds:

| Where the player stands | Smallest gap | Samples under 3 studs | Swings that hit |
|---|---|---|---|
| Open floor (before the last two fixes) | 6.1 | 0 of 258 | 8 of 9 |
| Corner | 1.6 | 67 of 468 | 13 of 14 |
| Behind a crate | 2.3 | 45 of 462 | 13 of 14 |
| Behind a counter, 5.7 studs deep | 1.1 | 300 of 468 | 11 of 15 |
| Across the pool | 4.0 | 0 of 684 | 15 of 17 |
| In the pool | 2.1 | 8 of 480 | 13 of 16 |

- There were never more than 2 swinging at once.
- **8 enemies:** smallest gap 2.6, 20 of 2,688 samples under 3 studs, never more than 2 swinging. Two of them never got a turn in 16 seconds, because the ring has
  6 spots. Send 6 at most at one player.
- These runs had a 0.6 second wind-up. It's 0.8 now, so expect fewer swings in the same time.
- **Four bodies don't fit in a space 5.7 studs deep.** Code can't fix that. Leave 12 studs or more behind a counter where a group should fight (ours), or send fewer enemies.

## Check it worked

- Repeat the table with 4 enemies. On open floor, no two root parts come closer than 3 studs, and at most 2 swing.
- **Count hits from drops in `Humanoid.HealthChanged`**, not from the health at the end. A player with a very large `MaxHealth` gets 1% of it back every second.
- Walk in circles for 20 seconds. They follow without shaking or turning back and forth.
- Kill the 2 attackers. The 2 waiting ones step in within 1 second.
