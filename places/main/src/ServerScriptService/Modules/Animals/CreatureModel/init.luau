--!strict

const templates = script:WaitForChild("CreatureModels")

const VARIANT_SHINE = 0.12

local Module = {}

--[[
	Switches a model made by build between its normal look and its rare one, as
	when a boss shows its variant.
]]
function Module.paint(model: Model, isVariant: boolean)
	const colorMap = model:GetAttribute(if isVariant then "VariantColorMap" else "ColorMap")
	for _, part in model:GetChildren() do
		if not part:IsA("MeshPart") then
			continue
		end
		part.TextureID = colorMap :: string
		part.Reflectance = if isVariant then VARIANT_SHINE else 0
		if part:GetAttribute("VariantOnly") then
			part.Transparency = if isVariant then 0 else 1
		end
	end
end

--[[
	Builds a creature around an invisible box, its PrimaryPart, that is the only
	part that collides. The box's bottom is the creature's feet.
]]
function Module.build(creatureName: string, isVariant: boolean): Model
	const template = templates:FindFirstChild(creatureName)
	if not template then
		error(`There is no model for {creatureName}`)
	end
	const model = template:Clone() :: Model
	-- Rojo's live sync leaves PrimaryPart empty, though a build keeps it.
	model.PrimaryPart = model:FindFirstChild("Root") :: BasePart
	if isVariant then
		Module.paint(model, true)
	end
	return model
end

return Module
