--!strict

const EnemyClientService = require("../SystemPackage/EnemyClientService")

local Module = {}

function Module:Init()
	const sound = Instance.new("Sound")
	sound.Name = "Notice"
	sound.SoundId = "rbxassetid://115189161031603"
	sound.Volume = 0.6
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 8
	sound.RollOffMaxDistance = 60
	EnemyClientService:SetNoticeSound(sound)
end

return Module
