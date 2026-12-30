--!strict

local roblox = require("@lune/roblox")

-- The 6v6 map as plain data, for build.luau, check.luau, and measure.luau. The
-- floor's top is at y = 1 and the water's is at y = 0.
-- The map looks the same from both ends: every piece has a copy turned half a
-- circle around the middle, so both teams get the same routes. Write the half
-- where z is positive (team Brass) and `both` adds the other one (team Tide).

export type Piece = {
	Name: string,
	Size: Vector3,
	CFrame: CFrame,
	Material: string,
	Color: { number },
	Transparency: number?,
	Shape: ("Cylinder" | "Ball" | "Puddle")?,
	-- Only for looks: players, bullets, and shadows ignore it.
	IsScenery: boolean?,
	Text: string?,
	TextColor: { number }?,
}
export type Box = { Low: Vector3, High: Vector3 }
export type Lamp = { Position: Vector3, Range: number }
export type Spawn = { Position: Vector3, LookAt: Vector3, Team: "Brass" | "Tide" }

local CFrame = roblox.CFrame
local Vector3 = roblox.Vector3
local v = Vector3.new

local MARBLE = { 74, 78, 76 }
local DARK = { 62, 68, 68 }
local BRASS = { 140, 114, 74 }
local PLASTER = { 92, 98, 90 }
local CEILING = { 58, 60, 56 }
local PIT = { 60, 62, 54 }
-- Smooth plastic, because the Glass material turns solid white in a dark room and
-- hides see-through things behind it.
local GLASS = { 120, 170, 165 }
local GLASS_TRANSPARENCY = 0.86
local WOOD = { 88, 64, 44 }
local PUMP = { 74, 84, 82 }
-- Floors that tell a player where they are.
local ARCADE_FLOOR = { 98, 78, 66 }
local PUMP_FLOOR = { 66, 80, 72 }
-- What each team's own end is painted in.
local BRASS_TEAM = { 150, 104, 52 }
local TIDE_TEAM = { 48, 104, 112 }

-- Shallow enough to wade. At 4 studs deep players swam, and got stuck on the way
-- out unless they jumped.
local PIT_BOTTOM = -1.5

local ROOM_TOP = 17
local ATRIUM_TOP = 31

local pieces: { Piece } = {}
local lamps: { Lamp } = {}
local waters: { Box } = {}
local spawns: { Spawn } = {}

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

local function turn(point: Vector3): Vector3
	return v(-point.X, point.Y, -point.Z)
end

local function turnBox(low: Vector3, high: Vector3): (Vector3, Vector3)
	return v(-high.X, low.Y, -high.Z), v(-low.X, high.Y, -low.Z)
end

-- Adds a box and its copy at the other end, which can have a color of its own.
local function both(
	name: string,
	low: Vector3,
	high: Vector3,
	material: string,
	color: { number },
	otherColor: { number }?
)
	box(name, low, high, material, color)
	local otherLow, otherHigh = turnBox(low, high)
	box(name, otherLow, otherHigh, material, otherColor or color)
end

-- Adds a pane and its copy. It stops players and bullets like a wall.
local function glass(size: Vector3, cframe: CFrame)
	for _, place in { cframe, CFrame.Angles(0, math.pi, 0) * cframe } do
		table.insert(pieces, {
			Name = "SeaGlass",
			Size = size,
			CFrame = place,
			Material = "SmoothPlastic",
			Color = GLASS,
			Transparency = GLASS_TRANSPARENCY,
		})
	end
end

-- `Bottom` makes it a window with glass in it instead of a doorway.
type Door = { From: number, To: number, Top: number, Bottom: number? }

