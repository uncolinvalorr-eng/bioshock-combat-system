--!strict

const AmbienceClientService = require("../SystemPackage/AmbienceClientService")

-- The recordings and their sources are in art/sounds.
const UNDERWATER_BED = "rbxassetid://104061535118660"
const DISTANT_BOOM = "rbxassetid://104636137778329"

local Module = {}

function Module:Init()
	AmbienceClientService:Configure({
		ZoneTag = "AmbienceZone",
		DefaultAmbience = "Halls",
		Ambiences = {
			Halls = {
				BedId = UNDERWATER_BED,
				BedSpeed = 1,
				Volume = 0.2,
				Reverb = Enum.ReverbType.StoneCorridor,
				OneShotIds = { DISTANT_BOOM },
			},
			Flooded = {
				BedId = UNDERWATER_BED,
				BedSpeed = 0.85,
				Volume = 0.25,
				Reverb = Enum.ReverbType.SewerPipe,
				OneShotIds = { DISTANT_BOOM },
			},
		},
	})
end

return Module
