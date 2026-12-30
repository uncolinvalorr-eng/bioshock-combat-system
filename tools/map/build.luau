--!strict

-- Builds places/main/src/Workspace/Map.rbxm from the layout (arena.luau), what
-- happened to it (dressing.luau), and the view outside (city.luau). Run it from the
-- repo root after changing any of them: lune run tools/map/build
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local Arena = require("./arena")
local City = require("./city")
local Dressing = require("./dressing")

local CFrame = roblox.CFrame
local Color3 = roblox.Color3
local Vector3 = roblox.Vector3

local OUTPUT = "places/main/src/Workspace/Map.rbxm"
local LAMP_COLOR = Color3.fromRGB(255, 244, 224)
-- Terrain water slopes down at its edges. Reaching this far into the walls and
-- floor around a pit hides the slope.
local WATER_MARGIN = Vector3.new(8, 0, 8)
-- City detail the Phone graphics setting leaves out. The towers, their windows, and
-- the walkways stay, so the view keeps its shape.
local CITY_DETAIL = { Kelp = true, Rock = true, TowerFin = true, WalkwayRib = true }
-- The project file gives the teams the same colors.
local TEAM_COLORS = {
	Brass = roblox.BrickColor.new("Bright orange"),
	Tide = roblox.BrickColor.new("Bright bluish green"),
}

local map = roblox.Instance.new("Folder")
map.Name = "Map"

local function toColor(rgb: { number }): Color3
	return Color3.fromRGB(rgb[1], rgb[2], rgb[3])
end

-- Clients keep the whole city loaded, or far towers would come and go.
local city = roblox.Instance.new("Model")
city.Name = "City"
city.ModelStreamingMode = roblox.Enum.ModelStreamingMode.Persistent
city.Parent = map

local function addText(part: Part, text: string, color: Color3)
	local gui = roblox.Instance.new("SurfaceGui")
	gui.Face = roblox.Enum.NormalId.Front
	gui.SizingMode = roblox.Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	-- Lit by the room, so signs don't glow in the dark.
	gui.LightInfluence = 1
	gui.MaxDistance = 120
	local label = roblox.Instance.new("TextLabel")
	label.Size = roblox.UDim2.fromScale(0.92, 0.8)
	label.Position = roblox.UDim2.fromScale(0.04, 0.1)
	label.BackgroundTransparency = 1
	label.FontFace = roblox.Font.fromEnum(
		if part.Name == "Graffiti"
			then roblox.Enum.Font.PermanentMarker
			else roblox.Enum.Font.Bodoni
	)
	label.Text = text
	label.TextColor3 = color
	label.TextScaled = true
	label.Parent = gui
	gui.Parent = part
end

local function buildPieces(pieces: { Arena.Piece }, parent: Instance)
	for _, piece in pieces do
		local part = roblox.Instance.new("Part")
		part.Name = piece.Name
		part.Anchored = true
		part.Size = piece.Size
		part.CFrame = piece.CFrame
		part.Material = (roblox.Enum.Material :: any)[piece.Material]
		part.Color = toColor(piece.Color)
		part.Transparency = piece.Transparency or 0
		if piece.Shape == "Cylinder" then
			part.Shape = roblox.Enum.PartType.Cylinder
		elseif piece.Shape == "Puddle" then
			local mesh = roblox.Instance.new("SpecialMesh")
			mesh.MeshType = roblox.Enum.MeshType.Sphere
			mesh.Parent = part
		end
		if piece.IsScenery then
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
		end
		if piece.Text then
			addText(part, piece.Text, toColor(piece.TextColor :: { number }))
		end
		if piece.Material == "Metal" and piece.Color[1] == 140 then
			part.Material = roblox.Enum.Material.Foil
		end
		if piece.Material == "Neon" or piece.Transparency then
			part.CastShadow = false
		end
		if parent == city and CITY_DETAIL[piece.Name] then
			part:AddTag("FullGraphicsOnly")
		end
		part.Parent = parent
	end
end

local function anchorAt(name: string, cframe: CFrame): Part
	local part = roblox.Instance.new("Part")
	part.Name = name
	part.Size = Vector3.one * 0.2
	part.CFrame = cframe
	part.Anchored = true
	part.Transparency = 1
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = map
	return part
end