-- Adds a wall with doorways, and its copy. `axis` is the way the wall runs.
-- `near` and `far` are its two faces. Doors go from the lowest to the highest.
local function wall(
	axis: "X" | "Z",
	near: number,
	far: number,
	from: number,
	to: number,
	top: number,
	doors: { Door }
)
	local function part(name: string, start: number, stop: number, bottom: number, height: number)
		if stop <= start then
			return
		end
		if axis == "X" then
			both(name, v(start, bottom, near), v(stop, height, far), "Concrete", PLASTER)
		else
			both(name, v(near, bottom, start), v(far, height, stop), "Concrete", PLASTER)
		end
	end
	-- Runs under the doorways too, and keeps the water in.
	part("WallBase", from, to, -7, 1)
	local at = from
	for _, door in doors do
		part("Wall", at, door.From, 1, top)
		part("WallAbove", door.From, door.To, door.Top, top)
		if door.Bottom then
			part("WallBelow", door.From, door.To, 1, door.Bottom)
			local width, height = door.To - door.From, door.Top - door.Bottom
			local along, up = (door.From + door.To) / 2, (door.Top + door.Bottom) / 2
			local across = (near + far) / 2
			local isX = axis == "X"
			glass(
				if isX then v(width, height, 0.4) else v(0.4, height, width),
				CFrame.new(if isX then v(along, up, across) else v(across, up, along))
			)
			-- Brass bars every 4 studs or so, thicker than the glass.
			local count = math.max(1, math.round(width / 4))
			for index = 1, count - 1 do
				local bar = door.From + width * index / count
				local low = if isX
					then v(bar - 0.2, door.Bottom, across - 0.4)
					else v(across - 0.4, door.Bottom, bar - 0.2)
				local high = if isX
					then v(bar + 0.2, door.Top, across + 0.4)
					else v(across + 0.4, door.Top, bar + 0.2)
				both("WindowBar", low, high, "Metal", BRASS)
			end
		end
		at = door.To
	end
	part("Wall", at, to, 1, top)
end

local function lampsAt(ceiling: number, range: number, spots: { { number } })
	for _, spot in spots do
		for _, side in { 1, -1 } do
			local x, z = spot[1] * side, spot[2] * side
			box(
				"LampRod",
				v(x - 0.08, 13.6, z - 0.08),
				v(x + 0.08, ceiling, z + 0.08),
				"Metal",
				BRASS
			)
			box("LampShade", v(x - 1.1, 13.1, z - 1.1), v(x + 1.1, 13.6, z + 1.1), "Metal", BRASS)
			box(
				"Bulb",
				v(x - 0.8, 12.9, z - 0.8),
				v(x + 0.8, 13.1, z + 0.8),
				"Neon",
				{ 255, 236, 200 }
			)
			table.insert(lamps, { Position = v(x, 12.9, z), Range = range })
		end
	end
end

-- Steps down into a pit along both of its long edges, over the pit's full width.
local function pitSteps(x0: number, x1: number, z0: number, z1: number)
	for step = 1, 2 do
		local top = 1 - step * 0.85
		box("PitStep", v(x0, -4, z0 + step * 2 - 2), v(x1, top, z0 + step * 2), "Marble", MARBLE)
		box("PitStep", v(x0, -4, z1 - step * 2), v(x1, top, z1 - step * 2 + 2), "Marble", MARBLE)
	end
end

-- Outer shell
-- Windows onto the sea: narrow ones in the pump lane, shop windows in the arcade.
-- The gap at z = -16 to 16 is the glass tunnel's.
wall("Z", 74, 78, -116, -16, ROOM_TOP, {
	{ From = -98, To = -90, Top = 12, Bottom = 6 },
	{ From = -50, To = -42, Top = 12, Bottom = 6 },
})
wall("Z", 74, 78, 16, 116, ROOM_TOP, {
	{ From = 24, To = 36, Top = 13, Bottom = 3 },
	{ From = 40, To = 52, Top = 13, Bottom = 3 },
	{ From = 56, To = 68, Top = 13, Bottom = 3 },
	{ From = 84, To = 104, Top = 13, Bottom = 3 },
})
both("WallBase", v(74, -7, -16), v(78, 1, 16), "Concrete", PLASTER)
wall("X", 112, 116, -74, 74, ROOM_TOP, { { From = -14, To = 14, Top = 14, Bottom = 4 } })

