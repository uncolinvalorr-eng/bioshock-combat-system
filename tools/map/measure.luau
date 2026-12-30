--!strict

-- Measures how the map plays, from its boxes alone. Run it from the repo root:
-- lune run tools/map/measure
-- Prints walking times and the longest view, and fails when a place can't be
-- reached or someone outside a spawn room can see a player arrive in it.
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local Arena = require("./arena")

local Vector3 = roblox.Vector3
local v = Vector3.new

local WALK_SPEED = 16
local EYE = 5.5
-- Feet, waist, and head of someone standing on the floor.
local BODY_HEIGHTS = { 1.5, 3.5, 5.5 }
-- Half a player's width, kept clear of walls.
local RADIUS = 1
local STEP = 2
-- The outer walls' inner faces.
local HALF = v(74, 0, 112)
-- Views are sampled at every fourth cell, or this takes minutes.
local VIEW_STEP = 8

local solids: { Arena.Box } = {}
for _, piece in Arena.Pieces do
	if piece.IsScenery then
		continue
	end
	-- The box around a turned piece. Only the tunnels' vaults are turned, high up.
	local x, y, z = piece.CFrame.RightVector, piece.CFrame.UpVector, piece.CFrame.LookVector
	local size = piece.Size
	local half = v(
		math.abs(x.X) * size.X + math.abs(y.X) * size.Y + math.abs(z.X) * size.Z,
		math.abs(x.Y) * size.X + math.abs(y.Y) * size.Y + math.abs(z.Y) * size.Z,
		math.abs(x.Z) * size.X + math.abs(y.Z) * size.Y + math.abs(z.Z) * size.Z
	) / 2
	local center = piece.CFrame.Position
	table.insert(solids, { Low = center - half, High = center + half })
end

local function isBlocked(x: number, z: number): boolean
	for _, solid in solids do
		if
			solid.High.Y > 2.2
			and solid.Low.Y < 6
			and x > solid.Low.X - RADIUS
			and x < solid.High.X + RADIUS
			and z > solid.Low.Z - RADIUS
			and z < solid.High.Z + RADIUS
		then
			return true
		end
	end
	return false
end

local function canSee(from: Vector3, to: Vector3): boolean
	local move = to - from
	for _, solid in solids do
		local enter, leave = 0, 1
		local isHit = true
		for _, axis in { "X", "Y", "Z" } do
			local start, along = (from :: any)[axis], (move :: any)[axis]
			local low, high = (solid.Low :: any)[axis], (solid.High :: any)[axis]
			if math.abs(along) < 1e-6 then
				if start <= low or start >= high then
					isHit = false
					break
				end
			else
				local a, b = (low - start) / along, (high - start) / along
				enter = math.max(enter, math.min(a, b))
				leave = math.min(leave, math.max(a, b))
				if enter >= leave then
					isHit = false
					break
				end
			end
		end
		if isHit then
			return false
		end
	end
	return true
end

local columns, rows = HALF.X * 2 // STEP, HALF.Z * 2 // STEP
local function toCell(x: number, z: number): number
	return ((z + HALF.Z) // STEP) * columns + (x + HALF.X) // STEP + 1
end
local open: { boolean } = {}
for row = 0, rows - 1 do
	for column = 0, columns - 1 do
		local x, z = (column + 0.5) * STEP - HALF.X, (row + 0.5) * STEP - HALF.Z
		open[toCell(x, z)] = not isBlocked(x, z)
	end
end

-- Seconds to walk from a point to every cell on the ground floor. The balconies
-- are left out.
local function getTimes(from: Vector3): { [number]: number? }
	local times: { [number]: number? } = {}
	local start = toCell(from.X, from.Z)
	times[start] = 0
	local queue, head = { start }, 1
	while queue[head] do
		local cell = queue[head]
		head += 1
		local column, row = (cell - 1) % columns, (cell - 1) // columns
		local function isOpenAt(dx: number, dz: number): boolean
			local c, r = column + dx, row + dz
			return c >= 0 and c < columns and r >= 0 and r < rows and open[r * columns + c + 1]
		end
		for dx = -1, 1 do
			for dz = -1, 1 do
				if isOpenAt(dx, dz) and isOpenAt(dx, 0) and isOpenAt(0, dz) then
					local nextCell = cell + dz * columns + dx
					local time = times[cell] :: number
						+ math.sqrt(dx * dx + dz * dz) * STEP / WALK_SPEED
					if time < (times[nextCell] or math.huge) - 1e-6 then
						times[nextCell] = time
						table.insert(queue, nextCell)
					end
				end
			end
		end
	end
	return times
end

local problems = 0

local PLACES = {
	{ Name = "monument", Position = v(9, 0, 1) },
	{ Name = "arcade side room", Position = v(45, 0, 1) },
	{ Name = "pump side room", Position = v(-45, 0, 1) },
	{ Name = "other spawn", Position = v(1, 0, -105) },
}
local home = v(1, 0, 105)
for team, isTurned in { Brass = false, Tide = true } do
	local times = getTimes(if isTurned then Arena.turn(home) else home)
	for _, place in PLACES do
		local spot = if isTurned then Arena.turn(place.Position) else place.Position
		local time = times[toCell(spot.X, spot.Z)]
		if time then
			print(string.format("%s to %s: %.1f seconds", team, place.Name, time))
		else
			problems += 1
			print(`{team} can't reach {place.Name}`)
		end
	end
	local missed = 0
	for cell, isOpen in open do
		if isOpen and not times[cell] then
			missed += 1
		end
	end
	print(`{team} can't walk to {missed} open cells`)
	problems += missed
end

local room = Arena.SpawnRoom
local exposed = 0
for row = 0, rows - 1 do
	for column = 0, columns - 1 do
		local x, z = (column + 0.5) * STEP - HALF.X, (row + 0.5) * STEP - HALF.Z
		local isInside = x > room.Low.X and x < room.High.X and z > room.Low.Z
		-- The other spawn is the same room turned around, so one is enough.
		if isInside or z < 0 or not open[toCell(x, z)] then
			continue
		end
		for _, spot in Arena.Spawns do
			for _, height in BODY_HEIGHTS do
				if
					spot.Team == "Brass"
					and canSee(v(x, EYE, z), v(spot.Position.X, height, spot.Position.Z))
				then
					exposed += 1
					print(`Spawn at {spot.Position} is seen from {x}, {z}`)
					break
				end
			end
		end
	end
end
print(`{exposed} views into a spawn`)
problems += exposed

local eyes: { Vector3 } = {}
for x = -HALF.X + 1, HALF.X, VIEW_STEP do
	for z = -HALF.Z + 1, HALF.Z, VIEW_STEP do
		if open[toCell(x, z)] then
			table.insert(eyes, v(x, EYE, z))
		end
	end
end
local longest, from, to = 0, eyes[1], eyes[1]
for first = 1, #eyes do
	for second = first + 1, #eyes do
		local distance = (eyes[first] - eyes[second]).Magnitude
		if distance > longest and canSee(eyes[first], eyes[second]) then
			longest, from, to = distance, eyes[first], eyes[second]
		end
	end
end
print(
	string.format("Longest view: %.0f studs, from %s to %s", longest, tostring(from), tostring(to))
)

if problems > 0 then
	process.exit(1)
end
