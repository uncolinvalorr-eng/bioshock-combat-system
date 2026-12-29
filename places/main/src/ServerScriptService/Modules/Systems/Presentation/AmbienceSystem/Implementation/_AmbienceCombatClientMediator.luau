--!strict

const EnemyNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EnemySystem/SystemPackage/EnemyNetwork"
)
const GunClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/GunSystem/SystemPackage/GunClientService"
)
const AmbienceClientService = require("../SystemPackage/AmbienceClientService")

const CALM_TIME = 5
const CHECK_INTERVAL = 0.25

local Module = {}

function Module:Start()
	local lastHurtAt = -math.huge
	EnemyNetwork.PlayerHurt.OnClientEvent:Connect(function()
		lastHurtAt = os.clock()
	end)
	task.spawn(function()
		while true do
			const lastFightAt = math.max(lastHurtAt, GunClientService:GetLastShotTime())
			AmbienceClientService:SetQuiet(os.clock() - lastFightAt < CALM_TIME)
			task.wait(CHECK_INTERVAL)
		end
	end)
end

return Module