-- The wall between the middle and the lane at positive x. Its copy closes the
-- other lane, so doors at negative z here are the pump room side of the copy.
wall("Z", 30, 34, 44, 112, ROOM_TOP, {
	{ From = 56, To = 64, Top = 9 },
	{ From = 88, To = 96, Top = 9 },
})
wall("Z", 30, 34, -44, 44, ATRIUM_TOP, { { From = -4, To = 4, Top = 9 } })
wall("Z", 30, 34, -112, -44, ROOM_TOP, {
	{ From = -96, To = -88, Top = 9 },
	{ From = -68, To = -60, Top = 9 },
})

-- Walls across the middle: spawn to foyer, and foyer to atrium
wall("X", 84, 88, -30, 30, ROOM_TOP, { { From = -5, To = 5, Top = 9 } })
wall("X", 40, 44, -30, 30, ATRIUM_TOP, {
	{ From = -28, To = -20, Top = 9 },
	{ From = 6, To = 18, Top = 11 },
})

-- Walls across the arcade lane, then the pump lane. The doors of one room never
-- line up, so nobody sees down a whole lane.
wall("X", 72, 76, 34, 74, ROOM_TOP, { { From = 58, To = 68, Top = 11 } })
wall("X", 16, 20, 34, 74, ROOM_TOP, { { From = 40, To = 50, Top = 11 } })
wall("X", 72, 76, -74, -34, ROOM_TOP, { { From = -50, To = -40, Top = 11 } })
wall("X", 16, 20, -74, -34, ROOM_TOP, { { From = -68, To = -58, Top = 11 } })

-- Floors
both("SpawnFloor", v(-30, -7, 88), v(30, 1, 112), "Marble", BRASS_TEAM, TIDE_TEAM)
both("FoyerFloor", v(-30, -7, 44), v(30, 1, 84), "Marble", MARBLE)
both("ArcadeFloor", v(34, -7, 76), v(74, 1, 112), "Marble", ARCADE_FLOOR)
both("ArcadeFloor", v(34, -7, 20), v(74, 1, 72), "Marble", ARCADE_FLOOR)
both("PumpFloor", v(-74, -7, 76), v(-34, 1, 112), "Concrete", PUMP_FLOOR)
both("PumpFloor", v(-74, -7, 56), v(-34, 1, 72), "Concrete", PUMP_FLOOR)
both("PumpFloor", v(-74, -7, 20), v(-34, 1, 32), "Concrete", PUMP_FLOOR)
both("LaneFloor", v(34, -7, -16), v(74, 1, 16), "Marble", MARBLE)
both("AtriumFloor", v(-30, -7, 20), v(30, 1, 40), "Marble", MARBLE)
both("AtriumFloor", v(12, -7, -20), v(30, 1, 20), "Marble", MARBLE)
box("PitFloor", v(-12, -7, -20), v(12, PIT_BOTTOM, 20), "Concrete", PIT)
both("PitFloor", v(-74, -7, 32), v(-34, PIT_BOTTOM, 56), "Concrete", PIT)

-- Ceilings
both("Ceiling", v(-34, ROOM_TOP, 44), v(34, ROOM_TOP + 2, 116), "Concrete", CEILING)
both("Ceiling", v(34, ROOM_TOP, -116), v(78, ROOM_TOP + 2, -16), "Concrete", CEILING)
both("Ceiling", v(34, ROOM_TOP, 16), v(78, ROOM_TOP + 2, 116), "Concrete", CEILING)

-- The atrium's roof is glass, held up by brass beams
glass(v(60, 0.2, 40), CFrame.new(0, ATRIUM_TOP + 0.6, 20))
both("RoofEdge", v(-34, ATRIUM_TOP, 40), v(34, ATRIUM_TOP + 2, 44), "Concrete", CEILING)
both("RoofEdge", v(30, ATRIUM_TOP, -40), v(34, ATRIUM_TOP + 2, 40), "Concrete", CEILING)
for _, x in { 10, 17 } do
	both("RoofBeam", v(x - 0.5, 30, -40), v(x + 0.5, 32, 40), "Metal", BRASS)
end
for _, z in { 8, 24 } do
	both("RoofBeam", v(-30, 30.4, z - 0.4), v(30, 31.8, z + 0.4), "Metal", BRASS)
end

