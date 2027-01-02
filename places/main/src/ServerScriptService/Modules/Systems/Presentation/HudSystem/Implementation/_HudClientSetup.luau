--!strict

const AbilityCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CombatSystem/SystemPackage/AbilityCatalog"
)
const CombatClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CombatSystem/SystemPackage/CombatClientService"
)
const HudClientService = require("../SystemPackage/HudClientService")

local Module = {}

function Module:Init()
	const basic = AbilityCatalog.get("Basic")
	const slam = AbilityCatalog.get("Slam")
	HudClientService:AddAction({
		Name = "Attack",
		Text = "ATTACK",
		Key = "Click",
		Size = 92,
		TouchCenter = Vector2.new(72, 72),
		UnlockLevel = basic.UnlockLevel,
		Cooldown = basic.Cooldown,
		LastUsedAt = CombatClientService:GetLastUsedAt("Basic"),
		Pressed = function()
			CombatClientService:SetAttacking(true)
		end,
		Released = function()
			CombatClientService:SetAttacking(false)
		end,
	})
	HudClientService:AddAction({
		Name = "Slam",
		Text = "SLAM",
		Key = "E",
		Size = 66,
		TouchCenter = Vector2.new(70, 164),
		DesktopCenter = Vector2.new(-40, 50),
		UnlockLevel = slam.UnlockLevel,
		Cooldown = slam.Cooldown,
		LastUsedAt = CombatClientService:GetLastUsedAt("Slam"),
		Pressed = function()
			CombatClientService:UseSlam()
		end,
	})
	HudClientService:AddAction({
		Name = "Dash",
		Text = "DASH",
		Key = "Space",
		Size = 66,
		TouchCenter = Vector2.new(164, 60),
		DesktopCenter = Vector2.new(40, 50),
		UnlockLevel = 1,
		Cooldown = CombatClientService.DashCooldown,
		LastUsedAt = CombatClientService:GetLastUsedAt("Dash"),
		Pressed = function()
			CombatClientService:Dash()
		end,
	})
end

return Module
