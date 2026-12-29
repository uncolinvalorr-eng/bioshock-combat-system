--!strict

const SoundService = game:GetService("SoundService")

const GunCatalog = require("./GunCatalog")
const GunClientService = require("../SystemPackage/GunClientService")

local Module = {}

-- Roblox's own sounds stand in until the real recordings are chosen.
local function newSound(id: string, volume: number, speed: number): Sound
	const sound = Instance.new("Sound")
	sound.SoundId = id
	sound.Volume = volume
	sound.PlaybackSpeed = speed
	sound.SoundGroup = SoundService.Effects
	return sound
end

function Module:Init()
	GunClientService:Configure({
		Guns = GunCatalog.Guns,
		First = GunCatalog.First,
		Sounds = {
			Shot = newSound("rbxasset://sounds/impact_explosion_03.mp3", 0.25, 2.6),
			Blast = newSound("rbxasset://sounds/impact_explosion_03.mp3", 0.8, 0.9),
			Click = newSound("rbxasset://sounds/action_footsteps_plastic.mp3", 0.5, 1.8),
		},
	})
end

return Module