-- The rooms beside the atrium are glass tunnels: a glass side toward the sea, and
-- a vault from the top of it over to the atrium's wall.
local TUNNEL_SPRING = 10
local TUNNEL_RISE = 8.5
local function vaultPoint(degrees: number): Vector3
	local angle = math.rad(degrees)
	return v(54 + 20 * math.cos(angle), TUNNEL_SPRING + TUNNEL_RISE * math.sin(angle), 0)
end
both("TunnelCurb", v(73.6, 1, -16), v(74.8, 2, 16), "Metal", BRASS)
glass(v(0.3, TUNNEL_SPRING - 2, 32), CFrame.new(74.2, (TUNNEL_SPRING + 2) / 2, 0))
for degrees = 0, 150, 30 do
	local a, b = vaultPoint(degrees), vaultPoint(degrees + 30)
	local along = b - a
	local tilt = CFrame.new((a + b) / 2) * CFrame.Angles(0, 0, math.atan2(along.Y, along.X))
	glass(v(along.Magnitude, 0.3, 32), tilt)
	for index = 0, 4 do
		-- The two end ribs sit just inside the walls they lean on.
		local z = math.clamp(index * 8 - 16, -15.5, 15.5)
		-- Every second section is a little thinner, so overlapping ends don't flicker.
		local depth = if degrees % 60 == 0 then 1 else 0.9
		for _, turned in { CFrame.identity, CFrame.Angles(0, math.pi, 0) } do
			table.insert(pieces, {
				Name = "TunnelRib",
				Size = v(along.Magnitude + 0.4, depth, depth - 0.2),
				CFrame = turned * CFrame.new(0, 0, z) * tilt,
				Material = "Metal",
				Color = BRASS,
			})
		end
	end
end
for index = 0, 4 do
	local z = math.clamp(index * 8 - 16, -15.5, 15.5)
	both("TunnelRib", v(73.75, 2, z - 0.35), v(74.65, TUNNEL_SPRING, z + 0.35), "Metal", BRASS)
end

-- Spawn: a tall screen hides whoever arrives from all three doors
both("SpawnScreen", v(-20, 1, 98), v(20, ROOM_TOP, 100), "Marble", BRASS_TEAM, TIDE_TEAM)
for _, x in { -20, 18 } do
	both("SpawnScreen", v(x, 1, 100), v(x + 2, ROOM_TOP, 106), "Marble", BRASS_TEAM, TIDE_TEAM)
end
for _, x in { -10, 0, 10 } do
	for _, z in { 104, 109 } do
		-- Players face the nearer way around the screen, not the screen itself.
		-- The middle two look opposite ways, so a team doesn't leave as one.
		local side = if x == 0 then (if z == 104 then 1 else -1) else math.sign(x)
		local position, exit = v(x, 0.4, z), v(side * 24, 0.4, 109)
		table.insert(spawns, { Position = position, LookAt = exit, Team = "Brass" })
		table.insert(spawns, { Position = turn(position), LookAt = turn(exit), Team = "Tide" })
	end
end

-- Foyer: a painted screen in front of the spawn door, and cover on the way out
both("FoyerScreen", v(-9, 1, 74), v(9, 11, 76), "Marble", BRASS_TEAM, TIDE_TEAM)
for _, x in { -18, 14 } do
	both("Pillar", v(x, 1, 62), v(x + 4, ROOM_TOP, 66), "Marble", DARK)
end
both("Bench", v(-6, 1, 52), v(6, 4.5, 55), "WoodPlanks", WOOD)
-- Keeps a rifle from seeing through both foyers
both("Kiosk", v(-28, 1, 51), v(-17, 9, 54), "WoodPlanks", WOOD)
both("Bench", v(22, 1, 50), v(25, 4.5, 56), "WoodPlanks", WOOD)

