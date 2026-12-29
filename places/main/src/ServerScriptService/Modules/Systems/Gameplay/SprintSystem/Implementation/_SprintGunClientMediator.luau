--!strict

const GunClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/GunSystem/SystemPackage/GunClientService"
)
const SprintClientService = require("../SystemPackage/SprintClientService")

local Module = {}

function Module:Init()
	SprintClientService:AddBlocker(function()
		return GunClientService.IsAiming()
	end)
end

return Module
