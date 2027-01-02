--!strict

export type Layout = {
	Entry: Vector3,
	BossPosition: Vector3,
	Packs: { Vector3 },
	Rocks: { Vector3 },
}

const EDGE = 22
const ENTRY_INSET = 20
const BOSS_MIN_DISTANCE = 120
const PACKS = 15
const PACK_SPACING = 34
const PACK_MIN_DISTANCE = 55
const ROCKS = 26
const ROCK_SPACING = 20
const ROCK_ENTRY_DISTANCE = 30
const ROCK_BOSS_DISTANCE = 32
const MAX_TRIES = 400

type Rule = (point: Vector3) -> boolean

local function isFarFromAll(point: Vector3, others: { Vector3 }, distance: number): boolean
	for _, other in others do
		if (other - point).Magnitude < distance then
			return false
		end
	end
	return true
end

local function pickPoint(random: Random, half: number): Vector3
	return Vector3.new(random:NextNumber(-half, half), 0, random:NextNumber(-half, half))
end

-- Gives up after enough tries, so a crowded area gets fewer points instead of
-- looping forever.
local function scatter(
	random: Random,
	half: number,
	count: number,
	spacing: number,
	isAllowed: Rule
): { Vector3 }
	const points: { Vector3 } = {}
	for _ = 1, MAX_TRIES do
		if #points >= count then
			break
		end
		const point = pickPoint(random, half)
		if isAllowed(point) and isFarFromAll(point, points, spacing) then
			table.insert(points, point)
		end
	end
	return points
end

--[[
	Picks where everything in a square area goes. Positions are from its center,
	on the floor.
]]
local function generate(random: Random, size: number): Layout
	const half = size / 2 - EDGE
	const entry = Vector3.new(0, 0, size / 2 - ENTRY_INSET)

	const bossSpots = scatter(random, half, 1, 0, function(point)
		return (point - entry).Magnitude >= BOSS_MIN_DISTANCE
	end)
	const bossPosition = bossSpots[1] or -entry

	const packs = scatter(random, half, PACKS, PACK_SPACING, function(point)
		return (point - entry).Magnitude >= PACK_MIN_DISTANCE
	end)

	const rocks = scatter(random, half, ROCKS, ROCK_SPACING, function(point)
		return (point - entry).Magnitude >= ROCK_ENTRY_DISTANCE
			and (point - bossPosition).Magnitude >= ROCK_BOSS_DISTANCE
			and isFarFromAll(point, packs, 10)
	end)

	return {
		Entry = entry,
		BossPosition = bossPosition,
		Packs = packs,
		Rocks = rocks,
	}
end

return generate
