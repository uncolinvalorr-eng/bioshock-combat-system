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

-- Roblox's jump button fills 25 to 95 across and 20 to 90 up from the bottom
-- right corner. The health bars end 224 from the left on a phone and 304 on a
-- tablet.
function Module:Init()
	TouchControlsClientService:AddButton({
		Name = "Fire",
		Text = "FIRE",
		Corner = "Thumb",
		Size = Vector2.new(84, 84),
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
		Corner = "Thumb",
		Size = Vector2.new(54, 54),
		Center = Vector2.new(60, 128),
		IsOn = GunClientService.IsAiming,
		IsShown = GunClientService.UsesAmmo,
		Pressed = function()
			GunClientService:ToggleAim()
		end,
	})
	TouchControlsClientService:AddButton({
		Name = "Reload",
		Text = "RELOAD",
		Corner = "TopRight",
		Size = Vector2.new(72, 44),
		Center = Vector2.new(180, 26),
		TabletCenter = Vector2.new(216, 44),
		IsShown = GunClientService.UsesAmmo,
		Pressed = function()
			GunClientService:Reload()
		end,
	})
	TouchControlsClientService:AddButton({
		Name = "Swap",
		Text = "SWAP",
		Corner = "TopRight",
		Size = Vector2.new(56, 44),
		Center = Vector2.new(252, 26),
		TabletCenter = Vector2.new(288, 44),
		Pressed = function()
			GunClientService:Cycle(1)
		end,
	})
	TouchControlsClientService:AddButton({
		Name = "Run",
		Text = "RUN",
		Corner = "TopLeft",
		Size = Vector2.new(56, 44),
		Center = Vector2.new(52, 90),
		TabletCenter = Vector2.new(52, 126),
		IsOn = SprintClientService.IsSprintOn,
		Pressed = function()
			SprintClientService:ToggleSprint()
		end,
	})
	TouchControlsClientService:AddButton({
		Name = "Dash",
		Text = "DASH",
		Corner = "Thumb",
		Size = Vector2.new(54, 54),
		Center = Vector2.new(198, 126),
		Cooldown = DashClientService.Cooldown,
		LastUsedAt = DashClientService.LastDashAt,
		Pressed = function()
			DashClientService:Dash()
		end,
	})
	TouchControlsClientService:AddButton({
		Name = "Power",
		Text = PowerClientService.ShortTitle,
		Corner = "Thumb",
		Size = Vector2.new(60, 60),
		Center = Vector2.new(128, 148),
		Pressed = function()
			PowerClientService:Cast()
		end,
	})
	TouchControlsClientService:AddButton({
		Name = "NextPower",
		Text = "NEXT",
		Corner = "TopLeft",
		Size = Vector2.new(56, 44),
		Center = Vector2.new(260, 26),
		TabletCenter = Vector2.new(340, 60),
		Pressed = function()
			PowerClientService:Cycle(1)
		end,
	})
end

return Module
