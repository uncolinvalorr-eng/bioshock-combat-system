--!strict

const EnemyClientService = require("../SystemPackage/EnemyClientService")

local Module = {}

function Module:Init()
	const sound = Instance.new("Sound")
	sound.Name = "Notice"
	sound.SoundId = "rbxasset://sounds/ouch.ogg"
	sound.Volume = 0.6
	-- Low enough to sound like a grunt.
	sound.PlaybackSpeed = 0.55
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 8
	sound.RollOffMaxDistance = 60
	EnemyClientService:SetNoticeSound(sound)
end

return Module
