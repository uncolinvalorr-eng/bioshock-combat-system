--!strict

const AmbienceClientService = require("../SystemPackage/AmbienceClientService")

-- Roblox's own sounds stand in until the real recordings are chosen. Slowed down,
-- they pass for wind and water.
const DISTANT_BOOM = "rbxasset://sounds/impact_explosion_03.mp3"
const BED_SPEED = 0.36

local Module = {}

function Module:Init()
	AmbienceClientService:Configure({
		ZoneTag = "AmbienceZone",
		DefaultAmbience = "Halls",
		Ambiences = {
			Halls = {
				BedId = "rbxasset://sounds/action_falling.ogg",
				BedSpeed = BED_SPEED,
				Volume = 0.25,
				Reverb = Enum.ReverbType.StoneCorridor,
				OneShotIds = { DISTANT_BOOM },
			},
			Flooded = {
				BedId = "rbxasset://sounds/action_swim.mp3",
				BedSpeed = BED_SPEED,
				Volume = 0.3,
				Reverb = Enum.ReverbType.SewerPipe,
				OneShotIds = { DISTANT_BOOM },
			},
		},
	})
end

return Module
