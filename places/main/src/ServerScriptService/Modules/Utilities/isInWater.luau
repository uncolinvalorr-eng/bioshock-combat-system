--!strict

const CollectionService = game:GetService("CollectionService")

-- From the root part down to the feet.
const FEET = Vector3.new(0, -2.8, 0)

local function isInWater(root: BasePart): boolean
	const feet = root.Position + FEET
	for _, water in CollectionService:GetTagged("WaterVolume") do
		if water:IsA("BasePart") then
			const offset = water.CFrame:PointToObjectSpace(feet):Abs()
			const half = water.Size / 2
			if offset.X < half.X and offset.Y < half.Y and offset.Z < half.Z then
				return true
			end
		end
	end
	return false
end

return isInWater
