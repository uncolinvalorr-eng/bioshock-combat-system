--!strict

const CollectionService = game:GetService("CollectionService")

local Module = {}

--[[
	Fills each block-shaped part with this tag with terrain water. Terrain can't be
	kept in a model file, so the map holds these parts instead.
]]
function Module:RegisterWaterTag(tag: string)
	local function fill(instance: Instance)
		if instance:IsA("BasePart") then
			workspace.Terrain:FillBlock(instance.CFrame, instance.Size, Enum.Material.Water)
		end
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(fill)
	for _, instance in CollectionService:GetTagged(tag) do
		fill(instance)
	end
end

return Module
