--!strict

const AbilityCatalog = require("../SystemPackage/AbilityCatalog")
const CombatServerService = require("../SystemPackage/CombatServerService")
const HudServerService = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/HudSystem/SystemPackage/HudServerService"
)
const LevelServerService = require(
	"@game/ServerScriptService/Modules/Systems/Progression/LevelSystem/SystemPackage/LevelServerService"
)

local Module = {}

function Module:Init()
	CombatServerService:SetLevelGetter(function(player: Player): number
		return LevelServerService:GetLevel(player)
	end)
	LevelServerService:OnLevelUp(function(player: Player, level: number)
		local text = `Level {level}!`
		for _, ability in AbilityCatalog.getUnlockedAt(level) do
			text ..= ` You unlocked {ability.DisplayName}.`
		end
		HudServerService:Notify(player, text)
	end)
end

return Module