local function pointLight(parent: Instance, brightness: number, range: number): PointLight
	local light = roblox.Instance.new("PointLight")
	light.Brightness = brightness
	light.Range = range
	light.Color = LAMP_COLOR
	light.Parent = parent
	return light
end

-- The corridor lamp from lighting/indoors.md, with a longer reach for wide rooms.
-- No shadows: the map has too many lamps for them.
local function buildLamp(lamp: Arena.Lamp)
	local holder = anchorAt("LampLight", CFrame.new(lamp.Position - Vector3.yAxis * 0.15))
	local low = roblox.Instance.new("Attachment")
	low.Position = -Vector3.yAxis
	low.Parent = holder
	-- The long light stays on phones: it's the one that shows other players.
	pointLight(low, 0.8, 10):AddTag("FullGraphicsOnly")
	pointLight(low, 0.6, lamp.Range)

	local spot = roblox.Instance.new("SpotLight")
	spot.Brightness = 2
	spot.Range = 14
	spot.Angle = 90
	spot.Face = roblox.Enum.NormalId.Bottom
	spot.Color = LAMP_COLOR
	spot.Parent = holder
	spot:AddTag("FullGraphicsOnly")
end

-- The game fills these with terrain water, which a model file can't hold.
local function buildWater(low: Vector3, high: Vector3)
	local center = (low + high) / 2
	local water = anchorAt("Water", CFrame.new(center))
	water.Size = high - low + WATER_MARGIN
	water:AddTag("WaterVolume")

	local flooded = anchorAt("FloodedZone", CFrame.new(center + Vector3.yAxis * 7))
	flooded.Size = Vector3.new(high.X - low.X, 18, high.Z - low.Z)
	flooded:SetAttribute("Ambience", "Flooded")
	flooded:AddTag("AmbienceZone")
end

local function buildSpawn(spot: Arena.Spawn)
	local spawnPoint = roblox.Instance.new("SpawnLocation")
	spawnPoint.Name = `{spot.Team}Spawn`
	spawnPoint.Size = Vector3.new(4, 1, 4)
	-- Lune's CFrame.lookAt gives a mirrored direction, so the turn is worked out here.
	local look = spot.LookAt - spot.Position
	spawnPoint.CFrame = CFrame.new(spot.Position)
		* CFrame.Angles(0, math.atan2(-look.X, -look.Z), 0)
	spawnPoint.Anchored = true
	spawnPoint.Neutral = false
	spawnPoint.TeamColor = TEAM_COLORS[spot.Team]
	-- The spawn shield's sparkles fill a first-person view.
	spawnPoint.Duration = 0
	spawnPoint.Transparency = 1
	spawnPoint.CanCollide = false
	spawnPoint.CanQuery = false
	spawnPoint.Parent = map
end

-- A soft smoke picture that ships with Roblox, so nothing has to be uploaded.
local function buildStain(stain: Dressing.Stain)
	local part = anchorAt("Stain", stain.CFrame)
	part.Size = Vector3.new(stain.Width, stain.Height, 0.05)
	local decal = roblox.Instance.new("Decal")
	decal.Face = roblox.Enum.NormalId.Front
	decal.Texture = "rbxasset://textures/particles/smoke_main.dds"
	decal.Color3 = toColor(stain.Color)
	decal.Transparency = stain.Transparency
	decal:AddTag("FullGraphicsOnly")
	decal.Parent = part
end

buildPieces(Arena.Pieces, map)
buildPieces(Dressing.Pieces, map)
buildPieces(City.Pieces, city)
for _, stain in Dressing.Stains do
	buildStain(stain)
end
for _, leak in Dressing.Leaks do
	anchorAt("Leak", leak.CFrame):AddTag(if leak.Kind == "Jet" then "LeakJet" else "Drip")
end
for _, lamp in Arena.Lamps do
	buildLamp(lamp)
end
for _, water in Arena.Waters do
	buildWater(water.Low, water.High)
end
for _, spot in Arena.Spawns do
	buildSpawn(spot)
end
anchorAt("MenuFocus", CFrame.new(0, 6, 20)):AddTag("MenuFocus")

fs.writeFile(OUTPUT, roblox.serializeModel({ map }))
print(`Wrote {#map:GetDescendants()} instances to {OUTPUT}`)
