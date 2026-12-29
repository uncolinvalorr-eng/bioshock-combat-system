--!strict

const EnemyClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EnemySystem/SystemPackage/EnemyClientService"
)
const FootstepClientService = require("../SystemPackage/FootstepClientService")

const ENEMY_VOLUME = 0.8

local Module = {}

function Module:Start()
	const walkers: { [Model]: FootstepClientService.Walker } = {}
	EnemyClientService:ObserveEnemies(function(enemy)
		const humanoid = enemy:WaitForChild("Humanoid", 5)
		if humanoid and humanoid:IsA("Humanoid") and enemy.Parent then
			walkers[enemy] = FootstepClientService:TrackSteps(enemy, humanoid, ENEMY_VOLUME)
		end
	end, function(enemy)
		const walker = walkers[enemy]
		if walker then
			walkers[enemy] = nil
			FootstepClientService:StopSteps(walker)
		end
	end)
end

return Module
