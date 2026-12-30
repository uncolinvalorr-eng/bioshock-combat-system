--!strict

const SoundService = game:GetService("SoundService")

const GunCatalog = require("./GunCatalog")
const GunClientService = require("../SystemPackage/GunClientService")

local Module = {}

-- The recordings and their sources are in art/sounds.
local function newSound(id: string, volume: number): Sound
	const sound = Instance.new("Sound")
	sound.SoundId = id
	sound.Volume = volume
	sound.SoundGroup = SoundService.Effects
	return sound
end

function Module:Init()
	GunClientService:Configure({
		Guns = GunCatalog.Guns,
		First = GunCatalog.First,
		Sounds = {
			Blast = newSound("rbxassetid://115401790781329", 0.8),
			Click = newSound("rbxassetid://106924171770950", 0.2),
			Strike = newSound("rbxassetid://123680214028968", 0.3),
		},
	})
end

return Module
