--!strict

const AnimalCatalog = require("@game/ServerScriptService/Modules/Animals/AnimalCatalog")
const EnemyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EnemySystem/SystemPackage/EnemyServerService"
)
const HudServerService = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/HudSystem/SystemPackage/HudServerService"
)
const ZooServerService = require("../SystemPackage/ZooServerService")

local Module = {}

function Module:Init()
	EnemyServerService:OnDefeated(function(player, enemy)
		const boss = enemy.Boss
		if not boss then
			return
		end
		const look = AnimalCatalog.getLook(enemy.Name, boss.IsRevealed)
		ZooServerService:AddAnimal(player, enemy.Name, boss.IsRevealed)
		HudServerService:Notify(
			player,
			`{look.DisplayName} now lives at your base! Take the blue pad home.`
		)
	end)
end

return Module
