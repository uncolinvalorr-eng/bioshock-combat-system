--!strict

const CollectionService = game:GetService("CollectionService")
const UserInputService = game:GetService("UserInputService")

export type GraphicsPreset = "Phone" | "Full"

type Applier = (instance: Instance, isFull: boolean) -> ()

local Module = {}

local appliersByTag: { [string]: Applier } = {}

-- A phone or tablet with a gamepad still has a touch screen and no mouse. PreferredInput would
-- report it as a gamepad and give it the console's graphics.
local preset: GraphicsPreset = if UserInputService.TouchEnabled
		and not UserInputService.MouseEnabled
	then "Phone"
	else "Full"

-- The casts to any are needed because Luau rejects writing a property on a union
-- of classes, even when every class has it.
local function applyVisibility(instance: Instance, isFull: boolean)
	if
		instance:IsA("Light")
		or instance:IsA("Beam")
		or instance:IsA("ParticleEmitter")
		or instance:IsA("Trail")
		or instance:IsA("PostEffect")
	then
		(instance :: any).Enabled = isFull
	elseif instance:IsA("BasePart") or instance:IsA("Decal") then
		(instance :: any).LocalTransparencyModifier = if isFull then 0 else 1
	else
		warn(
			`Graphics tag on {instance:GetFullName()} does nothing: {instance.ClassName} has no visibility to change`
		)
	end
end

local function applyShadows(instance: Instance, isFull: boolean)
	if instance:IsA("Light") then
		instance.Shadows = isFull
	elseif instance:IsA("BasePart") then
		instance.CastShadow = isFull
	else
		warn(
			`Graphics tag on {instance:GetFullName()} does nothing: {instance.ClassName} casts no shadow`
		)
	end
end

local function registerTag(tag: string, applier: Applier)
	if appliersByTag[tag] then
		error(`Graphics tag "{tag}" is already registered`)
	end
	appliersByTag[tag] = applier

	-- Also covers parts of the map that stream in later.
	CollectionService:GetInstanceAddedSignal(tag):Connect(function(instance)
		applier(instance, preset == "Full")
	end)
	for _, instance in CollectionService:GetTagged(tag) do
		applier(instance, preset == "Full")
	end
end

--[[
	Shows instances with this tag only on the Full preset. Each one must be on in
	Studio, and no other script may switch it, because the preset sets its state.
]]
function Module:RegisterFullOnlyTag(tag: string)
	registerTag(tag, applyVisibility)
end

--[[
	Lets lights and parts with this tag cast shadows only on the Full preset. They
	stay visible on Phone.
]]
function Module:RegisterFullShadowsTag(tag: string)
	registerTag(tag, applyShadows)
end

function Module:GetPreset(): GraphicsPreset
	return preset
end

--[[
	Replaces the preset picked from the device, for a graphics setting the player
	can change.
]]
function Module:SetPreset(newPreset: GraphicsPreset)
	if newPreset == preset then
		return
	end
	preset = newPreset

	for tag, applier in appliersByTag do
		for _, instance in CollectionService:GetTagged(tag) do
			applier(instance, preset == "Full")
		end
	end
end

return Module
