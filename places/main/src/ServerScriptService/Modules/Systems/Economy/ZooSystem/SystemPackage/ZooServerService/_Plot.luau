--!strict

const AnimalCatalog = require("@game/ServerScriptService/Modules/Animals/AnimalCatalog")
const CreatureModel = require("@game/ServerScriptService/Modules/Animals/CreatureModel")

const PLOT_SIZE = Vector3.new(54, 0.6, 40)
const PEN_COLUMNS = 3
const PEN_ROWS = 2
const PEN_SPACING = 17
const PEN_SIZE = 14
const FENCE_HEIGHT = 1.6
const FENCE_THICKNESS = 0.5
const ANIMAL_SCALE = 0.75

export type OwnedAnimal = {
	Name: string,
	IsVariant: boolean,
}

export type Plot = {
	Folder: Folder,
	PenCenters: { Vector3 },
	Animals: Folder,
}

local function newPart(name: string, size: Vector3, position: Vector3, parent: Instance): Part
	const part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.Position = position
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function addSign(text: string, color: Color3, height: number, adornee: Instance)
	const billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(200, 30)
	billboard.StudsOffsetWorldSpace = Vector3.yAxis * height
	billboard.MaxDistance = 120
	const label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 18
	label.TextColor3 = color
	label.TextStrokeTransparency = 0.3
	label.Text = text
	label.Parent = billboard
	billboard.Parent = adornee
end

local function buildFence(center: Vector3, parent: Instance)
	const color = Color3.fromRGB(128, 92, 58)
	const reach = (PEN_SIZE - FENCE_THICKNESS) / 2
	const y = FENCE_HEIGHT / 2
	for _, side in { -1, 1 } do
		const acrossZ = newPart(
			"Fence",
			Vector3.new(PEN_SIZE, FENCE_HEIGHT, FENCE_THICKNESS),
			center + Vector3.new(0, y, side * reach),
			parent
		)
		const acrossX = newPart(
			"Fence",
			Vector3.new(FENCE_THICKNESS, FENCE_HEIGHT, PEN_SIZE - FENCE_THICKNESS * 2),
			center + Vector3.new(side * reach, y, 0),
			parent
		)
		for _, fence in { acrossZ, acrossX } do
			fence.Color = color
			fence.Material = Enum.Material.Wood
		end
	end
end

local Module = {}

function Module.build(ownerName: string, center: Vector3): Plot
	const folder = Instance.new("Folder")
	folder.Name = `{ownerName}'s base`

	const top = center + Vector3.yAxis * PLOT_SIZE.Y / 2
	const floor = newPart("Floor", PLOT_SIZE, center, folder)
	floor.Color = Color3.fromRGB(196, 176, 132)
	floor.Material = Enum.Material.Sand
	addSign(`{ownerName}'s base`, Color3.new(1, 1, 1), 9, floor)

	const penCenters: { Vector3 } = {}
	for row = 1, PEN_ROWS do
		for column = 1, PEN_COLUMNS do
			const x = (column - (PEN_COLUMNS + 1) / 2) * PEN_SPACING
			const z = (row - (PEN_ROWS + 1) / 2) * PEN_SPACING
			const penCenter = top + Vector3.new(x, 0, z)
			buildFence(penCenter, folder)
			table.insert(penCenters, penCenter)
		end
	end

	const animals = Instance.new("Folder")
	animals.Name = "Animals"
	animals.Parent = folder
	folder.Parent = workspace
	return { Folder = folder, PenCenters = penCenters, Animals = animals }
end

--[[
	Shows the animals in order, one to a pen. Any past the last pen aren't shown.
]]
function Module.showAnimals(plot: Plot, owned: { OwnedAnimal })
	plot.Animals:ClearAllChildren()
	for index, center in plot.PenCenters do
		const animal = owned[index]
		if not animal then
			break
		end
		const look = AnimalCatalog.getLook(animal.Name, animal.IsVariant)
		const model = CreatureModel.build(animal.Name, animal.IsVariant)
		model:ScaleTo(ANIMAL_SCALE)
		const root = model.PrimaryPart :: BasePart
		root.Anchored = true
		-- Turned to face the camera, which looks from +Z.
		model:PivotTo(
			CFrame.new(center + Vector3.yAxis * root.Size.Y / 2)
				* CFrame.Angles(0, math.pi * 0.8, 0)
		)
		addSign(
			`{look.DisplayName}  +${look.Income}/s`,
			if animal.IsVariant then Color3.fromRGB(255, 214, 80) else Color3.new(1, 1, 1),
			5,
			root
		)
		model.Parent = plot.Animals
	end
end

return Module
