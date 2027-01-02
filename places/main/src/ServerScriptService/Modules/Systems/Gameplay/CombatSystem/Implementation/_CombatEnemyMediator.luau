--!strict

const CombatServerService = require("../SystemPackage/CombatServerService")
const EnemyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EnemySystem/SystemPackage/EnemyServerService"
)

-- A little health for each kill, so fighting a pack beats running from it.
const HEAL_PER_KILL = 3

local Module = {}

function Module:Init()
	CombatServerService:SetStrikeHandler(function(player, strike)
		return EnemyServerService:Strike(player, strike)
	end)
	EnemyServerService:OnDefeated(function(player: Player)
		const character = player.Character
		const humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			humanoid.Health = math.min(humanoid.Health + HEAL_PER_KILL, humanoid.MaxHealth)
		end
	end)
end

return Module