-- Atrium: a flooded basin around a monument, with a balcony on each side
pitSteps(-12, 12, -20, 20)
table.insert(waters, { Low = v(-12, -4, -20), High = v(12, 0, 20) })
box("Monument", v(-4, -4, -4), v(4, 3, 4), "Marble", DARK)
box("Monument", v(-2.5, 3, -2.5), v(2.5, 20, 2.5), "Metal", BRASS)
both("Pillar", v(15, 1, 24), v(19, ATRIUM_TOP, 28), "Marble", DARK)
both("Pillar", v(-19, 1, 24), v(-15, ATRIUM_TOP, 28), "Marble", DARK)
both("Planter", v(-6, 1, 27), v(4, 4.5, 30), "Marble", DARK)
both("Balcony", v(22, 10, -12), v(30, 11, 12), "Marble", MARBLE)
for _, zone in { { -12, -3 }, { 3, 12 } } do
	both("Railing", v(22, 11, zone[1]), v(22.5, 14.5, zone[2]), "Metal", BRASS)
end
for step = 1, 10 do
	for _, side in { 1, -1 } do
		local a, b = side * (34 - step * 2), side * (32 - step * 2)
		both("Stair", v(22, 1, math.min(a, b)), v(30, 1 + step, math.max(a, b)), "Marble", MARBLE)
	end
end

-- Arcade: the first room has a ticket counter, the long one a row of kiosks
both("Counter", v(44, 1, 86), v(47, 4.5, 100), "Marble", DARK)
both("Kiosk", v(58, 1, 90), v(66, 9, 98), "WoodPlanks", WOOD)
both("Kiosk", v(50, 1, 52), v(58, 9, 62), "WoodPlanks", WOOD)
both("Kiosk", v(50, 1, 30), v(58, 9, 40), "WoodPlanks", WOOD)
both("Counter", v(38, 1, 44), v(45, 4.5, 47), "Marble", DARK)
both("Counter", v(63, 1, 44), v(70, 4.5, 47), "Marble", DARK)

-- Pump lane: machines, then a flooded trench with a dry way along one wall
both("Pump", v(-60, 1, 88), v(-50, 9, 98), "Metal", PUMP)
both("Crate", v(-44, 1, 104), v(-40, 4.5, 108), "WoodPlanks", WOOD)
pitSteps(-74, -34, 32, 56)
pitSteps(34, 74, -56, -32)
table.insert(waters, { Low = v(-74, -4, 32), High = v(-34, 0, 56) })
table.insert(waters, { Low = v(34, -4, -56), High = v(74, 0, -32) })
both("Walkway", v(-40, 0.25, 32), v(-34, 1, 56), "Metal", PUMP)
both("Pump", v(-60, -4, 41), v(-52, 8, 47), "Metal", PUMP)
both("Crate", v(-56, 1, 60), v(-52, 4.5, 64), "WoodPlanks", WOOD)
both("Crate", v(-52, 1, 23), v(-46, 4.5, 26), "WoodPlanks", WOOD)

-- Side rooms beside the atrium, where the two lanes meet
both("Pump", v(50, 1, -5), v(58, 9, 5), "Metal", PUMP)
both("Crate", v(38, 1, 6), v(42, 4.5, 10), "WoodPlanks", WOOD)
both("Crate", v(66, 1, -10), v(70, 4.5, -6), "WoodPlanks", WOOD)

lampsAt(ROOM_TOP, 30, {
	{ -16, 93 },
	{ 16, 93 },
	{ 0, 106 },
	{ -16, 56 },
	{ 16, 56 },
	{ 0, 79 },
	{ 54, 82 },
	{ 54, 104 },
	{ 44, 58 },
	{ 64, 58 },
	{ 44, 34 },
	{ 64, 34 },
	{ -54, 82 },
	{ -54, 104 },
	{ -44, 64 },
	{ -64, 64 },
	{ -54, 36 },
})
-- The vault is 17.4 studs up where these hang.
lampsAt(TUNNEL_SPRING + TUNNEL_RISE * math.sin(math.rad(60)), 30, { { 44, 0 }, { 64, 0 } })
lampsAt(ATRIUM_TOP, 34, { { -10, 34 }, { 10, 34 }, { 17, 12 }, { 17, -12 } })

return {
	Pieces = pieces,
	Lamps = lamps,
	Waters = waters,
	Spawns = spawns,
	-- The rooms where whoever arrives must stay out of the other team's sight.
	SpawnRoom = { Low = v(-30, 1, 88), High = v(30, ROOM_TOP, 112) },
	turn = turn,
}
