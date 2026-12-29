--!strict

const GunClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/GunSystem/SystemPackage/GunClientService"
)
const FootstepClientService = require("../SystemPackage/FootstepClientService")

local Module = {}

function Module:Init()
	GunClientService:SetBob(function(deltaTime)
		return FootstepClientService:GetBob(deltaTime)
	end)
end

return Module
