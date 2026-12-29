--!strict

const SoundService = game:GetService("SoundService")

const EnemyNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EnemySystem/SystemPackage/EnemyNetwork"
)
const GunCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/GunSystem/Implementation/GunCatalog"
)
const GunClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/GunSystem/SystemPackage/GunClientService"
)
const GunNetwork =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/GunSystem/SystemPackage/GunNetwork")
const HudClientService = require("../SystemPackage/HudClientService")
const SprintClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SprintSystem/SystemPackage/SprintClientService"
)

local Module = {}

function Module:Init()
	HudClientService:Configure({
		-- Stamina uses the power bar until the game has powers.
		Power = SprintClientService.Stamina,
		MaxPower = SprintClientService.MaxStamina,
		Ammo = GunClientService.Ammo,
		Reserve = GunClientService.Reserve,
		WeaponName = GunCatalog.MachineGun.Name,
		Spread = GunClientService.Spread,
		IsAiming = GunClientService.IsAiming,
	})
end

function Module:Start()
	const thud = Instance.new("Sound")
	thud.SoundId = "rbxasset://sounds/action_jump_land.mp3"
	thud.Volume = 0.8
	thud.PlaybackSpeed = 0.7
	thud.SoundGroup = SoundService.Effects
	thud.Parent = SoundService

	GunNetwork.HitConfirmed.OnClientEvent:Connect(function(isHead: boolean)
		HudClientService:ShowHit(isHead)
	end)
	EnemyNetwork.PlayerHurt.OnClientEvent:Connect(function(from: Vector3)
		HudClientService:ShowHurt(from)
		GunClientService:Jolt()
		thud:Play()
	end)
end

return Module
