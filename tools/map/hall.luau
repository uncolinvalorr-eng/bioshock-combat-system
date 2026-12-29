--!strict

local roblox = require("@lune/roblox")

-- Every piece of the hall as plain data, for build.luau and check.luau. The floor's top is at y = 1 and the water's is at y = 0.

export type Piece = {
	Name: string,
	Size: Vector3,
	CFrame: CFrame,
	Material: string,
	Color: { number },
	Transparency: number?,
	Reflectance: number?,
	Ghost: boolean?,
}

local CFrame = roblox.CFrame
local Vector3 = roblox.Vector3

local pieces: { Piece } = {}

local MARBLE = { 74, 78, 76 }
local DARK = { 62, 68, 68 }
local BRASS = { 140, 114, 74 }
local RUST = { 58, 62, 66 }
local PLASTER = { 92, 98, 90 }

-- Adds a box from its smallest corner to its largest one.
local function box(
	name: string,
	low: Vector3,
	high: Vector3,
	material: string,
	color: { number }
): Piece
	local piece: Piece = {
		Name = name,
		Size = high - low,
		CFrame = CFrame.new((low + high) / 2),
		Material = material,
		Color = color,
	}
	table.insert(pieces, piece)
	return piece
end

local function ghost(piece: Piece, transparency: number): Piece
	piece.Transparency = transparency
	piece.Ghost = true
	return piece
end

local v = Vector3.new

-- Shell
box("FloorFront", v(-12, -7, -32), v(12, 1, 4), "Marble", MARBLE)
box("FloorBack", v(-12, -7, -68), v(12, 1, -48), "Marble", MARBLE)
box("PitFloor", v(-12, -7, -48), v(12, -4, -32), "Concrete", { 60, 62, 54 })
box("WallLeft", v(-16, -7, -68), v(-12, 17, 4), "Concrete", PLASTER)
box("WallRightA", v(12, -7, -4), v(16, 17, 4), "Concrete", PLASTER)
box("WallRightB", v(12, -7, -68), v(16, 17, -28), "Concrete", PLASTER)
box("WallRightLow", v(12, -7, -28), v(16, 4, -4), "Concrete", PLASTER)
box("WallRightHigh", v(12, 14, -28), v(16, 17, -4), "Concrete", PLASTER)
box("WallNear", v(-16, -7, 4), v(16, 17, 8), "Concrete", PLASTER)
box("WallFar", v(-16, -7, -72), v(16, 17, -68), "Concrete", PLASTER)
box("Ceiling", v(-16, 17, -72), v(16, 19, 8), "Concrete", { 58, 60, 56 })

-- Steps down into the water, against the front edge of the pit
for step = 1, 4 do
	box("Step", v(-5, -4, -32 - step * 2), v(5, 1 - step * 0.9, -30 - step * 2), "Marble", MARBLE)
	box(
		"StepBack",
		v(-5, -4, -50 + step * 2),
		v(5, 1 - step * 0.9, -48 + step * 2),
		"Marble",
		MARBLE
	)
end

-- Brass runner along the middle of the floor
for _, zone in { { -31.5, 3.5 }, { -67.5, -48.5 } } do
	for _, side in { -1, 1 } do
		box(
			"Inlay",
			v(side * 5 - 0.15, 1, zone[1]),
			v(side * 5 + 0.15, 1.05, zone[2]),
			"Metal",
			BRASS
		)
	end
end

-- Wall bands. Each layer sticks out a different amount.
local function bands(side: number, fromZ: number, toZ: number)
	local function strip(
		name: string,
		y0: number,
		y1: number,
		depth: number,
		material: string,
		color: { number }
	)
		local x = side * 12
		local inner = side * (12 - depth)
		box(name, v(math.min(x, inner), y0, fromZ), v(math.max(x, inner), y1, toZ), material, color)
	end
	strip("Skirting", 1, 2.2, 0.35, "Marble", DARK)
	strip("SkirtingTrim", 2.2, 2.35, 0.42, "Metal", BRASS)
	strip("CoveA", 15.2, 15.6, 0.3, "Metal", BRASS)
	strip("CoveB", 15.6, 16.2, 0.6, "Marble", DARK)
	strip("CoveC", 16.2, 17, 0.95, "Marble", DARK)
