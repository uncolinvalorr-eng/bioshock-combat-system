--!strict

-- What happened to the city, on top of the layout in arena.luau: a bombed New
-- Year's Eve party in each foyer, a looted department store in the arcade, and
-- leaks everywhere. Nothing here blocks a player or a bullet, so the routes and
-- the cover stay as they were tested. Written for team Brass's half.
local roblox = require("@lune/roblox")

local Arena = require("./arena")
local Mirrored = require("./mirrored")

local CFrame = roblox.CFrame
local v = roblox.Vector3.new

export type Stain = {
	-- The front looks away from the surface.
	CFrame: CFrame,
	Width: number,
	Height: number,
	Color: { number },
	Transparency: number,
}
-- `CFrame` looks the way the water sprays. A drip falls straight down.
export type Leak = { CFrame: CFrame, Kind: "Jet" | "Drip" }

local BRASS = { 140, 114, 74 }
local PIPE = { 74, 84, 82 }
local IVORY = { 200, 190, 164 }
local WINE = { 96, 34, 34 }
local BLOOD = { 122, 26, 20 }
local CHARRED = { 34, 32, 30 }
local RUBBLE = { 82, 84, 78 }
local PARTY = { { 150, 118, 62 }, { 112, 40, 44 }, { 60, 104, 104 }, { 178, 168, 142 } }
local SOOT = { 12, 11, 10 }
local DAMP = { 14, 18, 12 }

-- Turns that make a part's front face a way.
local FACE = { East = -math.pi / 2, West = math.pi / 2, North = 0, South = math.pi }

local pieces: { Arena.Piece } = {}
local stains: { Stain } = {}
local leaks: { Leak } = {}
local add = Mirrored.newAdder(pieces)
local random = Mirrored.newRandom(1231)

local function at(x: number, y: number, z: number, facing: number): CFrame
	return CFrame.new(x, y, z) * CFrame.Angles(0, facing, 0)
end

local function stain(
	cframe: CFrame,
	width: number,
	height: number,
	color: { number },
	transparency: number
)
	for _, place in { cframe, Mirrored.turn(cframe) } do
		table.insert(stains, {
			CFrame = place,
			Width = width,
			Height = height,
			Color = color,
			Transparency = transparency,
		})
	end
end

local function sign(text: string, width: number, height: number, cframe: CFrame)
	add("Sign", v(width, height, 0.3), cframe, "Metal", { 40, 44, 42 }, {
		Text = text,
		TextColor = { 214, 176, 108 },
	})
	add(
		"SignEdge",
		v(width + 0.5, height + 0.5, 0.2),
		cframe * CFrame.new(0, 0, 0.1),
		"Metal",
		BRASS
	)
end

local function graffiti(text: string, width: number, height: number, cframe: CFrame)
	add("Graffiti", v(width, height, 0.05), cframe, "SmoothPlastic", BLOOD, {
		Transparency = 1,
		Text = text,
		TextColor = BLOOD,
	})
end

local function puddle(x: number, z: number, width: number, depth: number)
	add("Puddle", v(width, 0.05, depth), CFrame.new(x, 1.005, z), "SmoothPlastic", { 22, 26, 26 }, {
		Transparency = 0.6,
		Shape = "Puddle",
	})
end

local function leak(kind: "Jet" | "Drip", cframe: CFrame)
	table.insert(leaks, { CFrame = cframe, Kind = kind })
	table.insert(leaks, { CFrame = Mirrored.turn(cframe), Kind = kind })
end

-- A jet through cracked glass. Each crack is a little nearer the room than the
-- last one, so they don't flicker where they cross.
local function glassLeak(cframe: CFrame)
	leak("Jet", cframe * CFrame.Angles(math.rad(-10), 0, 0))
	local angle = random(0, 60)
	for index = 1, 8 do
		local length = random(0.8, 2.6)
		local place = cframe * CFrame.Angles(0, 0, math.rad(angle))
		add(
			"Crack",
			v(0.05, length, 0.02),
			place * CFrame.new(0, length / 2, -0.01 - index * 0.02),
			"SmoothPlastic",
			{ 214, 232, 228 },
			{ Transparency = 0.35 }
		)
		angle += random(32, 58)
	end
end

-- A base and a top edge on the big plain boxes, so they read as furniture and
-- machines. Arena pieces come with both ends already, so these are added once.
local EDGES: { [string]: { Material: string, Color: { number } } } = {
	Kiosk = { Material = "Metal", Color = BRASS },
	Counter = { Material = "Metal", Color = BRASS },
	Bench = { Material = "WoodPlanks", Color = { 58, 42, 30 } },
	Crate = { Material = "WoodPlanks", Color = { 58, 42, 30 } },
	Pump = { Material = "Metal", Color = { 50, 56, 54 } },
	Planter = { Material = "Marble", Color = { 86, 92, 90 } },
}
for _, piece in Arena.Pieces do
	local edge = EDGES[piece.Name]
	if not edge then
		continue
	end
	local size, center = piece.Size, piece.CFrame.Position
	local bottom, top = center.Y - size.Y / 2, center.Y + size.Y / 2
	for _, band in { { bottom, bottom + 0.6, 0.3 }, { top - 0.45, top + 0.05, 0.24 } } do
		table.insert(pieces, {
			Name = "Edge",
			Size = v(size.X + band[3], band[2] - band[1], size.Z + band[3]),
			CFrame = CFrame.new(center.X, (band[1] + band[2]) / 2, center.Z),
			Material = edge.Material,
			Color = edge.Color,
			IsScenery = true,
		})
	end
