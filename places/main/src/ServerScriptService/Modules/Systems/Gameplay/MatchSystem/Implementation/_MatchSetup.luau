--!strict

const MatchServerService = require("../SystemPackage/MatchServerService")
const SpawnServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SpawnSystem/SystemPackage/SpawnServerService"
)

local Module = {}

function Module:Init()
	MatchServerService:Configure({
		Goal = 50,
		Length = 600,
		Break = 10,
		RespawnAll = function()
			SpawnServerService:RespawnAll()
		end,
	})
end

return Module
