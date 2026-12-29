--!strict

const GunClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/GunSystem/SystemPackage/GunClientService"
)
const SprintClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SprintSystem/SystemPackage/SprintClientService"
)
const DashClientService = require("../SystemPackage/DashClientService")

const STAMINA_COST = 25

local Module = {}

function Module:Init()
	DashClientService:SetCost(function(): boolean
		return SprintClientService:TrySpend(STAMINA_COST)
	end)
	GunClientService:SetLunge(function(): (number, number)
		return DashClientService:GetView()
	end)

	const sound = Instance.new("Sound")
	sound.Name = "Dash"
	sound.SoundId = "rbxasset://sounds/action_jump.mp3"
	sound.Volume = 0.25
	sound.PlaybackSpeed = 0.7
	DashClientService:SetSound(sound)
end

return Module
