--!strict

-- Builds places/main/src/Workspace/Map.rbxm from hall.luau. Run it from the repo
-- root after changing the hall: lune run tools/map/build
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local Hall = require("./hall")

local CFrame = roblox.CFrame
local Color3 = roblox.Color3
local ColorSequence = roblox.ColorSequence
local NumberRange = roblox.NumberRange
local NumberSequence = roblox.NumberSequence
local Vector2 = roblox.Vector2
local Vector3 = roblox.Vector3

local OUTPUT = "places/main/src/Workspace/Map.rbxm"
local LAMP_COLOR = Color3.fromRGB(255, 244, 224)
local WATER = { Position = Vector3.new(0, -2, -40), Size = Vector3.new(24, 4, 16) }
-- Farther from the spawn point than an enemy can see (26 studs), so nobody is
-- attacked on arrival.
local ENEMY_SPAWNS = {
	{ Position = Vector3.new(-6, 1, -30), Patrol = 0 },
	{ Position = Vector3.new(0, 1, -54), Patrol = 7 },
	{ Position = Vector3.new(6, 1, -61), Patrol = 0 },
}

local map = roblox.Instance.new("Folder")
map.Name = "Map"

local function toColor(rgb: { number }): Color3
	return Color3.fromRGB(rgb[1], rgb[2], rgb[3])
end

local function buildHall()
	for _, piece in Hall.Pieces do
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
		end
		if piece.Material == "Metal" and piece.Color[1] == 140 then
			part.Material = roblox.Enum.Material.Foil
		end
		if piece.Loose then
			part.CanCollide = false
		end
		if piece.Stain then
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			local decal = roblox.Instance.new("Decal")
			decal.Texture = "rbxasset://textures/particles/smoke_main.dds"
			decal.Color3 = toColor(piece.Color)
			decal.Face = (roblox.Enum.NormalId :: any)[piece.Stain]
			decal.Parent = part
		end
		if piece.Name == "Puddle" then
			part.CanCollide = false
			part:SetAttribute("StepSound", "Water")
			part.CastShadow = false
			-- A flattened ball meets the floor with a thin, rounded edge.
			local mesh = roblox.Instance.new("SpecialMesh")
			mesh.MeshType = roblox.Enum.MeshType.Sphere
			mesh.Parent = part
		elseif piece.Name == "WindowGlass" or piece.Material == "Neon" then
			part.CastShadow = false
		end
		part.Parent = map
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

-- The corridor lamp from lighting.md, in its exact numbers.
local function buildLamp(position: Vector3)
	local holder = anchorAt("LampLight", CFrame.new(position - Vector3.yAxis * 0.15))
	local low = roblox.Instance.new("Attachment")
	low.Position = -Vector3.yAxis
	low.Parent = holder
	-- The long light stays on phones: it's the one that shows enemies.
	pointLight(low, 0.8, 10):AddTag("FullGraphicsOnly")
	pointLight(low, 0.4, 22)

	local spot = roblox.Instance.new("SpotLight")
	spot.Brightness = 2
	spot.Range = 14
	spot.Angle = 90
	spot.Face = roblox.Enum.NormalId.Bottom
	spot.Shadows = true
	spot.Color = LAMP_COLOR
	spot.Parent = holder

	local dust = roblox.Instance.new("ParticleEmitter")
	dust.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	dust.Size = NumberSequence.new(0.05)
	dust.Rate = 6
	dust.Lifetime = NumberRange.new(6, 10)
	dust.Speed = NumberRange.new(0.1, 0.4)
	dust.SpreadAngle = Vector2.new(180, 180)
	dust.LightInfluence = 1
	dust.Parent = low
	dust:AddTag("FullGraphicsOnly")
end

local function buildSeaLight()
	for _, z in { -22, -10 } do
		local holder =
			anchorAt("SeaLight", CFrame.lookAt(Vector3.new(24, 16, z), Vector3.new(0, 1, z - 2)))
		local spot = roblox.Instance.new("SpotLight")
		spot.Face = roblox.Enum.NormalId.Front
		spot.Brightness = 3
		spot.Range = 45
		spot.Angle = 60
		spot.Shadows = true
		spot.Color = Color3.fromRGB(110, 200, 195)
		spot.Parent = holder
		spot:AddTag(if z == -10 then "FullGraphicsOnly" else "FullGraphicsShadows")
	end
end

local function buildDrip(position: Vector3)
	local drip = roblox.Instance.new("ParticleEmitter")
	drip.Texture = "rbxasset://textures/particles/smoke_main.dds"
	drip.Color = ColorSequence.new(Color3.fromRGB(170, 190, 190))
	drip.Size = NumberSequence.new(0.08)
	drip.Squash = NumberSequence.new(1.5)
	drip.Transparency = NumberSequence.new(0.3)
	drip.Rate = 1.5
	drip.Speed = NumberRange.new(0)
	drip.Acceleration = Vector3.new(0, -40, 0)
	-- Falls 13.5 studs, down to the water.
	drip.Lifetime = NumberRange.new(math.sqrt(2 * 13.5 / 40))
	drip.LightInfluence = 1
	drip.Parent = anchorAt("Drip", CFrame.new(position))
end

-- Lights the flooded room from below, as if the water glows. It has no shadows, so
-- it stays on phones.
local function buildPoolLight()
	local spot = roblox.Instance.new("SpotLight")
	spot.Face = roblox.Enum.NormalId.Top
	spot.Brightness = 3
	spot.Range = 26
	spot.Angle = 130
	spot.Color = Color3.fromRGB(110, 210, 200)
	spot.Parent = anchorAt("PoolLight", CFrame.new(0, -3.5, -40))
end

buildHall()
for _, position in Hall.Lamps do
	buildLamp(position)
end
for _, position in Hall.Lanterns do
	local holder = anchorAt("LanternLight", CFrame.new(position))
	pointLight(holder, 0.6, 12):AddTag("FullGraphicsOnly")
end
buildSeaLight()
buildPoolLight()
buildDrip(Vector3.new(-11.2, 13.5, -36))
buildDrip(Vector3.new(-11.2, 13.5, -44))

-- The game fills this with terrain water, which a model file can't hold.
local water = anchorAt("Water", CFrame.new(WATER.Position))
water.Size = WATER.Size
water:AddTag("WaterVolume")

local flooded = anchorAt("FloodedZone", CFrame.new(0, 5, -40))
flooded.Size = Vector3.new(24, 18, 16)
flooded:SetAttribute("Ambience", "Flooded")
flooded:AddTag("AmbienceZone")

anchorAt("MenuFocus", CFrame.new(0, 6, -12)):AddTag("MenuFocus")

for _, spot in ENEMY_SPAWNS do
	local spawnPart = anchorAt("EnemySpawn", CFrame.new(spot.Position))
	spawnPart:SetAttribute("Patrol", spot.Patrol)
	spawnPart:AddTag("EnemySpawn")
end

local spawnPoint = roblox.Instance.new("SpawnLocation")
spawnPoint.Size = Vector3.new(6, 1, 6)
spawnPoint.CFrame = CFrame.new(0, 0.4, 0)
spawnPoint.Anchored = true
-- The spawn shield's sparkles fill a first-person view.
spawnPoint.Duration = 0
spawnPoint.Transparency = 1
spawnPoint.CanCollide = false
spawnPoint.CanQuery = false
spawnPoint.Parent = map

fs.writeFile(OUTPUT, roblox.serializeModel({ map }))
print(`Wrote {#map:GetDescendants()} instances to {OUTPUT}`)
