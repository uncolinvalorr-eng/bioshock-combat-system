--!strict

const SoundService = game:GetService("SoundService")

const DripClientService = require("../SystemPackage/DripClientService")

local Module = {}

function Module:Init()
	DripClientService:RegisterDripTag("Drip", {
		SoundId = "rbxasset://sounds/impact_water.mp3",
		Volume = 0.12,
		SoundGroup = SoundService.Effects.Ambience,
	})
end

return Module
