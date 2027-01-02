--!strict

const AreaLayout = require("./_AreaLayout")

const FLOOR_THICKNESS = 4
const WALL_HEIGHT = 8
const WALL_THICKNESS = 6

const GROUND = Color3.fromRGB(86, 104, 66)
const STONE = Color3.fromRGB(104, 102, 98)

local function newPart(name: string, size: Vector3, parent: Instance): Part
	const part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local Module = {}

--[[
	A flat pad that players walk onto, with its name floating above it.
]]
function Module.buildPad(text: string, color: Color3, position: Vector3, parent: Instance): Part
	const pad = newPart("Pad", Vector3.new(0.4, 12, 12), parent)
	pad.Shape = Enum.PartType.Cylinder
	pad.CFrame = CFrame.new(position + Vector3.yAxis * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
	pad.CanCollide = false
	pad.Color = color
	pad.Material = Enum.Material.Neon

	const billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(180, 40)
	billboard.StudsOffsetWorldSpace = Vector3.yAxis * 6
	billboard.MaxDistance = 150
	const label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 22
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.3
	label.Text = text
	label.Parent = billboard
	billboard.Parent = pad
	return pad
end

function Module.buildGround(
	origin: Vector3,
	size: number,
	layout: AreaLayout.Layout,
	random: Random
): Folder
	const folder = Instance.new("Folder")
	folder.Name = "Area"

	const floor = newPart("Floor", Vector3.new(size, FLOOR_THICKNESS, size), folder)
	floor.Position = origin - Vector3.yAxis * FLOOR_THICKNESS / 2
	floor.Color = GROUND
	floor.Material = Enum.Material.Grass

	-- Walls stand outside the floor, and the pair along X covers the corners.
	const wallOffset = size / 2 + WALL_THICKNESS / 2
	const longWall = Vector3.new(size + WALL_THICKNESS * 2, WALL_HEIGHT, WALL_THICKNESS)
	const shortWall = Vector3.new(WALL_THICKNESS, WALL_HEIGHT, size)
	for _, side in { -1, 1 } do
		const acrossZ = newPart("Wall", longWall, folder)
		acrossZ.Position = origin + Vector3.new(0, WALL_HEIGHT / 2, side * wallOffset)
		const acrossX = newPart("Wall", shortWall, folder)
		acrossX.Position = origin + Vector3.new(side * wallOffset, WALL_HEIGHT / 2, 0)
		for _, wall in { acrossZ, acrossX } do
			wall.Color = STONE
			wall.Material = Enum.Material.Slate
		end
	end

	-- Round rocks, so a crowd slides around them without any pathfinding.
	for _, position in layout.Rocks do
		const width = random:NextNumber(6, 11)
		const height = random:NextNumber(4, 7)
		const rock = newPart("Rock", Vector3.new(height, width, width), folder)
		rock.Shape = Enum.PartType.Cylinder
		rock.CFrame = CFrame.new(origin + position + Vector3.yAxis * (height / 2 - 0.5))
			* CFrame.Angles(0, 0, math.pi / 2)
		rock.Color = STONE
		rock.Material = Enum.Material.Slate
	end

	return folder
end

return Module
