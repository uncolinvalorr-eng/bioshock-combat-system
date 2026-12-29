--!strict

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

return {
	newRing = newRing,
	isAttacker = isAttacker,
	finishAttack = finishAttack,
	leaveRing = leaveRing,
	getRingGoal = getRingGoal,
}
