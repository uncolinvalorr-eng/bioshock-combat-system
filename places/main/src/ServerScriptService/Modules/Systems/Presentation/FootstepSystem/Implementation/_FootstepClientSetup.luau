--!strict

const FootstepClientService = require("../SystemPackage/FootstepClientService")

local Module = {}

function Module:Init()
	-- Roblox's own sounds stand in until the real recordings are chosen.
	FootstepClientService:SetStepSounds({
		Stone = { "rbxasset://sounds/action_jump_land.mp3" },
		Water = { "rbxasset://sounds/impact_water.mp3" },
	})
end

return Module