end

-- Foyer: the masquerade ball, minutes after the bomb
add(
	"Banner",
	v(24, 3, 0.15),
	at(-7, 13.6, 44.8, FACE.South) * CFrame.Angles(0, 0, math.rad(2.5)),
	"Fabric",
	WINE,
	{ Text = "HAPPY NEW YEAR 1959", TextColor = { 220, 190, 124 } }
)
for index = 1, 22 do
	local length = random(1.5, 5)
	add(
		"Streamer",
		v(0.3, length, 0.05),
		CFrame.new(random(-28, 28), 17.1 - length / 2, random(47, 82))
			* CFrame.Angles(random(-0.1, 0.1), random(-3, 3), random(-0.1, 0.1)),
		"Fabric",
		PARTY[index % #PARTY + 1]
	)
end
-- One to a strip of floor, so no two overlap and flicker
for index = 1, 26 do
	add(
		"Confetti",
		v(random(0.3, 0.8), 0.02, random(0.3, 0.9)),
		CFrame.new(-29 + 58 * (index - 0.5) / 26 + random(-0.4, 0.4), 1.03, random(45, 83))
			* CFrame.Angles(0, random(-3, 3), 0),
		"SmoothPlastic",
		PARTY[index % #PARTY + 1]
	)
end
-- Tables blown flat against the walls. A cylinder stands on its side until turned.
for _, spot in { { -26, 78, 0 }, { 26, 74, 0.06 }, { -26.4, 47.5, 0 }, { 26, 80.5, -0.05 } } do
	add(
		"TableTop",
		v(0.3, 5, 5),
		CFrame.new(spot[1], 1.12, spot[2]) * CFrame.Angles(spot[3], 0, math.pi / 2),
		"WoodPlanks",
		{ 74, 52, 36 },
		{ Shape = "Cylinder" }
	)
end
-- Beams hanging out of the ceiling over the blast, higher than anyone can jump
for _, beam in { { 18, 80, 0.5, 0.35 }, { 23, 77, -0.7, -0.3 }, { 14, 82, 1.4, 0.25 } } do
	add(
		"BurntBeam",
		v(9, 0.7, 0.7),
		CFrame.new(beam[1], 15.6, beam[2]) * CFrame.Angles(0, beam[3], beam[4]),
		"WoodPlanks",
		CHARRED
	)
end
stain(CFrame.new(20, 16.96, 78) * CFrame.Angles(math.rad(-90), 0, 0), 20, 14, SOOT, 0.1)
stain(CFrame.new(20, 1.04, 78) * CFrame.Angles(math.rad(90), 0, 0), 18, 12, SOOT, 0.15)
stain(at(29.96, 7, 78, FACE.West), 11, 14, SOOT, 0.1)
graffiti("THE CITY IS OURS NOW", 15, 5, at(0, 6, 73.96, FACE.North))

-- Broken stone along the walls, too low to trip on or hide behind
local function rubble(x: number, z: number, spreadX: number, spreadZ: number, count: number)
	for _ = 1, count do
		local size = random(0.4, 1.1)
		add(
			"Rubble",
			v(size * 1.5, size, size),
			CFrame.new(
				x + random(-spreadX, spreadX),
				1 + size * 0.15,
				z + random(-spreadZ, spreadZ)
			) * CFrame.Angles(random(-0.5, 0.5), random(-3, 3), random(-0.5, 0.5)),
			"Concrete",
			RUBBLE
		)
	end
end
rubble(27.5, 79, 2, 4, 12)
rubble(-27.5, 81, 2, 2, 5)
rubble(27, 36, 2.5, 3, 7)
rubble(72, 25, 1.4, 4, 6)
rubble(-72, 65, 1.4, 5, 7)
rubble(-36, 108, 1.4, 3, 5)

-- Ways out of the foyer
sign("DEPARTMENT STORE", 12, 2.2, at(29.8, 11.4, 60, FACE.West))
sign("PUMP ROOMS", 9, 2.2, at(-29.8, 11.4, 64, FACE.East))

-- Arcade: the department store, turned into a prison and then broken out of
sign("LADIES' WEAR  ·  TOYS", 13, 2.2, at(63, 13.4, 76.2, FACE.South))
sign("TO THE PLAZA", 9, 2.2, at(45, 13.4, 20.2, FACE.South))
sign("SEALED BY ORDER OF THE CITY COUNCIL", 7, 4, at(34.2, 7, 32, FACE.East))
graffiti("WE GOT OUT", 11, 4, at(34.05, 6.5, 48, FACE.East))
for _, kiosk in { { 62, 94, 8, 8 }, { 54, 57, 8, 10 }, { 54, 35, 8, 10 } } do
	local x, z, width, depth = kiosk[1], kiosk[2], kiosk[3] + 2.4, kiosk[4] + 2.4
	local stripes = 6
	for index = 1, stripes do
		add(
			"Awning",
			v(width / stripes, 0.4, depth),
			CFrame.new(x - width / 2 + width * (index - 0.5) / stripes, 9.3, z),
			"Fabric",
			if index % 2 == 0 then IVORY else WINE
		)
	end
end
for _, counter in { { 45.5, 93, 0.9, 6 }, { 41.5, 45.5, 2.8, 0.9 }, { 66.5, 45.5, 2.8, 0.9 } } do
	for index = 1, 5 do
		local size = random(0.6, 1.3)
		-- Spread out in turn along the counter, so no two boxes overlap
		local share = (index - 3) / 2.5
		local x = counter[1] + (if counter[3] > counter[4] then share * counter[3] else 0)
		local z = counter[2] + (if counter[4] > counter[3] then share * counter[4] else 0)
		add(
			"GiftBox",
			v(size, size * 0.7, size),
			CFrame.new(x, 4.55 + size * 0.35, z) * CFrame.Angles(0, random(-0.4, 0.4), 0),
			"SmoothPlastic",
			PARTY[index % #PARTY + 1]
		)
	end
end

-- Atrium: the founder's plaza, with his colors still up
for _, x in { -11, 23 } do
	add("Drape", v(5, 15, 0.2), at(x, 22, 39.7, FACE.North), "Fabric", WINE)
	add("DrapeStripe", v(1, 15.2, 0.2), at(x, 22, 39.6, FACE.North), "Fabric", { 150, 118, 62 })
end
graffiti("WHO IS HE TO RULE US?", 16, 5, at(-7, 7, 39.96, FACE.North))

-- Pump lane: pipes along the inner wall, above the doors
local function pipe(from: number, to: number)
	add(
		"Pipe",
		v(to - from, 1.4, 1.4),
		CFrame.new(-35.2, 12.5, (from + to) / 2) * CFrame.Angles(0, math.pi / 2, 0),
		"Metal",
		PIPE,
		{ Shape = "Cylinder" }
	)
	add(
		"Pipe",
		v(to - from, 0.8, 0.8),
		CFrame.new(-34.9, 14.2, (from + to) / 2) * CFrame.Angles(0, math.pi / 2, 0),
		"Metal",
		BRASS,
		{ Shape = "Cylinder" }
	)
	for z = from + 4, to - 2, 8 do
		add(
			"PipeRing",
			v(0.6, 2, 2),
			CFrame.new(-35.2, 12.5, z) * CFrame.Angles(0, math.pi / 2, 0),
			"Metal",
			PIPE,
			{ Shape = "Cylinder" }
		)
	end
end
pipe(20, 72)
pipe(76, 112)
sign("DANGER  FLOODING", 10, 2.6, at(-62, 9, 71.8, FACE.North))

-- Leaks. Glass ones start on the pane's inner face.
glassLeak(at(74.05, 7, -4.5, FACE.West))
puddle(69.5, -4.5, 6, 5)
glassLeak(at(75.8, 9, 50, FACE.West))
puddle(70, 50, 6, 4.5)
glassLeak(at(75.8, 8.5, 97, FACE.West))
puddle(70, 97, 5.5, 5)
glassLeak(at(75.8, 9.5, -44, FACE.West))
glassLeak(at(75.8, 9, -92, FACE.West))
puddle(70, -92, 6, 5)
glassLeak(at(5, 10, 113.8, FACE.North))

for _, z in { 32, 64, 88 } do
	leak("Jet", at(-36.1, 12.5, z, FACE.West) * CFrame.Angles(math.rad(-20), 0, 0))
	stain(at(-34.04, 7, z, FACE.West), 3, 11, DAMP, 0.2)
end
puddle(-39.5, 64, 5, 5)
puddle(-39.5, 88, 5.5, 4.5)

for _, spot in
	{
		{ -12, 16.9, 70 },
		{ 8, 16.9, 48 },
		{ 58, 16.9, 26 },
		{ 40, 16.9, 80 },
		{ -58, 16.9, 80 },
		{ 58, 18, 9 },
		{ 24, 30, 35.5 },
		{ -6, 30.2, 16 },
	}
do
	leak("Drip", CFrame.new(spot[1], spot[2], spot[3]))
end
puddle(-12, 70, 4, 3)
puddle(8, 48, 3, 4)
puddle(58, 26, 3.5, 3)
puddle(40, 80, 3, 3)
puddle(-58, 80, 4, 3)
puddle(58, 9, 4, 3)
puddle(24, 35.5, 3, 3)

return { Pieces = pieces, Stains = stains, Leaks = leaks }