end
for _, side in { -1, 1 } do
	bands(side, -31.7, 4)
	bands(side, -68, -48.3)
end

-- Stepped pilasters
for _, z in { -2, -30, -50, -66 } do
	for _, side in { -1, 1 } do
		local function tier(
			y0: number,
			y1: number,
			depth: number,
			half: number,
			material: string,
			color: { number }
		)
			local x = side * 12
			local inner = side * (12 - depth)
			box(
				"Pilaster",
				v(math.min(x, inner), y0, z - half),
				v(math.max(x, inner), y1, z + half),
				material,
				color
			)
		end
		tier(1, 2.6, 1.8, 1.6, "Marble", DARK)
		tier(2.6, 13.4, 1.2, 1, "Marble", { 58, 66, 62 })
		tier(2.6, 13.1, 1.35, 0.25, "Metal", BRASS)
		tier(13.4, 14.2, 1.5, 1.25, "Metal", BRASS)
		tier(14.2, 15.1, 1.9, 1.55, "Marble", DARK)
		tier(15.1, 16.9, 2.3, 1.85, "Marble", DARK)
	end
end

-- Window onto the sea
ghost(box("WindowGlass", v(13.8, 4, -28), v(14.1, 14, -4), "Glass", { 90, 150, 150 }), 0.75)
for _, z in { -28, -22, -16, -10, -4 } do
	box("Mullion", v(13.3, 4.4, z - 0.25), v(14.6, 13.6, z + 0.25), "Metal", BRASS)
end
box("WindowSill", v(11.4, 4, -28.3), v(14.7, 4.4, -3.7), "Metal", BRASS)
box("WindowHead", v(11.7, 13.6, -28.3), v(14.7, 14, -3.7), "Metal", BRASS)

-- The city outside: dark towers against murky water
-- Farther towers are lighter, as if seen through more water.
local towers = {
	{ 44, -44, 8, 20, 1 },
	{ 52, -24, 9, 26, 1 },
	{ 50, 6, 8, 17, 1 },
	{ 74, -70, 14, 44, 2 },
	{ 78, -34, 12, 38, 2 },
	{ 80, 0, 13, 48, 2 },
	{ 108, -100, 20, 60, 3 },
	{ 112, -50, 18, 66, 3 },
	{ 114, 24, 18, 54, 3 },
}
local depths = { { 7, 24, 29 }, { 10, 38, 45 }, { 14, 54, 62 } }
for index, tower in towers do
	local x, z, half, height = tower[1], tower[2], tower[3] / 2, tower[4]
	local color = depths[tower[5]]
	box("Tower", v(x - half, -30, z - half), v(x + half, height - 14, z + half), "Neon", color)
	box(
		"TowerTop",
		v(x - half * 0.6, height - 14, z - half * 0.6),
		v(x + half * 0.6, height - 9, z + half * 0.6),
		"Neon",
		color
	)
	box("TowerSpire", v(x - 0.4, height - 9, z - 0.4), v(x + 0.4, height, z + 0.4), "Neon", color)
	for row = 0, 5 do
		local y = height - 17 - row * 4 - index % 3
		for column = -1, 1 do
			-- Leaves some windows dark.
			if (row * 5 + column * 3 + index * 7) % 4 ~= 0 then
				local spot = column * half * 0.55
				box(
					"TowerLight",
					v(x - half - 0.1, y, z + spot - 0.4),
					v(x - half, y + 1.3, z + spot + 0.4),
					"Neon",
					{ 170, 130, 66 }
				)
				box(
					"TowerLight",
					v(x + spot - 0.4, y, z + half),
					v(x + spot + 0.4, y + 1.3, z + half + 0.1),
					"Neon",
					{ 170, 130, 66 }
				)
			end
		end
	end
end
box("SeaBack", v(140, -30, -160), v(144, 100, 120), "Neon", { 19, 72, 82 })
box("SeaNorth", v(16.5, -30, -164), v(140, 100, -160), "Neon", { 19, 72, 82 })
box("SeaSouth", v(16.5, -30, 120), v(140, 100, 124), "Neon", { 19, 72, 82 })
box("SeaTop", v(16.5, 100, -164), v(144, 104, 124), "Neon", { 24, 88, 98 })
box("SeaFloor", v(16.5, -34, -164), v(144, -30, 124), "Sand", { 20, 44, 46 })

