--!strict

-- The drowned city seen through the map's glass. Nobody can go there, so it is
-- cheap boxes that fade into the fog, with lit windows only on the sides that
-- face the map.
local roblox = require("@lune/roblox")

local Arena = require("./arena")
local Mirrored = require("./mirrored")

local CFrame = roblox.CFrame
local v = roblox.Vector3.new

local SEABED = -14
local STONE = { 46, 60, 62 }
local TRIM = { 66, 78, 74 }
local SAND = { 56, 66, 60 }
local WARM = { 236, 178, 104 }
local COOL = { 120, 196, 176 }
local KELP = { 50, 82, 50 }
-- How many of a tower's windows still have power.
local LIT = 0.3

local pieces: { Arena.Piece } = {}
local add = Mirrored.newAdder(pieces)
local random = Mirrored.newRandom(1958)

-- `tiers` are each step's share of the width and the height it reaches.
local TIERS = { { 1, 0, 0.55 }, { 0.74, 0.55, 0.8 }, { 0.48, 0.8, 1 } }

local function tower(
	x: number,
	z: number,
	width: number,
	depth: number,
	height: number,
	lean: number
)
	local base = CFrame.new(x, SEABED, z) * CFrame.Angles(0, 0, math.rad(lean))
	local towardX, towardZ = -math.sign(x), -math.sign(z)
	for _, tier in TIERS do
		local w, d = width * tier[1], depth * tier[1]
		local low, high = height * tier[2], height * tier[3]
		local middle = (low + high) / 2
		add("Tower", v(w, high - low, d), base * CFrame.new(0, middle, 0), "Concrete", STONE)
		-- A raised strip up the middle of each side
		add(
			"TowerFin",
			v(w * 0.16, high - low + 3, d + 1.6),
			base * CFrame.new(0, middle, 0),
			"Concrete",
			TRIM
		)
		add(
			"TowerFin",
			v(w + 1.6, high - low + 2, d * 0.16),
			base * CFrame.new(0, middle, 0),
			"Concrete",
			TRIM
		)
		-- A leaning tower has lost its power.
		if lean ~= 0 or tier[1] < 0.5 then
			continue
		end
		for up = low + 12, high - 6, 12 do
			for _, share in { -0.38, -0.2, 0.2, 0.38 } do
				if random(0, 1) < LIT then
					local color = if random(0, 1) < 0.75 then WARM else COOL
					local place = base * CFrame.new(share * w, up, towardZ * d / 2)
					add("TowerWindow", v(2.6, 5, 0.4), place, "Neon", color)
				end
				if random(0, 1) < LIT then
					local color = if random(0, 1) < 0.75 then WARM else COOL
					local place = base * CFrame.new(towardX * w / 2, up, share * d)
					add("TowerWindow", v(0.4, 5, 2.6), place, "Neon", color)
				end
			end
		end
	end
	add(
		"TowerSpire",
		v(1.6, height * 0.16, 1.6),
		base * CFrame.new(0, height * 1.08, 0),
		"Metal",
		TRIM
	)
end

table.insert(pieces, {
	Name = "Seabed",
	Size = v(990, 4, 990),
	CFrame = CFrame.new(0, SEABED - 2, 0),
	Material = "Sand",
	Color = SAND,
	IsScenery = true,
})

-- The night sky is black, so the sea is a dark blue-green box around the city. Neon
-- shows its own color whatever the light is.
local SEA = { 14, 56, 62 }
add("Sea", v(4, 600, 1000), CFrame.new(498, 270, 0), "Neon", SEA)
add("Sea", v(992, 600, 4), CFrame.new(0, 270, 498), "Neon", SEA)
table.insert(pieces, {
	Name = "Sea",
	Size = v(992, 4, 992),
	CFrame = CFrame.new(0, 566, 0),
	Material = "Neon",
	Color = SEA,
	IsScenery = true,
})

tower(138, 14, 34, 30, 140, 0)
tower(172, -58, 40, 38, 200, 0)
tower(136, -112, 26, 28, 100, 0)
tower(166, 78, 36, 34, 170, 0)
tower(232, 22, 50, 44, 250, 0)
tower(128, 134, 24, 24, 90, 9)
tower(62, 188, 34, 30, 160, 0)
tower(-16, 172, 28, 26, 112, 0)
tower(-78, 206, 40, 36, 210, 0)
tower(22, 262, 54, 40, 270, 0)

-- Glass walkways between the towers, like the ones players walk through
local function walkway(from: Vector3, to: Vector3)
	local along = to - from
	local place = CFrame.new((from + to) / 2) * CFrame.Angles(0, math.atan2(-along.Z, along.X), 0)
	add("Walkway", v(along.Magnitude, 9, 9), place, "SmoothPlastic", COOL, {
		Transparency = 0.55,
		Shape = "Cylinder",
	})
	add(
		"WalkwayFloor",
		v(along.Magnitude - 1, 0.6, 7),
		place * CFrame.new(0, -2.4, 0),
		"Metal",
		TRIM
	)
	add("WalkwayLight", v(along.Magnitude, 0.5, 0.5), place * CFrame.new(0, 3, 0), "Neon", WARM)
	-- Eight short bars make a ring that can be seen through.
	for step = -along.Magnitude / 2 + 3, along.Magnitude / 2 - 3, 8 do
		for index = 1, 8 do
			local spoke = place
				* CFrame.new(step, 0, 0)
				* CFrame.Angles(math.rad(index * 45), 0, 0)
				* CFrame.new(0, 4.6, 0)
			add(
				"WalkwayRib",
				v(0.8 + index % 2 * 0.1, 0.7 + index % 2 * 0.1, 3.9),
				spoke,
				"Metal",
				TRIM
			)
		end
	end
end
walkway(v(146, 22, 28), v(160, 22, 62))
walkway(v(144, 34, 0), v(164, 34, -40))
walkway(v(-4, 26, 176), v(46, 26, 186))

for _ = 1, 16 do
	local size = random(3, 9)
	local place = CFrame.new(random(84, 118), SEABED + size * 0.2, random(-110, 140))
		* CFrame.Angles(random(-1, 1), random(-3, 3), random(-1, 1))
	add("Rock", v(size * 1.4, size, size), place, "Slate", STONE)
end

-- Kelp close to the glass, for depth. Each strand is short blades that lean one way
-- and then the other, or it looks like planks.
local function kelp(x: number, z: number, count: number)
	for _ = 1, count do
		local place = CFrame.new(x + random(-4, 4), SEABED - 0.5, z + random(-5, 5))
			* CFrame.Angles(0, random(-3, 3), 0)
		local side = 1
		for index = 1, math.round(random(4, 8)) do
			local length = random(3.4, 4.6)
			local bent = place * CFrame.Angles(random(-0.1, 0.1), 0.5, side * random(0.12, 0.3))
			add(
				"Kelp",
				v(0.75 - index * 0.06, length, 0.1),
				bent * CFrame.new(0, length / 2, 0),
				"Grass",
				KELP
			)
			place = CFrame.new((bent * CFrame.new(0, length - 0.2, 0)).Position)
				* CFrame.Angles(0, random(-3, 3), 0)
			side = -side
		end
	end
end
kelp(86, -11, 7)
kelp(88, 9, 5)
kelp(86, 38, 6)
kelp(87, 98, 6)
kelp(85, -48, 5)
kelp(-10, 126, 6)

return { Pieces = pieces }
