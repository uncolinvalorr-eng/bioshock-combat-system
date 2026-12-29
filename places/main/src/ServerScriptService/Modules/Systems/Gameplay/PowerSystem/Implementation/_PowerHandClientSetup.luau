--!strict
-- Shares the left hand between the gun and whichever power is selected.

const RunService = game:GetService("RunService")

const GunClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/GunSystem/SystemPackage/GunClientService"
)
const PowerClientService = require("../SystemPackage/PowerClientService")
const PowerTypes = require("../SystemPackage/PowerTypes")

local Module = {}

function Module:Init()
	PowerClientService:AddBlocker(function(): boolean
		return GunClientService:IsReloading()
	end)
	GunClientService:SetLeftHandPose(function(): (number, PowerTypes.ArmPose?)
		-- The gun needs both hands for these.
		if GunClientService:IsReloading() or GunClientService.IsAiming() then
			PowerClientService:Lower()
		end
		return PowerClientService:GetHandPose()
	end)
end

function Module:Start()
	local lastHand: BasePart? = nil
	RunService.PreRender:Connect(function()
		const hand = GunClientService:GetLeftHand()
		if hand and hand ~= lastHand then
			-- A new hand means the player just spawned.
			PowerClientService:Equip()
		end
		lastHand = hand
	end)
end

return Module