-- Rusted panels and pipes
for index, z in { -10, -18, -24 } do
	box(
		"RustPanel",
		v(-12, 4, z - 2.6),
		v(-11.75 + index * 0.03, 12.5, z + 2.6),
		"Metal",
		{ 74, 84, 82 }
	)
	box("RustPanelTrim", v(-12, 12.5, z - 2.7), v(-11.55, 12.8, z + 2.7), "Metal", BRASS)
end
box("PipeA", v(-11.6, 13.6, -47), v(-10.9, 14.3, -33), "CorrodedMetal", RUST)
box("PipeB", v(-11.6, -4, -40.4), v(-10.8, 13.6, -39.6), "CorrodedMetal", RUST)

-- Dark wet band around the pit, just above the water
box("WetLeft", v(-12, -4, -48), v(-11.92, 1.2, -32), "Slate", { 48, 52, 44 })
box("WetRight", v(11.92, -4, -48), v(12, 1.2, -32), "Slate", { 48, 52, 44 })

-- Puddles: thin glass just above the floor
for _, spot in { { -7.5, -14, 3.2, 2.2 }, { 7.6, -24, 2.4, 3 }, { -7, -56, 3, 2 } } do
	ghost(
		box(
			"Puddle",
			v(spot[1] - spot[3], 0.98, spot[2] - spot[4]),
			v(spot[1] + spot[3], 1.03, spot[2] + spot[4]),
			"SmoothPlastic",
			{ 22, 26, 26 }
		),
		0.6
	)
end

-- Cover and clutter
box("Crate", v(6.2, 1, -13.5), v(9.4, 4.5, -10.3), "WoodPlanks", { 74, 54, 38 })
box("CrateSmall", v(6.8, 4.5, -13), v(8.8, 6.3, -11), "WoodPlanks", { 88, 64, 44 })
box("Counter", v(-9.5, 1, -62), v(-3.5, 4.3, -59.5), "Marble", DARK)
box("CounterTop", v(-9.8, 4.3, -62.3), v(-3.2, 4.6, -59.2), "Metal", BRASS)

-- Door at the far end with a sunburst above it
box("DoorFrame", v(-4.2, 1, -68), v(4.2, 10.6, -67.4), "Metal", BRASS)
box("DoorLeft", v(-3.4, 1, -67.4), v(-0.06, 9.8, -67.1), "CorrodedMetal", { 70, 74, 66 })
box("DoorRight", v(0.06, 1, -67.4), v(3.4, 9.8, -67.1), "CorrodedMetal", { 70, 74, 66 })
for index = -4, 4 do
	local depth = 0.2 + math.abs(index) * 0.03
	table.insert(pieces, {
		Name = "Sunray",
		Size = v(0.28, 3.6, depth),
		CFrame = CFrame.new(0, 10.6, -68 + depth / 2)
			* CFrame.Angles(0, 0, math.rad(index * -20))
			* CFrame.new(0, 2.6, 0),
		Material = "Metal",
		Color = BRASS,
	})
end

-- Lamps hang from the ceiling, with the bulb 12 studs above the floor
local lamps = {}
for _, z in { -8, -24, -40, -58 } do
	box("LampRod", v(-0.08, 13.6, z - 0.08), v(0.08, 17, z + 0.08), "Metal", BRASS)
	box("LampCap", v(-0.7, 13.4, z - 0.7), v(0.7, 13.7, z + 0.7), "Metal", BRASS)
	box("LampShade", v(-1.1, 13.1, z - 1.1), v(1.1, 13.4, z + 1.1), "Metal", BRASS)
	box("Bulb", v(-0.8, 12.9, z - 0.8), v(0.8, 13.1, z + 0.8), "Neon", { 255, 236, 200 })
	table.insert(lamps, v(0, 12.9, z))
end

return {
	Pieces = pieces,
	Lamps = lamps,
}
