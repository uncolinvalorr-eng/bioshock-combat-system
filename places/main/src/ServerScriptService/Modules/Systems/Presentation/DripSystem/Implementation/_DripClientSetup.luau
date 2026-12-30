--!strict

const SoundService = game:GetService("SoundService")

const DripClientService = require("../SystemPackage/DripClientService")

local Module = {}

function Module:Init()
	-- The recordings and their sources are in art/sounds.
	DripClientService:RegisterDripTag("Drip", {
		SoundIds = {
			"rbxassetid://121627064355178",
			"rbxassetid://103064918307262",
			"rbxassetid://100219135263425",
			"rbxassetid://101028003363704",
		},
		Volume = 0.12,
		SoundGroup = SoundService.Effects.Ambience,
	})
	DripClientService:RegisterJetTag("LeakJet", {
		SoundIds = { "rbxassetid://127257983401186" },
		Volume = 0.12,
		SoundGroup = SoundService.Effects.Ambience,
	})
end

return Module
