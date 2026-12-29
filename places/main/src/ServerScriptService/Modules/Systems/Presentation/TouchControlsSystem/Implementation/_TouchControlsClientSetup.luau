--!strict

const DashClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/DashSystem/SystemPackage/DashClientService"
)
const GunClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/GunSystem/SystemPackage/GunClientService"
)
const PowerClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PowerSystem/SystemPackage/PowerClientService"
)
const SprintClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SprintSystem/SystemPackage/SprintClientService"
)
const TouchControlsClientService = require("../SystemPackage/TouchControlsClientService")

local Module = {}

-- Positions are the button's center, measured from the bottom right corner.
-- Roblox's jump button fills 25 to 95 across and 20 to 90 up.
function Module:Init()
	TouchControlsClientService:AddButton({
		Name = "Fire",
		Text = "FIRE",
		Size = 84,
		Center = Vector2.new(152, 66),
		Pressed = function()
			GunClientService:SetFiring(true)
		end,
		Released = function()
			GunClientService:SetFiring(false)
		end,
	})
	TouchControlsClientService:AddButton({
		Name = "Aim",
		Text = "AIM",
		Size = 60,
		Center = Vector2.new(60, 130),
		IsOn = GunClientService.IsAiming,
		Pressed = function()
			GunClientService:ToggleAim()
		end,
	})
	TouchControlsClientService:AddButton({
		Name = "Reload",
		Text = "RELOAD",
		Size = 70,
		Center = Vector2.new(134, 154),
		Pressed = function()
			GunClientService:Reload()
		end,
	})
	TouchControlsClientService:AddButton({
		Name = "Swap",
		Text = "SWAP",
		Size = 60,
		Center = Vector2.new(60, 204),
		Pressed = function()
			GunClientService:Cycle(1)
		end,
	})
	TouchControlsClientService:AddButton({
		Name = "Run",
		Text = "RUN",
		Size = 60,
		Center = Vector2.new(234, 54),
		IsOn = SprintClientService.IsSprintOn,
		Pressed = function()
			SprintClientService:ToggleSprint()
		end,
	})
	TouchControlsClientService:AddButton({
		Name = "Dash",
		Text = "DASH",
		Size = 60,
		Center = Vector2.new(215, 130),
		Pressed = function()
			DashClientService:Dash()
		end,
	})
	TouchControlsClientService:AddButton({
		Name = "Power",
		Text = PowerClientService.ShortTitle,
		Size = 60,
		Center = Vector2.new(200, 204),
		Pressed = function()
			PowerClientService:Cast()
		end,
	})
	TouchControlsClientService:AddButton({
		Name = "NextPower",
		Text = "POWER",
		Size = 60,
		Center = Vector2.new(268, 182),
		Pressed = function()
			PowerClientService:Cycle(1)
		end,
	})
end

return Module
