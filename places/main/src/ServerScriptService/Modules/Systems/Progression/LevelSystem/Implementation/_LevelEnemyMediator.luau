--!strict

const EnemyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EnemySystem/SystemPackage/EnemyServerService"
)
const LevelServerService = require("../SystemPackage/LevelServerService")

local Module = {}

function Module:Init()
	EnemyServerService:OnDefeated(function(player, enemy)
		-- Bosses give their animal instead of XP.
		if enemy.Mob then
			LevelServerService:AddXp(player, enemy.Mob.Stats.Xp)
		end
	end)
end

return Module
