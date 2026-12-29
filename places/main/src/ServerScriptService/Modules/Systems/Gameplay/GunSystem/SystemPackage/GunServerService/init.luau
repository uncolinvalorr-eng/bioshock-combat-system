--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const GunNetwork = require("./GunNetwork")
const GunTypes = require("./GunTypes")
const Ammo = require("@self/_Ammo")
const ShotCheck = require("@game/ServerScriptService/Modules/Utilities/ShotCheck")

type Config = {
	Gun: GunTypes.GunStats,
	-- What stops bullets.
	Walls: { Instance },
}

local Module = {}

local config: Config? = nil
const guns: { [Player]: Ammo.GunState } = {}

function Module:Configure(newConfig: Config)
	config = newConfig
end

local function sendAmmo(player: Player, isRefused: boolean)
	const gun = guns[player]
	GunNetwork.Ammo:FireClient(player, gun.Ammo, gun.Reserve, isRefused)
end

local function onShoot(player: Player, origin: unknown, direction: unknown, hitPart: unknown)
	const gun = guns[player]
	const character = player.Character
	const humanoid = character and character:FindFirstChildOfClass("Humanoid")
	const aim = ShotCheck.readAim(direction)
	if
		not config
		or not gun
		or not character
		or not humanoid
		or humanoid.Health <= 0
		or not aim
	then
		return
	end
	if not Ammo.tryFire(gun, config.Gun, os.clock()) then
		-- The player's screen already counted this shot down.
		sendAmmo(player, false)
		return
	end
	-- Attacking ends spawn protection.
	const shield = character:FindFirstChildOfClass("ForceField")
	if shield then
		shield:Destroy()
	end
	sendAmmo(player, false)
	if hitPart == nil then
		return
	end

	const target =
		ShotCheck.checkHit(character, origin, aim, hitPart, config.Gun.Range, config.Walls)
	if not target then
		return
	end
	const isHead = (hitPart :: BasePart).Name == "Head"
	target:TakeDamage(if isHead then config.Gun.HeadDamage else config.Gun.Damage)
	GunNetwork.HitConfirmed:FireClient(player, isHead)
end

local function giveFullGun(player: Player)
	if config then
		guns[player] = { Ammo = config.Gun.Magazine, Reserve = config.Gun.Reserve, ReadyAt = 0 }
		sendAmmo(player, false)
	end
end

-- Every life starts with a full gun. Nothing in the map gives ammo back.
local function onPlayerAdded(player: Player)
	giveFullGun(player)
	player.CharacterAdded:Connect(function()
		giveFullGun(player)
	end)
end

function Module:Start()
	GunNetwork.Shoot.OnServerEvent:Connect(onShoot)
	GunNetwork.Reload.OnServerEvent:Connect(function(player: Player)
		const gun = guns[player]
		if gun and config then
			sendAmmo(player, not Ammo.startReload(gun, config.Gun, os.clock()))
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		guns[player] = nil
	end)
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end

	-- Bullets move only when the ammo is next read, so the screen needs someone
	-- to look when a reload ends.
	RunService.Heartbeat:Connect(function()
		const now = os.clock()
		for player, gun in guns do
			if config and gun.FillsAt and now >= gun.FillsAt then
				Ammo.updateReload(gun, config.Gun, now)
				sendAmmo(player, false)
			end
		end
	end)
end

return Module
